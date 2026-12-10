import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox, ScrollCacheExtent;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format/app_date_format.dart';
import '../../../core/icons/app_icons.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/adaptive.dart';
import '../../../core/widgets/motion_size.dart';
import '../../../core/widgets/page_body.dart';
import '../../backup/presentation/backup_reminder_card.dart';
import '../../patterns/presentation/pattern_pick_banner.dart';
import '../../device_events/application/device_events_providers.dart';
import '../../holidays/application/holidays_provider.dart';
import '../../holidays/domain/holiday.dart';
import '../../schedule/domain/civil_date.dart';
import '../../summary/presentation/month_sharing.dart';
import '../application/day_pane_actions.dart';
import '../application/open_day.dart';
import '../application/month_presentation.dart';
import '../application/month_strip.dart';
import '../application/paint_controller.dart';
import '../application/schedule_controller.dart';
import '../application/selection_controller.dart';
import '../application/visible_month.dart';
import '../application/week_layout.dart';
import '../../onboarding/application/onboarding_providers.dart';
import '../../settings/application/preferences_controller.dart';
import 'calendar_background_layer.dart';
import 'calendar_switcher.dart';
import 'day_cell.dart';
import 'day_detail_sheet.dart';
import 'day_pane.dart';
import 'month_destinations.dart';
import 'month_grid.dart';
import 'month_list.dart';
import 'month_fit.dart';
import 'month_presentation_control.dart';
import 'month_summary_strip.dart';
import 'paint_bar.dart';
import 'selection_bar.dart';
import 'shift_format.dart';
import 'today_card.dart';
import '../../reports/presentation/report_share_button.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/platform/share_origin.dart';

/// Home (`docs/diseno.md`): the date and settings, the "today" card (it folds
/// to one line), the month title with Grid/List and its arrows, the weekday
/// row and the month grid, and the bar of destinations (Mes · Rotación ·
/// Agenda · Resumen) with the floating "Pintar" above it; paint mode swaps
/// the top for its header and the bar for the tools sheet.
///
/// On wide screens ([Adaptive.useSplit]: a landscape phone, a tablet) the same
/// screen has two panes (`docs/diseno.md`, «Pantallas anchas»): the month on
/// the left, with the whole height for the grid, and on the right the date and
/// buttons, then the "today" card with the next days, the detail of the chosen
/// day, or the tools of paint / selection mode.
class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  /// Room under the grid for the floating button (56 dp + margin).
  static const double _fabClearance = Sp.fabClearance;

  /// Side padding of the grid. The cells keep `Sp.cellGap / 2` of their own
  /// inside, so their visible edge lands at `Sp.l` from the screen edge: the
  /// same page padding as the header, the "today" card and the month row.
  static const double _gridInset = Sp.l - Sp.cellGap / 2;

  /// The right pane is this share of the width, within [_paneMin] and
  /// [_paneMax] dp: 366 dp on a 915 dp landscape phone (as wide as a phone in
  /// portrait, which is what its content was made for), 440 dp on a tablet.
  static const double _paneShare = 0.4;
  static const double _paneMin = 300;
  static const double _paneMax = 440;

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen>
    with SingleTickerProviderStateMixin {
  final _monthScrollController = ScrollController();
  double? _gridMinHeight;
  (CivilDate, int, bool, bool, int)? _gridLayout;

  /// The width the grid of days got in the last layout (the cells take a
  /// seventh of it): the paint sheet is sized before the month is laid out and
  /// needs the rows the cells will really have.
  double? _gridWidth;

  // What the month needs besides its rows, measured while it is laid out, so
  // the paint sheet can be given exactly what is left (decision 28).
  double? _pinnedHeight;
  double? _bottomRowHeight;
  double? _paintTopHeight;

  /// Whether the days scroll: the arrows of paint mode only show then.
  bool _gridScrolls = false;

  bool _changed(double? now, double next) =>
      now == null || (now - next).abs() >= 0.5;

  void _onPinned(Size size) {
    if (mounted && _changed(_pinnedHeight, size.height)) {
      setState(() => _pinnedHeight = size.height);
    }
  }

  void _onGridWidth(double width) {
    if (mounted && _changed(_gridWidth, width)) {
      // Reported while the tree is laying out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _changed(_gridWidth, width)) {
          setState(() => _gridWidth = width);
        }
      });
    }
  }

  void _onBottomRow(Size size) {
    if (mounted && _changed(_bottomRowHeight, size.height)) {
      setState(() => _bottomRowHeight = size.height);
    }
  }

  void _onPaintTop(Size size) {
    if (mounted && _changed(_paintTopHeight, size.height)) {
      setState(() => _paintTopHeight = size.height);
    }
  }

  bool _onScrollMetrics(ScrollMetricsNotification n) {
    final scrolls = n.metrics.maxScrollExtent > 0.5;
    if (scrolls != _gridScrolls) {
      // The metrics arrive while the tree is laying out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _gridScrolls != scrolls) {
          setState(() => _gridScrolls = scrolls);
        }
      });
    }
    return false;
  }

  /// The change of month (`docs/diseno.md`, «Movimiento y tacto»): the days
  /// of the new month fade in from the side they come from, in 200 ms, or at
  /// once with «reducir movimiento». Only the days move, never the header.
  late final AnimationController _monthChange = AnimationController(
    vsync: this,
    value: 1,
  );

  /// 1 when the new month is later (it comes from the right), -1 earlier.
  double _monthDirection = 1;

  @override
  void dispose() {
    _monthChange.dispose();
    _monthScrollController.dispose();
    super.dispose();
  }

  void _animateMonthChange(CivilDate? previous, CivilDate next) {
    if (previous == null || previous == next) return;
    final duration = Motion.of(context, Motion.state);
    if (duration == Duration.zero) {
      _monthChange.value = 1;
      return;
    }
    _monthDirection = next.isBefore(previous) ? -1 : 1;
    _monthChange.duration = duration;
    unawaited(_monthChange.forward(from: 0));
  }

  /// [child] (the grid or the list) with the month change applied.
  Widget _withMonthChange(Widget child) => AnimatedBuilder(
    animation: _monthChange,
    builder: (context, child) {
      final t = Motion.curve.transform(_monthChange.value);
      // Always the same widgets around the days (at rest: opacity 1 and no
      // offset, which paint the child as is), so the grid keeps its state.
      return Opacity(
        opacity: 0.3 + 0.7 * t,
        child: FractionalTranslation(
          translation: Offset(_monthDirection * 0.06 * (1 - t), 0),
          child: child,
        ),
      );
    },
    child: child,
  );

  void _scrollPaintGrid(bool down) {
    if (!_monthScrollController.hasClients) return;
    final position = _monthScrollController.position;
    // Keep overlap between pages. On a viewport barely taller than one row,
    // still advance a touch target rather than creeping a few pixels per tap.
    final step = math.max(
      Sp.touch,
      position.viewportDimension -
          dayCellHeightWithTime(
            context,
            textScaler: monthGridTextScaler(context),
          ),
    );
    final target = (position.pixels + (down ? step : -step)).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    final duration = Motion.of(context, Motion.state);
    if (duration == Duration.zero) {
      _monthScrollController.jumpTo(target);
    } else {
      unawaited(
        _monthScrollController.animateTo(
          target,
          duration: duration,
          curve: Motion.curve,
        ),
      );
    }
  }

  /// Whether the last build had two panes: a change to one column (a rotation
  /// to portrait) brings the open day back as a sheet.
  bool? _wasSplit;

  void _followLayout(bool split) {
    final was = _wasSplit;
    _wasSplit = split;
    if (was != true || split) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final date = ref.read(openDayProvider);
      // Only if nothing is on top of the month (another screen, a sheet).
      if (date == null || ModalRoute.of(context)?.isCurrent != true) return;
      unawaited(showDayDetail(context, date: date, followsLayout: true));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final painting = ref.watch(paintControllerProvider.select((p) => p.active));
    final selecting = ref.watch(
      selectionControllerProvider.select((s) => s.settled),
    );
    // Both modes put their own header on top and their own bar at the bottom.
    final editing = painting || selecting;
    final split = Adaptive.useSplit(MediaQuery.sizeOf(context));
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final splitWidth = math.min(windowWidth, Adaptive.splitMaxWidth);
    final paneWidth = (splitWidth * MonthScreen._paneShare).clamp(
      MonthScreen._paneMin,
      MonthScreen._paneMax,
    );
    _followLayout(split);
    final dayOpen = ref.watch(openDayProvider.select((d) => d != null));
    ref.listen(visibleMonthProvider, _animateMonthChange);
    // The bar of destinations, outside the editing modes and the keyboard.
    final showBar = !split && !editing && !keyboardUp;

    // A failed save: the controller has already reloaded what is stored.
    ref.listen(scheduleControllerProvider.select((s) => s.saveErrors), (
      previous,
      next,
    ) {
      if (next > (previous ?? 0)) {
        showTrackedSnackBar(ref, context, content: Text(l10n.saveFailed));
      }
    });
    // A notice (the «N días cambiados · Deshacer» of the selection bar) floats
    // over the bottom of the grid: while it is up the screen can scroll the
    // last row clear of it (H-T04-1).
    final noticeRoom = ref.watch(snackBarCoverProvider);

    final Widget body;
    if (split) {
      body = LayoutBuilder(
        builder: (context, box) {
          final width = math.min(box.maxWidth, Adaptive.splitMaxWidth);
          final pane = (width * MonthScreen._paneShare).clamp(
            MonthScreen._paneMin,
            MonthScreen._paneMax,
          );
          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              child: Row(
                children: [
                  // The destinations, as a rail: a bottom bar would take the
                  // height the month lacks on a landscape phone.
                  SizedBox(
                    height: box.maxHeight,
                    child: const MonthNavigationRail(),
                  ),
                  // The month has the whole height: the date, the card and
                  // the tools live in the pane.
                  Expanded(
                    child: _monthScroll(
                      top: [
                        if (!editing) const BackupReminderCard(),
                        const _MonthNavigation(),
                        const _WeekdayRow(),
                      ],
                      painting: painting,
                      bottomRoom: 0,
                      noticeRoom: noticeRoom,
                      ringOpenDay: true,
                      strip: !editing,
                      minCellHeight: dayCellHeightWithTime(
                        context,
                        textScaler: monthGridTextScaler(context),
                      ),
                    ),
                  ),
                  VerticalDivider(
                    key: const ValueKey('pane-divider'),
                    width: 1,
                    thickness: 1,
                    color: colors.border,
                  ),
                  SizedBox(
                    width: pane,
                    child: DayPane(
                      header: const _DateHeader(),
                      // The floating button sits over this pane.
                      bottomRoom:
                          (keyboardUp ? 0 : MonthScreen._fabClearance) +
                          MediaQuery.viewPaddingOf(context).bottom,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      final foldCard = !MonthFit.fitsWithOpenCard(context);
      // The fixed row under the grid: «Seleccionar días» and, over the end
      // of it, the floating button, so the grid ends above both (decision
      // 28). Without the bar (keyboard up) the body runs under the system
      // navigation bar and the old room under the grid stays.
      final fixedRow = editing || keyboardUp ? Sp.touch : MonthFit.fixedRow;
      Widget month() => PageBody(
        child: Column(
          children: [
            // Fixed in paint mode, so "Listo" is always within reach.
            if (painting)
              _ReportSize(
                onSize: _onPaintTop,
                child: const Column(
                  children: [PaintHeader(), PatternPickBanner()],
                ),
              ),
            if (selecting) const SelectionHeader(),
            Expanded(
              child: _monthScroll(
                top: [
                  if (!editing) ...[
                    const _DateHeader(),
                    const BackupReminderCard(),
                    TodayCard(collapsible: true, foldByDefault: foldCard),
                  ],
                  const _MonthNavigation(),
                  const _WeekdayRow(),
                ],
                painting: painting,
                // Under the grid there is nothing but the fixed row, which
                // already keeps clear of the floating button. Without the
                // bar (keyboard up) the body runs under the system
                // navigation bar, so its inset counts too.
                bottomRoom: !editing && keyboardUp
                    ? MonthScreen._fabClearance +
                          MediaQuery.viewPaddingOf(context).bottom
                    : 0.0,
                fixedRow: fixedRow,
                fabShown: !(editing || keyboardUp),
                noticeRoom: noticeRoom,
                strip: !editing,
                // The rows of the grid are tall enough for the code and its
                // time at the user's text size: the code grows with the text
                // and the time is never hidden (the screen scrolls when they
                // do not fit).
                minCellHeight: dayCellHeightWithTime(context),
              ),
            ),
          ],
        ),
      );
      body = month();
    }

    return PopScope(
      // The system back button leaves paint or selection mode before
      // anything else, then closes the day open in the pane.
      canPop:
          !painting &&
          !ref.watch(selectionControllerProvider.select((s) => s.active)) &&
          !(split && dayOpen),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (ref.read(paintControllerProvider).active) {
          ref.read(paintControllerProvider.notifier).exit();
        } else if (ref.read(selectionControllerProvider).active) {
          ref.read(selectionControllerProvider.notifier).exit();
        } else {
          ref.read(openDayProvider.notifier).close();
        }
      },
      child: AppSnackBarLayout(
        // Notices stay beside the tools, including when the pane scrolls.
        endInset: split ? paneWidth + (windowWidth - splitWidth) / 2 : 0,
        child: Scaffold(
          // The picture of the background (UX · Extras visuales) goes under
          // everything, status bar included; without one this is just `body`.
          body: CalendarBackgroundLayer(
            child: SafeArea(bottom: false, child: body),
          ),
          floatingActionButton: editing || keyboardUp
              ? null
              : FloatingActionButton.extended(
                  // No matching FAB on another route. Scaffold can keep an
                  // outgoing copy while the keyboard hides/shows this one;
                  // neither copy should participate in Hero transitions.
                  heroTag: null,
                  onPressed: ref.read(paintControllerProvider.notifier).toggle,
                  icon: Icon(AppIcons.paint, color: colors.highlight),
                  label: Text(l10n.paintFab),
                ),
          // With two panes the tools are in the right pane and the
          // destinations in the rail.
          bottomNavigationBar: split
              ? null
              : painting
              // The sheet of tools takes what the rows of the month leave
              // (decision 28): the month is laid out first, at its real
              // rows, and the sheet gets the rest, never less than its
              // floor. Where not even the floor is left (large text, short
              // phones) the sheet keeps its own height and the month
              // scrolls above it, as before.
              ? MotionSize(
                  child: PaintBar(
                    maxHeight: _paintSheetMax(
                      MediaQuery.sizeOf(context).height -
                          MediaQuery.paddingOf(context).top,
                      noticeRoom,
                    ),
                  ),
                )
              : selecting
              ? const SelectionBar()
              : showBar
              ? const MonthNavigationBar()
              : null,
        ),
      ),
    );
  }

  /// The height of the six rows of the grid at their minimum (the weeks with
  /// stacked shifts are taller), remembered while a stroke is open so the
  /// scroll extent stays stable under the finger.
  ///
  /// Everything it watches is read now, while the screen builds; the width the
  /// grid gets is only known when it is laid out, so the answer is a function
  /// of that width.
  double Function(double gridWidth) _gridMin(
    double minCellHeight, {
    required bool painting,
    required bool ringOpenDay,
  }) {
    final month = ref.watch(visibleMonthProvider);
    final weekStart = ref.watch(preferencesProvider.select((p) => p.weekStart));
    final weekNumbers = ref.watch(
      preferencesProvider.select((p) => p.weekNumbers),
    );
    final showNoteInMonth = ref.watch(
      preferencesProvider.select((p) => p.showNoteInMonth),
    );
    final start = monthGridStart(month, weekStart);
    final (schedule, strokeEmpty) = ref.watch(
      scheduleControllerProvider.select(
        (s) => (s.schedule, s.strokeDays.isEmpty),
      ),
    );
    // The marks that share the row of the day number decide whether a note
    // fits beside it, so they are read like the grid reads them.
    final holidays = showNoteInMonth
        ? ref.watch(holidaysProvider)
        : const <CivilDate, Holiday>{};
    final deviceEvents = showNoteInMonth
        ? ref.watch(deviceEventMonthProvider(month)).value
        : null;
    final deviceEventCounts = {
      for (final entry in (deviceEvents?.days ?? const {}).entries)
        entry.key: entry.value.count,
    };
    return (gridWidth) {
      // The cells take a seventh of the grid, after the column of week
      // numbers: the same width the grid works out, so the rows measured here
      // are the rows it lays out.
      final cellWidth =
          (gridWidth - (weekNumbers ? MonthGrid.weekNumberWidth : 0)) / 7;
      final layout = (
        month,
        weekStart,
        ringOpenDay,
        showNoteInMonth,
        // Half a dp apart is the same grid (the paint sheet works with the
        // width of the last layout).
        (cellWidth * 2).round(),
      );
      if (_gridLayout != layout) {
        _gridLayout = layout;
        _gridMinHeight = null;
      }
      // Keep the outer scroll extent stable too: shrinking it can move the
      // grid under the finger or replace its gesture layer with a scroller.
      if (!painting || strokeEmpty || _gridMinHeight == null) {
        _gridMinHeight = monthGridMinimumRowHeights(
          context,
          schedule.resolveRange(start, start.addDays(41)),
          minCellHeight: minCellHeight,
          showNoteInMonth: showNoteInMonth,
          cellWidth: cellWidth,
          holidays: holidays,
          deviceEventCounts: deviceEventCounts,
          textScaler: monthGridTextScaler(context),
        ).reduce((a, b) => a + b);
      }
      return _gridMinHeight!;
    };
  }

  /// The most height the paint sheet can have so that the month keeps all its
  /// rows without scrolling, or null when the room left is under the floor of
  /// the sheet (see [PaintBar.minHeight]): then the sheet is as tall as its
  /// tools need and the month scrolls above it.
  double? _paintSheetMax(double bodyHeight, double? noticeRoom) {
    final listing =
        ref.watch(monthPresentationProvider) == MonthPresentation.list;
    if (listing || !monthRowPinned(context)) return null;
    final grid =
        _gridMin(
          dayCellHeightWithTime(
            context,
            textScaler: monthGridTextScaler(context),
          ),
          painting: true,
          ringOpenDay: false,
          // Until the first layout, the width a phone column gives the grid.
        )(
          _gridWidth ??
              math.min(MediaQuery.sizeOf(context).width, Sp.maxContentWidth) -
                  2 * MonthScreen._gridInset,
        );
    // Until the first measure the usual heights stand in for it.
    final pinned =
        _pinnedHeight ?? MonthFit.monthRow + MonthFit.weekdayRow(context);
    final bottomRow = _bottomRowHeight ?? Sp.touch;
    final top = _paintTopHeight ?? Sp.s + Sp.touch;
    final room =
        bodyHeight - top - pinned - grid - bottomRow - (noticeRoom ?? 0) - 0.5;
    final tip = ref.watch(onboardingTipProvider);
    return room >= PaintBar.minHeight(context, tip: tip) ? room : null;
  }

  /// The [top] (rows above the grid) and the grid, in a screen that scrolls
  /// when its parts do not fit: the grid takes the rest of the height, but
  /// never less than [MonthGrid.minHeight] (large text, small screens, a
  /// landscape phone), and then the whole screen scrolls instead of squeezing
  /// the cells. [bottomRoom] is kept free under the grid (the floating
  /// button). With [strip] the three facts of the month ([MonthSummaryStrip])
  /// go right under the days, in the height the grid has to spare (a bare
  /// line, one line or two in a card) and its rows are never squeezed. Where
  /// there is no room even for the bare line, or the month scrolls anyway,
  /// the strip comes after the days as the card and the month scrolls to it:
  /// it is always there when the month has something to say.
  Widget _monthScroll({
    required List<Widget> top,
    required bool painting,
    required double bottomRoom,
    required double? noticeRoom,
    double fixedRow = Sp.touch,
    bool fabShown = false,
    bool ringOpenDay = false,
    bool strip = false,
    double minCellHeight = MonthGrid.defaultMinCellHeight,
  }) {
    final listing =
        ref.watch(monthPresentationProvider) == MonthPresentation.list;
    final month = ref.watch(visibleMonthProvider);
    final gridMin = listing
        ? null
        : _gridMin(minCellHeight, painting: painting, ringOpenDay: ringOpenDay);
    final stripData = strip ? ref.watch(monthStripProvider(month)) : null;
    // The row of the month (title, Grid/List, arrows) and the weekdays stay
    // pinned while the days scroll under them, so the two presentations are
    // always within reach (decision D); what is above them (date, card, tip)
    // scrolls away. With large text or a short window (a landscape phone)
    // that row would take most of the viewport: then only Grid/List stays
    // fixed, on a line of its own above the month, and the row scrolls.
    final rowPinned = monthRowPinned(context);
    final pinned = [
      if (rowPinned)
        for (final child in top)
          if (child is _MonthNavigation || child is _WeekdayRow)
            if (!listing || child is! _WeekdayRow) child,
    ];
    final above = [
      for (final child in top)
        if (rowPinned
            ? child is! _MonthNavigation && child is! _WeekdayRow
            : !listing || child is! _WeekdayRow)
          child is _MonthNavigation
              ? const _MonthNavigation(withPresentation: false)
              : child,
    ];
    final scroll = CustomScrollView(
      controller: _monthScrollController,
      key: const ValueKey('month-scroll'),
      scrollCacheExtent: const ScrollCacheExtent.pixels(Sp.maxContentWidth * 2),
      // Dragging a day always paints. The separate buttons below move the
      // viewport while painting, including when navigation takes two lines.
      physics: painting && !listing
          ? const NeverScrollableScrollPhysics()
          : null,
      slivers: [
        if (above.isNotEmpty)
          SliverToBoxAdapter(child: Column(children: above)),
        if (pinned.isNotEmpty)
          PinnedHeaderSliver(
            child: ColoredBox(
              key: const ValueKey('month-pinned-header'),
              color: context.colors.background,
              child: _ReportSize(
                onSize: _onPinned,
                child: Column(children: pinned),
              ),
            ),
          ),
        if (listing) ...[
          SliverToBoxAdapter(child: _withMonthChange(const MonthList())),
          if (stripData != null)
            const SliverToBoxAdapter(child: MonthSummaryStrip()),
          SliverToBoxAdapter(child: SizedBox(height: bottomRoom)),
        ] else
          SliverLayoutBuilder(
            builder: (context, box) {
              // The grid gets the width of the viewport less its side
              // padding: the rows are measured at that width.
              final gridWidth =
                  box.crossAxisExtent - 2 * MonthScreen._gridInset;
              _onGridWidth(gridWidth);
              final minGridHeight = gridMin!(gridWidth);
              final rest =
                  box.viewportMainAxisExtent - box.precedingScrollExtent;
              // The strip takes what the days have to spare and no more:
              // it neither squeezes the grid nor makes a month that fits
              // scroll. Where the month scrolls anyway, it goes after it.
              final spare = rest - minGridHeight - bottomRoom;
              final stripLayout = stripData == null
                  ? null
                  : MonthSummaryStrip.layoutFor(
                          context,
                          month,
                          stripData,
                          box.crossAxisExtent,
                          room: spare < -0.5 ? double.infinity : spare,
                        ) ??
                        // Not even a bare line fits: the strip is still
                        // there, as the card after the days, and the month
                        // scrolls to it (QA 0.12.1, N6). It is only left out
                        // when there is nothing to say. Only `edge` dp of
                        // it are in view at rest: the card is pushed down
                        // so that the edge never cuts a line of its text
                        // (QA iOS 1.3.0, F8).
                        MonthSummaryStrip.layoutBehindFold(
                          context,
                          month,
                          stripData,
                          box.crossAxisExtent,
                          edge: math.max(0.0, spare + bottomRoom),
                        );
              final stripHeight = stripLayout?.height ?? 0.0;
              final grid = Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MonthScreen._gridInset,
                ),
                // The cells draw with the scaler the screen measured the rows
                // with (capped in the two-pane month, QA 0.12.1 C2).
                child: _withMonthChange(
                  Adaptive.useSplit(MediaQuery.sizeOf(context))
                      ? MediaQuery.withClampedTextScaling(
                          maxScaleFactor: splitGridMaxTextScale,
                          child: MonthGrid(
                            ringOpenDay: ringOpenDay,
                            minCellHeight: minCellHeight,
                          ),
                        )
                      : MonthGrid(
                          ringOpenDay: ringOpenDay,
                          minCellHeight: minCellHeight,
                        ),
                ),
              );
              return SliverToBoxAdapter(
                child: SizedBox(
                  height: math.max(
                    minGridHeight + stripHeight + bottomRoom,
                    rest,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomRoom),
                    child: stripLayout == null
                        ? grid
                        : Column(
                            children: [
                              // The grid keeps its rows (at most 1.5 times
                              // the width of a cell); the strip follows the
                              // last row and the spare height stays under it.
                              Flexible(child: grid),
                              MonthSummaryStrip(layout: stripLayout),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        if (noticeRoom != null)
          SliverToBoxAdapter(
            child: SizedBox(
              key: const ValueKey('notice-clearance'),
              height: noticeRoom,
            ),
          ),
      ],
    );
    return Column(
      children: <Widget>[
        if (!rowPinned)
          const Padding(
            padding: EdgeInsets.fromLTRB(Sp.xs, Sp.xs, Sp.xs, 0),
            child: Center(child: MonthPresentationControl()),
          ),
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onScrollMetrics,
            child: scroll,
          ),
        ),
        // The fixed row: «Seleccionar días» at the start, the floating button
        // over its end, and in paint mode the arrows that move the month when
        // (and only when) it does not fit.
        _ReportSize(
          onSize: _onBottomRow,
          child: SafeArea(
            top: false,
            // In portrait the tools sheet already reserves the system inset.
            bottom: Adaptive.useSplit(MediaQuery.sizeOf(context)),
            child: ConstrainedBox(
              // In the list the rows are cut by the edge of the scroll; with
              // «Pintar» floating right under that edge a cut row would read
              // as hidden by the button, so the list gets a gap above it.
              constraints: BoxConstraints(
                minHeight: fixedRow + (listing && fabShown ? Sp.s : 0),
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(child: MonthSelectDaysControl(underFab: fabShown)),
                    if (painting && !listing && _gridScrolls)
                      IconButton(
                        key: const ValueKey('paint-scroll-up'),
                        tooltip: context.l10n.paintScrollUp,
                        icon: Icon(AppIcons.arrowUp),
                        onPressed: () => _scrollPaintGrid(false),
                      ),
                    if (painting && !listing && _gridScrolls)
                      IconButton(
                        key: const ValueKey('paint-scroll-down'),
                        tooltip: context.l10n.paintScrollDown,
                        icon: Icon(AppIcons.arrowDown),
                        onPressed: () => _scrollPaintGrid(true),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Reports the size of [child] after each layout in which it changed, so the
/// screen can lay the rest out with it (the paint sheet gets what the month
/// leaves). The report comes after the frame, never during layout.
class _ReportSize extends SingleChildRenderObjectWidget {
  const _ReportSize({required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportSize(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportSize renderObject,
  ) {
    renderObject.onSize = onSize;
  }
}

class _RenderReportSize extends RenderProxyBox {
  _RenderReportSize(this.onSize);

  ValueChanged<Size> onSize;
  Size? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final now = size;
    if (now == _reported) return;
    _reported = now;
    SchedulerBinding.instance.addPostFrameCallback((_) => onSize(now));
  }
}

/// Whether the row of the month (with Grid/List) is pinned at the top of the
/// days (B1). Not with text from ×1.6, a window under 480 dp tall (a
/// landscape phone) or under 320 dp wide (split screen): there the row would
/// leave little room for the days, so Grid/List alone stays fixed above the
/// month and the row scrolls with them.
bool monthRowPinned(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return MediaQuery.textScalerOf(context).scale(10) / 10 < 1.6 &&
      size.height >= 480 &&
      size.width >= 320;
}

/// "Lunes, 19 de octubre" and the settings button.
class _DateHeader extends ConsumerWidget {
  const _DateHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(minuteClockProvider);
    final open = Adaptive.useSplit(MediaQuery.sizeOf(context))
        ? ref.watch(openDayProvider)
        : null;
    final displayedDate = open == null
        ? now
        : DateTime(open.year, open.month, open.day);
    final sharing = ref.watch(monthSharingProvider);
    final month = ref.watch(visibleMonthProvider);
    final undo = open == null ? null : ref.watch(dayPaneActionsProvider);
    // In the side pane of a wide or landscape window, with two calendars,
    // the date needs a line of its own when it and the selector do not fit
    // in one (QA iOS 1.3.0, F2).
    final pillName = Adaptive.useSplit(MediaQuery.sizeOf(context))
        ? CalendarSwitcher.activeName(ref)
        : null;
    // The «Hoy» button of the pane (only with a day open).
    final todayWidth = _todayWidth(
      context,
      context.l10n,
      MediaQuery.textScalerOf(context),
      withToday: open != null,
    );

    // The three buttons are 48 dp each with a 24 dp glyph, so a 4 dp inset puts
    // the glyph of the last one at `Sp.l` from the edge, flush with the
    // "today" card and the grid below.
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.l, Sp.xs, Sp.xs, 0),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: MonthFit.headerMaxScale,
        child: LayoutBuilder(
          builder: (context, box) {
            // The header's text stops growing at MonthFit.headerMaxScale; at
            // that size the calendar switcher goes below the date.
            // With a day open in the pane the row holds «Hoy» and the three
            // buttons too: when what they leave is under the least the
            // selector needs, it goes on a line of its own as well (a 300 dp
            // pane, QA 0.12.1, Astra).
            // The pane keeps the date whole on one line, and the selector gets
            // what is left; when that is less than the selector needs to
            // show its name, it goes below the date (F2: «Jue 26 / nov» and
            // «Mi …» in a 374 dp pane).
            final dateLine = open == null && pillName != null
                ? _DateText.oneLineWidth(context, now) + 1
                : 0.0;
            final pillWanted = pillName == null
                ? 0.0
                : CalendarSwitcher.naturalWidth(context, pillName);
            // The room the selector gets in its row: what the date (or, with
            // a day open, «Hoy») and the buttons leave.
            final selectorRoom =
                box.maxWidth -
                _buttonsWidth -
                (open == null ? dateLine : todayWidth + 2);
            final stacked = open == null
                ? MediaQuery.textScalerOf(context).scale(10) / 10 >=
                          MonthFit.headerMaxScale ||
                      (pillName != null && selectorRoom < pillWanted)
                : selectorRoom <
                      (pillName != null ? pillWanted : _selectorMinWidth);
            return Column(
              children: [
                if (open != null)
                  Row(
                    children: [
                      Expanded(child: _DateText(now: displayedDate)),
                      // «Deshacer» of the open day and the way back to the
                      // «Hoy» view share the row of the date instead of a row
                      // of their own in the detail (QA 0.12.1, C1b). «Hoy»
                      // goes with the buttons below, so the date keeps room
                      // for its long form.
                      IconButton(
                        key: const ValueKey('day-undo'),
                        tooltip: context.l10n.dayDetailUndo,
                        icon: Icon(AppIcons.undo),
                        onPressed: undo != null && undo.enabled
                            ? undo.onUndo
                            : null,
                      ),
                      IconButton(
                        key: const ValueKey('day-pane-close'),
                        tooltip: context.l10n.dayPaneClose,
                        icon: Icon(
                          AppIcons.close,
                          color: context.colors.textMuted,
                        ),
                        onPressed: ref.read(openDayProvider.notifier).close,
                      ),
                    ],
                  ),
                Row(
                  children: [
                    // Takes whatever the switcher and the buttons leave, so they stay
                    // pinned to the trailing edge (a `Flexible` switcher next to an
                    // `Expanded` date would split the free space in two and leave a
                    // hole before the buttons).
                    if (open == null) Expanded(child: _DateText(now: now)),
                    if (open != null) ...[
                      TextButton(
                        key: const ValueKey('pane-today-button'),
                        onPressed: () {
                          ref.read(openDayProvider.notifier).close();
                          ref.read(visibleMonthProvider.notifier).today();
                        },
                        child: Text(context.l10n.calendarToday),
                      ),
                      const Spacer(),
                    ],
                    // Hidden with one calendar. With two its name is ellipsized, and
                    // it never takes more than 55 % of what the buttons leave, so the
                    // date and the switcher fit on a 320 dp phone with large text.
                    if (!stacked)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          // «Hoy» (open day, in the pane) takes its width
                          // first: on a 300 dp pane it left 61 dp for itself
                          // when the selector took 55 % of the rest (QA
                          // 0.12.1, Astra).
                          maxWidth: math.max(
                            0,
                            pillName != null
                                ? selectorRoom
                                : (box.maxWidth - _buttonsWidth - todayWidth) *
                                      0.55,
                          ),
                        ),
                        // In the pane the selector may take all the room the
                        // date (or «Hoy») leaves, past its usual 160 dp, so a
                        // long name is whole when it fits.
                        child: pillName != null
                            ? CalendarSwitcher(
                                widest: math.max(0, selectorRoom),
                              )
                            : const CalendarSwitcher(),
                      ),
                    ..._buttons(context, ref, sharing, month),
                  ],
                ),
                // With big text the switcher has a line of its own, so the date
                // and the calendar name both fit whole (1.1.0 QA, F7).
                if (stacked)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CalendarSwitcher(
                      widest: math.max(0, box.maxWidth - Sp.xs),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Share, report and settings: three touch targets, flush right (the
  /// agenda moved to the bar of destinations).
  static const double _buttonsWidth = 3 * Sp.touch;

  /// The least room the calendar selector gets beside «Hoy» and the buttons
  /// (its dot, a few letters and its chevron).
  static const double _selectorMinWidth = 120;

  List<Widget> _buttons(
    BuildContext context,
    WidgetRef ref,
    bool sharing,
    CivilDate month,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    return [
      Builder(
        builder: (buttonContext) => IconButton(
          key: const ValueKey('share-month'),
          tooltip: l10n.shareMonthTooltip,
          icon: Icon(AppIcons.share, color: colors.textMuted),
          onPressed: sharing
              ? null
              : () {
                  rememberShareOrigin(buttonContext);
                  shareMonthImage(context, ref, ref.read(visibleMonthProvider));
                },
        ),
      ),
      ReportShareButton(month: month),
      Semantics(
        identifier: 'open-settings',
        button: true,
        child: IconButton(
          tooltip: l10n.settingsOpenTooltip,
          icon: Icon(AppIcons.settings, color: colors.textMuted),
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ),
    ];
  }
}

/// "Martes, 20 de octubre", or "Mar 20 oct" when the long form does not fit
/// on one line (large text, narrow phones). Never cut with an ellipsis or in
/// the middle of a word: if even the short form is too wide it wraps between
/// words.
class _DateText extends StatelessWidget {
  const _DateText({required this.now});

  final DateTime now;

  static TextStyle _style(BuildContext context) => context.type.body.copyWith(
    fontWeight: FontWeight.w600,
    color: context.colors.textMuted,
  );

  /// The width of the short form of the date ([now]) on one line: the least
  /// room that keeps it from wrapping.
  static double oneLineWidth(BuildContext context, DateTime now) => textWidth(
    capitalize(AppDateFormat.of(context).shortDate(now)),
    _style(context),
    MediaQuery.textScalerOf(context),
  );

  @override
  Widget build(BuildContext context) {
    final format = AppDateFormat.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = _style(context);
    final long = capitalize(format.longDate(now));
    final short = capitalize(format.shortDate(now));
    return LayoutBuilder(
      builder: (context, box) {
        bool fits(String text) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width <= box.maxWidth;
        }

        final text = fits(long) ? long : short;
        return Text(
          text,
          key: const ValueKey('month-date'),
          style: style,
          // The short form can still be wider than a very squeezed row: it
          // wraps at its spaces instead of losing letters.
          maxLines: 3,
        );
      },
    );
  }
}

/// The month ("Octubre", with the year when it is not the current one),
/// previous / next arrows and, away from the current month, "Hoy".
class _MonthNavigation extends ConsumerWidget {
  const _MonthNavigation({this.withPresentation = true});

  /// Grid/List in the row; false when it is fixed above the month instead
  /// ([monthRowPinned]).
  final bool withPresentation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = AppDateFormat.of(context);
    final month = ref.watch(visibleMonthProvider);
    final controller = ref.read(visibleMonthProvider.notifier);
    final now = ref.watch(minuteClockProvider);
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final date = DateTime(month.year, month.month);
    final monthName = capitalize(format.monthName(date));
    final year = '${month.year}';
    final hasYear = month.year != now.year;
    final title = hasYear ? capitalize(format.monthYear(date)) : monthName;
    final inputs = watchListRecommendationInputs(ref);

    // The controls of the month row (B1): the small Grid/List switch, then
    // "Hoy" and the two arrows. The year opens from the title and the summary
    // from the bar of destinations. They are one row when they fit; when they
    // do not (320 dp with a big text) they go on two rows, in the same
    // reading order, and none of them loses its touch target.
    final Widget? todayButton = isCurrentMonth
        ? null
        : TextButton(
            onPressed: controller.today,
            child: Text(l10n.calendarToday),
          );
    final arrows = <Widget>[
      IconButton(
        tooltip: l10n.calendarPreviousMonth,
        icon: Icon(AppIcons.chevronLeft),
        onPressed: controller.previous,
      ),
      IconButton(
        tooltip: l10n.calendarNextMonth,
        icon: Icon(AppIcons.chevronRight),
        onPressed: controller.next,
      ),
    ];
    final primary = <Widget>[?todayButton, ...arrows];

    return Padding(
      // Like the date row: 4 dp of inset puts the glyph of the last 48 dp button
      // (the 24 dp arrow) at `Sp.l` from the edge, flush with the settings
      // gear above, the cards and the grid.
      padding: const EdgeInsets.fromLTRB(Sp.l, Sp.s, Sp.xs, 0),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: MonthFit.headerMaxScale,
        child: LayoutBuilder(
          builder: (context, box) {
            final scaler = MediaQuery.textScalerOf(context);
            final style = context.type.title;
            // The width the title needs on one line, at the reading size: it is
            // never shrunk, it goes to two lines or the buttons go below.
            final needed = textWidth(title, style, scaler);
            final monthNeeded = textWidth(monthName, style, scaler);
            // The width the controls need: the four icon buttons (48 dp each)
            // and the "Hoy" one, which is as wide as its text.
            final todayWidth = _todayWidth(
              context,
              l10n,
              scaler,
              withToday: !isCurrentMonth,
            );
            // The width of the month panel: this row has `Sp.l` before it and
            // `Sp.xs` after it.
            final panel = box.maxWidth + Sp.l + Sp.xs;
            final secondaryWidth = !withPresentation
                ? 0.0
                : math.min(
                    box.maxWidth,
                    MonthPresentationControl.widthFor(
                      context,
                      recommended: monthListRecommended(context, inputs, panel),
                    ),
                  );
            final secondary = <Widget>[
              if (withPresentation)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth),
                  child: MonthPresentationControl(panelWidth: panel),
                ),
            ];
            final primaryWidth = todayWidth + arrows.length * Sp.touch;
            final room = box.maxWidth - secondaryWidth - primaryWidth;
            // One line next to the buttons; the month and the year on two lines
            // when they do not fit; the buttons below when even the month does
            // not fit (H-T18-7, punto 5 de docs/propuestas-diseno.md).
            final oneRow = needed <= room;
            final twoLines = !oneRow && monthNeeded <= room;
            // Grid/List is the widest control: when it does not fit beside
            // the title, the title keeps "Hoy" and the arrows and the switch
            // goes on a line of its own below them, not the whole row.
            final besideArrows =
                withPresentation &&
                !oneRow &&
                !twoLines &&
                needed <= box.maxWidth - primaryWidth;

            // The rows of the controls: one row when they fit, two when they
            // do not (the year and the summary above, "Hoy" and the arrows
            // below, in the same reading order).
            final List<List<Widget>> rows;
            if (secondaryWidth + primaryWidth <= box.maxWidth) {
              rows = [
                [...secondary, ...primary],
              ];
            } else if (primaryWidth <= box.maxWidth) {
              rows = [if (secondary.isNotEmpty) secondary, primary];
            } else {
              // Not even "Hoy" with the arrows fits: three rows.
              rows = [
                if (secondary.isNotEmpty) secondary,
                if (todayButton != null) [todayButton],
                arrows,
              ];
            }

            final Widget titleText;
            if (oneRow || besideArrows) {
              titleText = _fitted(Text(title, style: style));
            } else if (twoLines) {
              titleText = _MonthTitleLines(
                monthName: monthName,
                year: hasYear ? year : null,
                style: style,
              );
            } else if (needed <= box.maxWidth) {
              // The buttons go below: the title has the whole width.
              titleText = _fitted(Text(title, style: style));
            } else {
              titleText = _MonthTitleLines(
                monthName: monthName,
                year: hasYear ? year : null,
                style: style,
                shrink: true,
              );
            }

            // `open-year`: the entry to the year view, which was an icon of
            // this row before B1.
            final titleWidget = KeyedSubtree(
              key: const ValueKey('open-year'),
              child: Semantics(
                identifier: 'month-screen',
                header: true,
                button: true,
                // «Octubre, elegir mes»: it is a button, not just a heading
                // (H-T18-7). Tapping the month opens the whole year.
                label: l10n.calendarPickMonth(title),
                excludeSemantics: true,
                onTap: () => context.push(AppRoutes.year),
                child: InkWell(
                  key: const ValueKey('month-title'),
                  borderRadius: Rad.chipSmallRadius,
                  onTap: () => context.push(AppRoutes.year),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Sp.touch),
                    child: titleText,
                  ),
                ),
              ),
            );

            if (oneRow || twoLines) {
              // The controls are one row here: the title and they fit.
              return Row(
                children: [
                  Expanded(child: titleWidget),
                  ...rows.first,
                ],
              );
            }
            if (besideArrows) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: titleWidget),
                      ...primary,
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: secondary,
                    ),
                  ),
                ],
              );
            }
            // The title needs the whole width: the controls go below it, in one
            // row or in two when they do not fit.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget,
                const SizedBox(height: Sp.xs),
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final row in rows)
                        Row(mainAxisSize: MainAxisSize.min, children: row),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The width of the «Hoy» button: its label and the padding of the theme,
/// never less than the minimum width of a button.
double _todayWidth(
  BuildContext context,
  AppLocalizations l10n,
  TextScaler scaler, {
  required bool withToday,
}) {
  if (!withToday) return 0;
  return math.max(
    Sp.touch + Sp.l,
    textWidth(l10n.calendarToday, context.type.button, scaler) + 2 * Sp.l,
  );
}

/// The title of the month on two lines: the month and the year, at the
/// reading size (never shrunk, never cut). [shrink] is the last resort, for
/// a month name that does not fit even on a line of its own.
class _MonthTitleLines extends StatelessWidget {
  const _MonthTitleLines({
    required this.monthName,
    required this.year,
    required this.style,
    this.shrink = false,
  });

  final String monthName;
  final String? year;
  final TextStyle style;
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    final month = Text(monthName, maxLines: 1, style: style);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (shrink) _fitted(month) else month,
        if (year != null) Text(year!, maxLines: 1, style: style),
      ],
    );
  }
}

/// [child] as it is drawn, but never wider than the room it has: the last
/// resort of a title that does not fit, so the text is never cut.
Widget _fitted(Widget child) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: child,
);

/// L M X J V S D (Monday first) or D L M X J V S (Sunday first, by
/// preference), with room for the column of week numbers when it is on.
class _WeekdayRow extends ConsumerWidget {
  const _WeekdayRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = AppDateFormat.of(context);
    final weekStart = ref.watch(preferencesProvider.select((p) => p.weekStart));
    final weekNumbers = ref.watch(
      preferencesProvider.select((p) => p.weekNumbers),
    );
    // Indexed by DateTime.weekday - 1.
    final initials = [
      l10n.calendarWeekdayMon,
      l10n.calendarWeekdayTue,
      l10n.calendarWeekdayWed,
      l10n.calendarWeekdayThu,
      l10n.calendarWeekdayFri,
      l10n.calendarWeekdaySat,
      l10n.calendarWeekdaySun,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        MonthScreen._gridInset + Sp.cellGap / 2,
        Sp.xs,
        MonthScreen._gridInset + Sp.cellGap / 2,
        0,
      ),
      child: Row(
        children: [
          if (weekNumbers) const SizedBox(width: MonthGrid.weekNumberWidth),
          for (final weekday in weekdayOrder(weekStart))
            Expanded(
              key: ValueKey('weekday-$weekday'),
              child: Semantics(
                label: format.weekdayLong(
                  // 5 Jan 2026 is a Monday.
                  DateTime(2026, 1, 4 + weekday),
                ),
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Sp.xs),
                  child: Center(
                    child: Text(
                      initials[weekday - 1],
                      style: context.type.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
