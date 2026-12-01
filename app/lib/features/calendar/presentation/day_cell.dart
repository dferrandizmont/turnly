import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/format/app_date_format.dart';
import '../../../core/icons/app_icons.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/adaptive.dart';
import '../../holidays/domain/holiday.dart';
import '../../holidays/presentation/holiday_names.dart';
import '../../schedule/domain/schedule_domain.dart';
import 'holiday_label.dart';
import 'overtime_format.dart';
import 'shift_format.dart';
import 'shift_icon_glyph.dart';

/// Horizontal room the cell keeps free for its own marks: the border of a
/// chosen day ([Sp.selectedBorder], the thickest one the cell draws) is
/// painted **over** the content of the cell, so the code, the icon and the
/// time are laid out inside it and the border never covers them
/// (H-T04-4).
///
/// The thickest border is reserved always, not only when the day is chosen:
/// the code of a cell does not change size when it is chosen, and the
/// content of a cell never moves under the finger.
const double cellContentInset = Sp.selectedBorder;

/// Most shift bands a cell draws. A day with four or more shifts shows the
/// first two and a neutral «+N» band for the rest, so its week row no longer
/// grows with every shift of the day.
const int _maxCellBands = 3;

/// Spoken description of a day: "lunes 12 de octubre, hoy, Noche de 22:00 a
/// 06:00, festivo: Fiesta Nacional de España, con nota".
String daySemanticsLabel(
  BuildContext context, {
  required ResolvedDay day,
  required Holiday? holiday,
  required bool isToday,
  bool selected = false,
  int deviceEventCount = 0,
  String? swapWith,
}) {
  final l10n = context.l10n;
  final format = AppDateFormat.of(context);
  final date = day.date;
  final parts = <String>[
    format.weekdayDayMonth(DateTime(date.year, date.month, date.day)),
    if (isToday) l10n.daySemanticsToday,
    // Chosen in selection mode: said in the label, not only shown (H-T04-4).
    if (selected) l10n.selectionCellSelected,
    if (day.shifts.isEmpty)
      l10n.daySemanticsNoShift
    else
      day.shifts
          .map((s) => s.spoken(l10n, format))
          .reduce((a, b) => l10n.daySemanticsAnd(a, b)),
    if (holiday != null) holidaySpoken(l10n, holidayDisplayName(l10n, holiday)),
    if (day.note != null && day.note!.isNotEmpty) l10n.daySemanticsNote,
    // A day held by a shift swap: the glyph of the cell is only a mark, so
    // the swap and who it is with are said out loud.
    if (swapWith != null) l10n.daySemanticsSwap(swapWith),
    // The appointments of the phone (P6): the dot of the cell is only a
    // mark, so the count is said out loud.
    if (deviceEventCount > 0) l10n.devEventsCount(deviceEventCount),
    if (day.overtimeMinutes > 0)
      l10n.daySemanticsOvertime(durationText(l10n, day.overtimeMinutes)),
    if (day.earlyLeaveMinutes > 0)
      l10n.daySemanticsEarlyLeave(durationText(l10n, day.earlyLeaveMinutes)),
  ];
  return parts.join(', ');
}

/// The first line of a note, trimmed, for the cell («Ver la nota en el mes»).
/// The cell holds one line; everything from the first newline on is left for
/// the day detail.
String _firstNoteLine(String note) {
  final line = note.split('\n').first.trim();
  return line.isEmpty ? note.trim() : line;
}

/// One day of the month grid (`docs/diseno.md`, "Celda del día"): a soft
/// tint of the shift on `surface`, the day number top-left, the code in the
/// shift's ink with its compact time, and a 6 dp bottom bar in the shift
/// colour (equal segments with several shifts, whose codes stack). A holiday
/// turns the number red and adds a dot, a note adds a clip, today gets an
/// inner ring and a bolder number. Never colour alone: code and time are
/// always there (the time is the first thing to go when space is tight, and
/// a split shift that does not fit shows the start of its first range).
///
/// A shift with an icon (docs/paridad.md, A8) shows it BEFORE the code, but
/// only when icon and code fit side by side in the cell without shrinking the
/// code (see [shiftIconFitsInCell]); otherwise, and always on a day with
/// several shifts, the cell shows the code alone. A day with overtime or early
/// leave carries a small plus at the top right, opposite the day number and
/// before the note clip and the holiday dot (the semantics label says the
/// minutes). It sits in the row of the number, which the band of the code and
/// time never enters, so it can not cover them.
///
/// While a paint stroke runs, [painted] cells fill with the shift's disc and
/// a ring in its bar colour.
///
/// A day chosen in selection mode gets a thick border in the selection colour
/// and a slightly darker background (the disc of the shift): the shape tells
/// it apart from the ring of today and from the open day, and nothing is
/// drawn over the code or the time (H-T04-4).
class DayCell extends StatefulWidget {
  const DayCell({
    super.key,
    required this.day,
    required this.holiday,
    required this.inMonth,
    required this.isToday,
    this.painted = false,
    this.selected = false,
    this.focused = false,
    this.deviceEventCount = 0,
    this.swapWith,
    this.showNoteInMonth = false,
    this.onTap,
    this.onLongPress,
    this.focusNode,
    this.onMoveFocus,
  });

  final ResolvedDay day;
  final Holiday? holiday;

  /// False for the days of the neighbouring months shown to fill the grid.
  final bool inMonth;
  final bool isToday;

  /// The finger has touched this day in the stroke in progress.
  final bool painted;

  /// Chosen in selection mode: a thick border and a slightly darker
  /// background (not colour alone).
  final bool selected;

  /// The day open in the right pane of the two-pane month: a ring in the
  /// selection colour (no darker background: it is not a choice of days).
  final bool focused;

  /// How many appointments of the phone the day has (P6): the cell marks it
  /// with a discreet dot, and the label says how many.
  final int deviceEventCount;

  /// Who the swap applied on this day is with, or `null` when no applied swap
  /// holds it: the cell shows a small swap glyph in its row of marks (QA
  /// 0.12.1, N31) and the spoken label says it.
  final String? swapWith;

  /// «Ver la nota en el mes» (UX): the first line of the note of the day is
  /// written in the cell, in place of its clip, when it fits. Off, the cell
  /// shows the clip as always.
  final bool showNoteInMonth;

  /// Accessibility tap and long press. Pointer taps and drags go through the
  /// grid's single gesture layer, not through the cell.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final FocusNode? focusNode;

  /// Grid-relative arrow movement: one day horizontally, one week vertically.
  final ValueChanged<int>? onMoveFocus;

  static const double _noteIconSize = 11;
  static const double _dotSize = 6;
  static const double _extrasIconSize = 11;

  @override
  State<DayCell> createState() => _DayCellState();
}

class _DayCellState extends State<DayCell> {
  bool _keyboardFocused = false;

  @override
  void initState() {
    super.initState();
    // A month change recreates the date-keyed cell but keeps its positional
    // node. Attaching an already focused node need not emit onFocusChange.
    _keyboardFocused = widget.focusNode?.hasFocus ?? false;
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode _) {
    if (_keyboardFocused && mounted) setState(() {});
  }

  /// The focus ring only shows while the person uses a keyboard: with touch
  /// the app may still move the focus (to today, after switching Grid and
  /// List), and a ring nobody asked for looks like a stuck selection.
  bool get _showFocusRing =>
      _keyboardFocused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void didUpdateWidget(covariant DayCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _keyboardFocused = widget.focusNode?.hasFocus ?? false;
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) widget.onTap?.call();
      return KeyEventResult.handled;
    }
    final delta = switch (key) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      LogicalKeyboardKey.arrowUp => -7,
      LogicalKeyboardKey.arrowDown => 7,
      _ => null,
    };
    if (delta != null && widget.onMoveFocus != null) {
      if (event is KeyDownEvent || event is KeyRepeatEvent) {
        widget.onMoveFocus!(delta);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    // «Ver la nota en el mes»: whether the first line of the note fits the
    // cell depends on its room, so it is only measured when there is a line.
    final hasNoteText =
        widget.showNoteInMonth &&
        widget.day.note != null &&
        widget.day.note!.isNotEmpty;
    if (!hasNoteText) return _buildCell(context, _NoteSpot.clip);
    return LayoutBuilder(
      builder: (context, box) =>
          _buildCell(context, _noteSpot(context, box.biggest)),
    );
  }

  /// Where the note of the day is drawn when «Ver la nota en el mes» is on:
  /// on a line of its own at the bottom of the cell, over the whole width.
  /// The month grid gives the rows of such days the room of that line
  /// ([dayCellMinimumHeight]), so the code and the time keep their size; the
  /// clip of always stays only where even that room is missing. [size] is the
  /// room the cell gets, with the gap between cells included.
  _NoteSpot _noteSpot(BuildContext context, Size size) {
    final day = widget.day;
    if (!size.width.isFinite || !size.height.isFinite) return _NoteSpot.clip;
    final type = context.type;
    final scaler = MediaQuery.textScalerOf(context);
    final body = Size(size.width - Sp.cellGap, size.height - Sp.cellGap);

    // The line at the bottom takes its own height from the cell; what is left
    // must still hold the day number, the bar and, for every band, the code
    // (down to the smallest size the cell draws it at) and its time.
    final number = textHeight(type.cellDay, scaler) + Sp.xs + Sp.hair;
    var needed = number + noteLineHeightOf(context);
    if (day.shifts.isNotEmpty) {
      final overflow = day.shifts.length > _maxCellBands;
      final visible = overflow ? _maxCellBands - 1 : day.shifts.length;
      final codeStyle = day.shifts.length > 1
          ? type.cellCodeMulti
          : type.cellCode;
      final minCode = textHeight(
        codeStyle.copyWith(
          fontSize: math.min(
            AppTypography.cellCodeMinSize,
            codeStyle.fontSize!,
          ),
        ),
        scaler,
      );
      final minTime = textHeight(
        type.cellTime.copyWith(
          fontSize: math.min(
            AppTypography.cellTimeMinSize,
            type.cellTime.fontSize!,
          ),
        ),
        scaler,
      );
      needed += Sp.bar;
      for (var i = 0; i < visible; i++) {
        needed += minCode + (day.shifts[i].hasTimes ? minTime : 0);
      }
      if (overflow) needed += minCode;
      // The first band's number row is the `number` already counted.
    }
    return body.height >= needed ? _NoteSpot.bottom : _NoteSpot.clip;
  }

  Widget _buildCell(BuildContext context, _NoteSpot noteSpot) {
    final DayCell(
      :day,
      :holiday,
      :inMonth,
      :isToday,
      :painted,
      :selected,
      :focused,
      :deviceEventCount,
      :swapWith,
      :showNoteInMonth,
      :onTap,
      :onLongPress,
    ) = widget;
    final colors = context.colors;
    final type = context.type;
    final scaler = MediaQuery.textScalerOf(context);
    final brightness = colors.brightness;
    final swatches = [
      for (final s in day.shifts) s.swatch(brightness, outOfMonth: !inMonth),
    ];
    final multi = swatches.length > 1;
    // At most three bands: the first two shifts and, from the fourth shift on,
    // a neutral «+N» band for the ones the cell does not show.
    final visibleShifts = day.shifts.length > _maxCellBands
        ? _maxCellBands - 1
        : day.shifts.length;
    final hiddenShifts = day.shifts.length - visibleShifts;
    final bands = visibleShifts + (hiddenShifts > 0 ? 1 : 0);
    final lead = swatches.isEmpty
        ? ShiftSwatch.none(brightness, outOfMonth: !inMonth)
        : swatches.first;
    final hasNote = day.note != null && day.note!.isNotEmpty;
    // «Ver la nota en el mes»: the first line of the note, trimmed, only when
    // there is a note to show.
    final noteText = showNoteInMonth && hasNote
        ? _firstNoteLine(day.note!)
        : null;
    final noteAtBottom = noteSpot == _NoteSpot.bottom && noteText != null;
    // The clip marks the note unless its text is written at the bottom (when
    // the top row cannot hold the text after all, the clip is its fallback).
    final noteClip = hasNote && noteSpot != _NoteSpot.bottom;
    // The line at the bottom of the cell; the last band keeps its room.
    final noteLineHeight = noteAtBottom ? noteLineHeightOf(context) : 0.0;
    // Each band takes the share of the cell it needs (see [_bandHeights]).
    final bandFlex = _bandFlex(
      context,
      day.shifts,
      extraBottom: noteLineHeight,
    );
    final radius = Rad.cellRadius;

    // The background of the cell: the tint of the shift, its disc (a bit
    // darker) when the day is chosen or being painted, and `surfaceRaised`
    // for a day without shift. The ink of the shift keeps its contrast on
    // the disc, so the code never loses readability.
    final background = swatches.isEmpty
        ? (painted || (selected && inMonth) ? colors.surfaceRaised : lead.tint)
        : (painted || (selected && inMonth) ? lead.disc : lead.tint);

    final numberColor = lead.legible(
      holiday != null
          ? colors.holiday
          : inMonth
          ? colors.textSecondary
          : colors.textMuted,
      background: background,
    );
    final secondaryColor = lead.legible(
      colors.textMuted,
      background: background,
    );

    // The line of the note at the bottom sits in the last band: its colour is
    // the muted one made legible on that band's own background.
    final lastBandBackground = hiddenShifts > 0
        ? colors.surfaceMuted
        : swatches.isEmpty
        ? background
        : (painted || (selected && inMonth)
              ? swatches[visibleShifts - 1].disc
              : swatches[visibleShifts - 1].tint);
    final noteLineColor = hiddenShifts > 0
        ? colors.textMuted
        : (swatches.isEmpty ? lead : swatches[visibleShifts - 1]).legible(
            colors.textMuted,
            background: lastBandBackground,
          );

    // Room kept free at the top of the first band for the day number.
    final numberReserve = textHeight(type.cellDay, scaler) + Sp.xs + Sp.hair;

    // Dark mode selects in amber, light mode in the accent (docs/diseno.md).
    final selectColor = colors.isDark ? colors.highlight : colors.accent;

    final ringColor = selected || focused
        ? selectColor
        : painted
        ? (swatches.isEmpty ? colors.borderStrong : lead.bar)
        : isToday
        ? colors.todayRing
        : null;

    // The chosen day has a thick border (the shape tells it apart from the
    // ring of today and from the open day); the other rings keep their
    // stroke.
    final ringWidth = selected
        ? Sp.selectedBorder
        : focused
        ? Sp.selectionRing
        : Sp.ring;

    Widget buildBody({required bool swapBelow}) => ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (swatches.isEmpty)
            ColoredBox(color: background)
          else
            Column(
              children: [
                for (var i = 0; i < visibleShifts; i++)
                  Expanded(
                    flex: bandFlex[i],
                    child: _ShiftBand(
                      shift: day.shifts[i],
                      swatch: swatches[i],
                      painted: painted,
                      selected: selected && inMonth,
                      compact: multi,
                      topReserve: i == 0
                          ? numberReserve + (swapBelow ? _swapRowReserve : 0)
                          : 0,
                      bottomReserve: i == bands - 1
                          ? Sp.bar + noteLineHeight
                          : 0,
                    ),
                  ),
                if (hiddenShifts > 0)
                  Expanded(
                    flex: bandFlex[visibleShifts],
                    child: _OverflowBand(
                      date: day.date,
                      count: hiddenShifts,
                      bottomReserve: Sp.bar + noteLineHeight,
                    ),
                  ),
              ],
            ),
          if (swatches.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: Sp.bar,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final s in swatches)
                    Expanded(child: ColoredBox(color: s.bar)),
                ],
              ),
            ),
          if (noteAtBottom)
            Positioned(
              left: cellContentInset,
              right: cellContentInset,
              bottom: swatches.isEmpty ? 0 : Sp.bar,
              height: noteLineHeight,
              child: Text(
                noteText,
                key: ValueKey('note-text-${day.date.toIso()}'),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: _noteLineScaler(context),
                style: type.cellTime.copyWith(color: noteLineColor),
              ),
            ),
          Positioned(
            top: Sp.xs,
            left: Sp.s,
            right: Sp.xs,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${day.date.day}',
                  maxLines: 1,
                  style: type.cellDay.copyWith(
                    color: numberColor,
                    // Today is not marked by the ring colour alone: its
                    // number is the boldest.
                    fontWeight: isToday ? FontWeight.w900 : null,
                  ),
                ),
              ),
            ),
          ),
          // Everything that marks the day sits in one row at the top right,
          // opposite the day number: overtime / early-leave plus, note clip,
          // the dot of the appointments of the phone and holiday dot. The
          // first band keeps room for the number row, so none of them can
          // ever land on the code or the time.
          if (holiday != null ||
              noteClip ||
              day.hasExtras ||
              swapWith != null ||
              deviceEventCount > 0)
            Positioned.fill(
              child: _DayMarks(
                date: day.date,
                extras: day.hasExtras,
                overtimeMinutes: day.overtimeMinutes,
                note: noteClip,
                swap: swapWith != null,
                swapBelow: swapBelow,
                holiday: holiday != null,
                deviceEvents: deviceEventCount > 0,
                isToday: isToday,
                color: secondaryColor,
                dotColor: colors.holiday,
                deviceColor: lead.legible(
                  colors.accentText,
                  background: background,
                ),
              ),
            ),
          if (ringColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  // The mark of a chosen day: the border, not a badge over
                  // the code or the time (H-T04-4).
                  key: selected
                      ? ValueKey('selected-mark-${day.date.toIso()}')
                      : null,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(color: ringColor, width: ringWidth),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    // The marks go in the row beside the day number; where they do not fit
    // there, they get a row of their own under the number, and the first band
    // keeps that row free. For the swap glyph that is where not even its
    // smallest size fits (an iPhone at the largest accessibility sizes, F1 of
    // 1.3.0); for the other marks, where the row of all of them at 60 % of
    // its size does not (F7 of 1.3.0: the clip of a note and a dot sat on the
    // day number). The width is only asked for then.
    final hasMarks =
        holiday != null ||
        noteClip ||
        day.hasExtras ||
        swapWith != null ||
        deviceEventCount > 0;
    final Widget body = !hasMarks
        ? buildBody(swapBelow: false)
        : LayoutBuilder(
            builder: (context, box) => buildBody(
              swapBelow: swapWith != null
                  ? !_swapFitsBesideNumber(
                      context,
                      bodyWidth: box.maxWidth,
                      date: day.date,
                      isToday: isToday,
                      holiday: holiday != null,
                    )
                  : !_marksFitBesideNumber(
                      context,
                      bodyWidth: box.maxWidth,
                      date: day.date,
                      isToday: isToday,
                      holiday: holiday != null,
                      marks: [
                        if (holiday != null) DayCell._dotSize,
                        if (day.hasExtras) DayCell._extrasIconSize,
                        if (noteClip) DayCell._noteIconSize,
                        if (deviceEventCount > 0) DayCell._dotSize,
                      ],
                    ),
            ),
          );
    final paddedBody = Padding(
      padding: const EdgeInsets.all(Sp.cellGap / 2),
      child: body,
    );
    final semantics = Semantics(
      container: true,
      button: true,
      selected: selected || focused,
      focusable: onTap != null,
      focused: _keyboardFocused,
      excludeSemantics: true,
      label: daySemanticsLabel(
        context,
        day: day,
        holiday: holiday,
        isToday: isToday,
        selected: selected,
        deviceEventCount: deviceEventCount,
        swapWith: swapWith,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
      child: _showFocusRing
          ? DecoratedBox(
              key: ValueKey('keyboard-focus-${day.date.toIso()}'),
              // Outside the existing day/selection ring; no layout changes.
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: colors.accent, width: Sp.ring),
              ),
              child: paddedBody,
            )
          : paddedBody,
    );
    if (onTap == null) return semantics;
    return Focus(
      focusNode: widget.focusNode,
      includeSemantics: false,
      onFocusChange: (value) => setState(() => _keyboardFocused = value),
      onKeyEvent: _onKeyEvent,
      child: semantics,
    );
  }
}

/// The height of a cell that has room for the time under the code (the code
/// and the time lines, the row of the day number, the bottom bar and the gap
/// between cells), at the user's text size, up to [limit] dp: the two-pane
/// month keeps its rows at least this tall and scrolls instead (a landscape
/// phone), so a cell is never only a code.
///
/// The lines are measured, not estimated (see [textHeight]): the space
/// reserved for a line is the space it really takes, so the content of the
/// cell never overflows it.
///
/// The limit grows with the text (80 dp at the normal size), so the code of
/// the cell can grow too instead of being squeezed (H-T18-5).
double dayCellHeightWithTime(
  BuildContext context, {
  double? limit,
  TextScaler? textScaler,
}) {
  final type = context.type;
  final scaler = textScaler ?? MediaQuery.textScalerOf(context);
  final height =
      textHeight(type.cellDay, scaler) +
      Sp.xs +
      Sp.hair +
      textHeight(type.cellCode, scaler) +
      textHeight(type.cellTime, scaler) +
      Sp.bar +
      Sp.cellGap;
  final max = limit ?? 80 * scaler.scale(1);
  return height.clamp(0, max);
}

/// The room each band of a cell needs, top to bottom: its code and time
/// lines, plus the row of the day number for the first band and the bar for
/// the last one. The «+N» band that closes a day of four shifts or more has
/// no time.
///
/// A cell never draws more than [_maxCellBands] bands: with four or more
/// shifts the third one is the neutral «+N» of [_OverflowBand]. A day with six
/// shifts therefore takes exactly the room of a day with four.
List<double> _bandHeights(
  BuildContext context,
  List<ShiftType> shifts, [
  TextScaler? textScaler,
]) {
  final type = context.type;
  final scaler = textScaler ?? MediaQuery.textScalerOf(context);
  final number = textHeight(type.cellDay, scaler) + Sp.xs + Sp.hair;
  final codeLine = textHeight(type.cellCodeMulti, scaler);
  final timeLine = textHeight(type.cellTime, scaler);
  final overflow = shifts.length > _maxCellBands;
  final visible = overflow ? _maxCellBands - 1 : shifts.length;
  final bands = visible + (overflow ? 1 : 0);
  return [
    for (var i = 0; i < bands; i++)
      codeLine +
          (i < visible && shifts[i].hasTimes ? timeLine : 0) +
          (i == 0 ? number : 0) +
          (i == bands - 1 ? Sp.bar : 0),
  ];
}

/// The bands share the height of the cell in proportion to what each one
/// needs ([_bandHeights]), so a cell that is exactly as tall as the sum gives
/// every band its room and one that is taller (a row stretched by another day
/// of the week) gives them all a bit more.
///
/// [extraBottom] is the height of the line of the note written at the bottom
/// of the cell (see [_NoteSpot.bottom]): the last band gives it its room.
List<int> _bandFlex(
  BuildContext context,
  List<ShiftType> shifts, {
  double extraBottom = 0,
}) {
  if (shifts.length < 2) return const [1];
  final heights = _bandHeights(context, shifts);
  return [
    for (var i = 0; i < heights.length; i++)
      math.max(
        1,
        ((heights[i] + (i == heights.length - 1 ? extraBottom : 0)) * 100)
            .round(),
      ),
  ];
}

/// The height a cell needs for the bands of [shifts]: the sum of what each
/// band needs (see [_bandHeights]) plus the gap between cells, never less
/// than a cell with a single shift. The tallest band does not set the pace:
/// the bands share the cell in proportion to their own needs.
double dayCellHeightForShifts(
  BuildContext context,
  List<ShiftType> shifts, {
  TextScaler? textScaler,
}) {
  final single = dayCellHeightWithTime(context, textScaler: textScaler);
  if (shifts.length < 2) return single;
  final sum = _bandHeights(
    context,
    shifts,
    textScaler,
  ).fold<double>(0, (a, b) => a + b);
  return math.max(single, sum + Sp.cellGap);
}

/// The most the line of the note grows with the reader's text size. The cells
/// are narrow: at the largest accessibility size the first line showed as
/// «Q…» (1.2.0 QA, iPhone F9); at this size a few letters of it fit.
const double noteLineMaxTextScale = 1.3;

TextScaler _noteLineScaler(BuildContext context, [TextScaler? textScaler]) =>
    (textScaler ?? MediaQuery.textScalerOf(context)).clamp(
      maxScaleFactor: noteLineMaxTextScale,
    );

/// The most the text of the cells of the month grid grows with the reader's
/// text size in the two-pane month (a landscape phone or a tablet): there the
/// grid is short and at x2.0 only one or two rows of weeks fitted next to the
/// pane (QA 0.12.1, C2). The code and the time keep a readable size; the day
/// card, the pane and the rest of the screen keep the reader's.
const double splitGridMaxTextScale = 1.5;

/// The text scaler the month grid measures its rows and draws its cells with:
/// the reader's, up to [splitGridMaxTextScale] when the month has two panes.
/// The month screen measures with it and [MonthGrid] draws with it, so the
/// rows are as tall as the cells need.
TextScaler monthGridTextScaler(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  return Adaptive.useSplit(MediaQuery.sizeOf(context))
      ? scaler.clamp(maxScaleFactor: splitGridMaxTextScale)
      : scaler;
}

/// The height of the line of the note at the bottom of a cell: one line of
/// the time's style at the user's text size (up to [noteLineMaxTextScale]),
/// measured like every other line of the cell.
double noteLineHeightOf(BuildContext context, {TextScaler? textScaler}) =>
    textHeight(context.type.cellTime, _noteLineScaler(context, textScaler));

/// Whether the note of [day] needs the line of its own at the bottom of the
/// cell: «Ver la nota en el mes» is on and the day has a note. The note is
/// always written there, on every width and in every orientation (it used to
/// move beside the day number on a wide cell, 1.2.0 QA, iPad F4).
///
/// It does not depend on the height of the cell, so the cell and the month
/// grid always agree: the cell writes the note at the bottom when this is true
/// and the grid ([monthGridMinimumRowHeights]) gives its row the room of the
/// line. [cellWidth], [holiday] and [deviceEvents] are kept for the callers;
/// the line takes the whole width of the cell.
bool dayNeedsBottomNoteLine(
  BuildContext context,
  ResolvedDay day, {
  required bool showNoteInMonth,
  required double cellWidth,
  bool holiday = false,
  bool deviceEvents = false,
}) {
  final note = day.note;
  return showNoteInMonth && note != null && note.isNotEmpty;
}

/// The least height the row of [day] needs: what its shifts take
/// ([dayCellHeightForShifts]) plus, when the note has to be written on a line
/// of its own ([dayNeedsBottomNoteLine]), that line. A day without shifts has
/// room to spare for it. Rows take the tallest of their days, never one line
/// per note.
double dayCellMinimumHeight(
  BuildContext context,
  ResolvedDay day, {
  required bool showNoteInMonth,
  required double cellWidth,
  bool holiday = false,
  bool deviceEvents = false,
  TextScaler? textScaler,
}) {
  final base = dayCellHeightForShifts(
    context,
    day.shifts,
    textScaler: textScaler,
  );
  if (day.shifts.isEmpty ||
      !dayNeedsBottomNoteLine(
        context,
        day,
        showNoteInMonth: showNoteInMonth,
        cellWidth: cellWidth,
        holiday: holiday,
        deviceEvents: deviceEvents,
      )) {
    return base;
  }
  return base + noteLineHeightOf(context, textScaler: textScaler);
}

/// Where the first line of the note goes with «Ver la nota en el mes» on.
enum _NoteSpot {
  /// On a line of its own at the bottom of the cell, over its whole width.
  /// Always there, whatever the width of the cell or the orientation: the
  /// note used to sit beside the day number on a wide cell and at the foot on
  /// a narrow one, so the iPad showed it in two places (1.2.0 QA, iPad F4).
  bottom,

  /// The clip of always: the cell has no room for the text.
  clip,
}

/// The width of the day number of a cell at the user's text size.
double _numberWidth(BuildContext context, CivilDate date, bool isToday) {
  final numberStyle = context.type.cellDay.copyWith(
    fontWeight: isToday ? FontWeight.w900 : null,
  );
  final painter = TextPainter(
    text: TextSpan(text: '${date.day}', style: numberStyle),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// The extras mark of a cell: the text («+2 h», `null` for an early leave,
/// which keeps the small plus), its style, the size it is drawn at in the row
/// of marks and the font size before the row shrinks.
({String? text, TextStyle style, double width, double height, double font})
_extraMetrics(BuildContext context, int overtimeMinutes, Color color) {
  final text = overtimeMinutes > 0
      ? overtimeCellText(context, overtimeMinutes)
      : null;
  final style = context.type.cellTime.copyWith(
    color: color,
    fontWeight: FontWeight.w700,
  );
  var width = DayCell._extrasIconSize;
  var height = DayCell._extrasIconSize;
  var font = 0.0;
  if (text != null) {
    final measure = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    // Fitted to the height of the row of marks, but never drawn under the
    // smallest size the cell draws its time at (8 dp): 11 dp of height
    // gave about 7 pt (1.1.0 QA, F12).
    final fontSize = style.fontSize!;
    final share = math.max(
      DayCell._extrasIconSize / measure.height,
      AppTypography.cellTimeMinSize / fontSize,
    );
    height = measure.height * share;
    width = measure.width * share;
    font = fontSize * share;
    measure.dispose();
  }
  return (text: text, style: style, width: width, height: height, font: font);
}

/// The marks of a day, in one row at the top right (opposite the day number):
/// the plus of overtime / early leave, the clip of the note, the dot of the
/// appointments of the phone and the dot of a holiday, right to left. The
/// first band of the cell keeps that row free, so they can never land on the
/// code or the time. In a cramped cell (a 320 dp phone, large text, several
/// marks) the row shrinks to what the number leaves, down to 60 % of its
/// size, rather than leave the cell.
class _DayMarks extends StatelessWidget {
  const _DayMarks({
    required this.date,
    required this.extras,
    this.overtimeMinutes = 0,
    required this.note,
    this.swap = false,
    this.swapBelow = false,
    required this.holiday,
    required this.deviceEvents,
    required this.isToday,
    required this.color,
    required this.dotColor,
    required this.deviceColor,
  });

  final CivilDate date;
  final bool extras;
  final int overtimeMinutes;
  final bool note;

  /// The day is held by an applied shift swap (the glyph of two arrows).
  final bool swap;

  /// The swap glyph does not fit beside the day number (see
  /// [_swapFitsBesideNumber]): the row of marks is drawn under the number, on
  /// a row of its own that the first band keeps free ([_swapRowReserve]).
  final bool swapBelow;
  final bool holiday;

  /// The day has appointments of the phone (P6): a discreet dot of its own,
  /// next to the dot of the holiday (never on the code or the time).
  final bool deviceEvents;
  final bool isToday;
  final Color color;
  final Color dotColor;

  /// Colour of the dot of the appointments.
  final Color deviceColor;

  @override
  Widget build(BuildContext context) {
    final numberWidth = _numberWidth(context, date, isToday);

    // The extras mark (A6): «+2 h» with the sum of the day's extra hours
    // (schema v7), drawn at the height of the row of marks; only an early
    // leave keeps the small «+».
    final (
      text: extraText,
      style: extraStyle,
      width: extraWidth,
      height: extraHeight,
      font: extraFont,
    ) = _extraMetrics(
      context,
      overtimeMinutes,
      color,
    );
    // The hours as text, or (when they do not fit beside the number at a
    // legible size) the small plus: the amount is in the spoken label and the
    // detail of the day.
    Widget extraMark({required bool asText}) => extraText == null || !asText
        ? Icon(
            AppIcons.extras,
            key: ValueKey('extras-mark-${date.toIso()}'),
            size: DayCell._extrasIconSize,
            color: color,
          )
        : SizedBox(
            width: extraWidth,
            height: extraHeight,
            child: FittedBox(
              child: Text(
                extraText,
                key: ValueKey('extras-mark-${date.toIso()}'),
                maxLines: 1,
                softWrap: false,
                style: extraStyle,
              ),
            ),
          );
    final inset = holiday ? Sp.s : Sp.xs;

    return LayoutBuilder(
      builder: (context, box) {
        // Number: 8 dp from the left edge, then a gap before the marks.
        final free = box.maxWidth - inset - Sp.s - numberWidth - Sp.xs;

        // The marks that are drawn. A swap glyph never reaches the day number
        // (QA 0.12.1, Astra): with it on, the marks go in order of what they
        // tell while they fit in what the number leaves, even shrunk to 60 %
        // of their size; the rest stay in the spoken label and in the detail
        // of the day. Without it the row works as it always did.
        // Under the number the row has the width of the cell, so the marks
        // that did not fit beside it come back.
        final room = swapBelow ? box.maxWidth - Sp.s - inset : free + Sp.hair;
        final marks = swap
            ? _marksThatFit(
                room: room,
                extras: extras,
                note: note,
                device: deviceEvents,
                holiday: holiday,
              )
            : (
                extras: extras,
                note: note,
                swap: false,
                device: deviceEvents,
                holiday: holiday,
              );

        // The hours of the extras are drawn as text only where they fit beside
        // the number at a legible size (never under the smallest size of a
        // time in a cell, 8 dp, and never over the room of the number). Where
        // they do not, with the clip of the note and the dots next to them,
        // they become the small plus; the amount is in the spoken label and in
        // the detail of the day.
        double naturalOf({required bool asText}) {
          final widths = [
            if (marks.extras)
              (extraText != null && asText)
                  ? extraWidth
                  : DayCell._extrasIconSize,
            if (marks.note) DayCell._noteIconSize,
            if (marks.swap) DayCell._noteIconSize,
            if (marks.device) DayCell._dotSize,
            if (marks.holiday) DayCell._dotSize,
          ];
          return widths.fold<double>(0, (x, y) => x + y) +
              (widths.length - 1) * Sp.xs;
        }

        final minTextScale = extraText == null
            ? 0.6
            : math.min(1.0, AppTypography.cellTimeMinSize / extraFont);
        // The gap before the marks (4 dp) may give up half of itself. (The
        // row under the number keeps the height of the plus: the hours stay
        // in the spoken label and in the detail of the day.)
        final showText =
            !swapBelow &&
            extraText != null &&
            naturalOf(asText: true) * minTextScale <= room + 0.01;
        final natural = naturalOf(asText: showText);
        // The row shrinks to what the number leaves. With the hours as text
        // that is all it takes. Otherwise it may go down to 60 % of its size
        // and take a bit more room than the number leaves in a cell too
        // narrow for anything else: the plus and the dots stay seen.
        final width = showText || swap || swapBelow
            ? math.min(natural, room).clamp(0.0, box.maxWidth - inset)
            : math.max(free, natural * 0.6).clamp(0.0, box.maxWidth - inset);
        final rowHeight = showText
            ? math.max(DayCell._noteIconSize, extraHeight)
            : DayCell._noteIconSize;
        return Padding(
          padding: EdgeInsets.only(
            top: swapBelow
                ? textHeight(
                        context.type.cellDay,
                        MediaQuery.textScalerOf(context),
                      ) +
                      Sp.xs +
                      Sp.hair
                : Sp.xs + Sp.hair,
            right: inset,
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: width,
              height: rowHeight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: rowHeight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, mark) in [
                        if (marks.extras) extraMark(asText: showText),
                        if (marks.note)
                          Icon(
                            AppIcons.note,
                            size: DayCell._noteIconSize,
                            color: color,
                          ),
                        // Two arrows in the ink of the other marks (the same
                        // contrast as the clip of the note), never colour
                        // alone: the glyph is the mark and the label says
                        // who the swap is with.
                        if (marks.swap)
                          Icon(
                            AppIcons.swap,
                            key: ValueKey('swap-mark-${date.toIso()}'),
                            size: DayCell._noteIconSize,
                            color: color,
                          ),
                        if (marks.device)
                          DecoratedBox(
                            key: ValueKey('device-event-mark-${date.toIso()}'),
                            decoration: BoxDecoration(
                              color: deviceColor,
                              shape: BoxShape.circle,
                            ),
                            child: const SizedBox.square(
                              dimension: DayCell._dotSize,
                            ),
                          ),
                        if (marks.holiday)
                          DecoratedBox(
                            key: ValueKey('holiday-dot-${date.toIso()}'),
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                            child: const SizedBox.square(
                              dimension: DayCell._dotSize,
                            ),
                          ),
                      ].indexed) ...[
                        if (i > 0) const SizedBox(width: Sp.xs),
                        mark,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Height the first band keeps free under the day number when the swap glyph
/// has a row of its own there ([_swapFitsBesideNumber] says no).
const double _swapRowReserve = DayCell._noteIconSize + Sp.hair;

/// Whether the swap glyph, at its smallest size (60 % of itself), fits in the
/// row of marks beside the day number. It does at every text size up to the
/// larger ones; at the largest accessibility sizes of a phone the number takes
/// the whole width of the cell and the glyph moves under it instead of
/// disappearing (F1 of 1.3.0). [bodyWidth] is the width of the cell without
/// the gap between cells.
bool _swapFitsBesideNumber(
  BuildContext context, {
  required double bodyWidth,
  required CivilDate date,
  required bool isToday,
  required bool holiday,
}) {
  final inset = holiday ? Sp.s : Sp.xs;
  final free =
      bodyWidth - inset - Sp.s - _numberWidth(context, date, isToday) - Sp.xs;
  return DayCell._noteIconSize * 0.6 <= free + Sp.hair + 0.01;
}

/// The text size (times the normal) from which the marks of a cell without a
/// swap glyph may take a row under the day number ([_marksFitBesideNumber]).
const double _marksBelowFromScale = 1.6;

/// Whether the row of [marks] (the widths of the marks of a cell without a
/// swap glyph), each at 60 % of its size, fits beside the day number. It does
/// at every size but the largest accessibility ones of a phone, where the
/// number takes the whole cell and the marks would sit on top of it (F7 of
/// 1.3.0): they move under the number, as the swap glyph does.
bool _marksFitBesideNumber(
  BuildContext context, {
  required double bodyWidth,
  required CivilDate date,
  required bool isToday,
  required bool holiday,
  required List<double> marks,
}) {
  // Only with large text: at the usual sizes the rows have no room to spare
  // for one more line, and the row of marks has always shrunk beside the
  // number there.
  if (MediaQuery.textScalerOf(context).scale(10) / 10 < _marksBelowFromScale) {
    return true;
  }
  final inset = holiday ? Sp.s : Sp.xs;
  final free =
      bodyWidth - inset - Sp.s - _numberWidth(context, date, isToday) - Sp.xs;
  final natural =
      marks.fold<double>(0, (x, y) => x + y) + (marks.length - 1) * Sp.xs;
  return natural * 0.6 <= free + Sp.hair + 0.01;
}

/// Which marks of a cell with a swap glyph are drawn: in the order swap,
/// holiday dot, extras plus, note clip, appointments dot, each one while the
/// row (each mark down to 60 % of its size) fits in [room], so the marks never
/// reach the day number. The swap glyph, first in the order, always stays: it
/// is what tells a day held by a swap from a day with no data. A mark that does not fit is left out of the cell
/// (it is still in the spoken label and in the detail of the day).
({bool extras, bool note, bool swap, bool device, bool holiday}) _marksThatFit({
  required double room,
  required bool extras,
  required bool note,
  required bool device,
  required bool holiday,
}) {
  final order = <(String, double)>[
    ('swap', DayCell._noteIconSize),
    if (holiday) ('holiday', DayCell._dotSize),
    if (extras) ('extras', DayCell._extrasIconSize),
    if (note) ('note', DayCell._noteIconSize),
    if (device) ('device', DayCell._dotSize),
  ];
  final kept = <String>{};
  var used = 0.0;
  for (final (name, width) in order) {
    final next = used + (kept.isEmpty ? 0 : Sp.xs) + width;
    // The swap glyph is never left out: a day held by a swap would look like
    // a day with no data (F1 of 1.3.0).
    if (name != 'swap' && next * 0.6 > room + 0.01) continue;
    kept.add(name);
    used = next;
  }
  return (
    extras: kept.contains('extras'),
    note: kept.contains('note'),
    swap: kept.contains('swap'),
    device: kept.contains('device'),
    holiday: kept.contains('holiday'),
  );
}

/// The band that says how many shifts of the day the cell does not show
/// («+N»). It is the third band of a day with four or more shifts: neutral
/// on purpose (`surfaceMuted` and its border, `textMuted`), never in the
/// colour of a shift, so it can not be taken for one more shift. The spoken
/// label of the cell still names every shift of the day.
class _OverflowBand extends StatelessWidget {
  const _OverflowBand({
    required this.date,
    required this.count,
    required this.bottomReserve,
  });

  final CivilDate date;
  final int count;

  /// Space kept free at the bottom for the colour bar.
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        border: Border(
          top: BorderSide(color: colors.borderStrong, width: Sp.hair),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomReserve),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: cellContentInset),
              child: Text(
                context.l10n.dayCellMoreShifts(count),
                key: ValueKey('cell-overflow-${date.toIso()}'),
                maxLines: 1,
                softWrap: false,
                style: context.type.cellCodeMulti.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One shift's share of the cell: its tint, code and time.
///
/// The code grows with the user's text, up to what fits the cell (by its
/// width and by the room the time leaves): with large text it reads as big
/// as the cell allows instead of shrinking to a speck (H-T18-5). The time is
/// always there: the grid gives the rows the height it needs (see
/// [dayCellHeightWithTime]) and the screen scrolls when they do not fit.
class _ShiftBand extends StatelessWidget {
  const _ShiftBand({
    required this.shift,
    required this.swatch,
    required this.painted,
    required this.selected,
    required this.compact,
    required this.topReserve,
    required this.bottomReserve,
  });

  final ShiftType shift;
  final ShiftSwatch swatch;
  final bool painted;

  /// The day is chosen: the band is a bit darker (the disc of the shift).
  final bool selected;

  /// Several shifts share the cell: smaller code and no icon.
  final bool compact;

  /// Space kept free at the top (day number) and bottom (bar).
  final double topReserve;
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final scaler = MediaQuery.textScalerOf(context);
    final codeStyle = compact ? type.cellCodeMulti : type.cellCode;
    final icon = compact ? null : shift.icon;
    final background = painted || selected ? swatch.disc : swatch.tint;
    final ink = swatch.legible(swatch.ink, background: background);
    final timeColor = swatch.legible(
      context.colors.textMuted,
      background: background,
    );

    return ColoredBox(
      color: background,
      child: Padding(
        padding: EdgeInsets.only(top: topReserve, bottom: bottomReserve),
        child: LayoutBuilder(
          builder: (context, box) {
            final timeStyle = type.cellTime;
            // The room of the content of the cell: it keeps the width of its
            // own thickest border free, so the border of a chosen day never
            // covers the code, the icon or the time.
            final room = box.maxWidth - 2 * cellContentInset;
            // The time of the cell: the whole range of the shift when it
            // fits, the start of the shift when it does not. At least the
            // start is always there (H-T18-6).
            final time = cellTimeInCell(
              shift: shift,
              style: timeStyle,
              scaler: scaler,
              width: box.maxWidth,
              hour12: AppDateFormat.of(context).hour12,
            );
            // The time keeps its line whatever happens: the cell is never
            // only a code («nunca solo color»).
            final timeLine = time == null
                ? 0.0
                : textHeight(timeStyle.copyWith(fontSize: time.size), scaler);
            // The code grows with the user's text, up to what fits the cell.
            final size = cellCodeSize(
              code: shift.code,
              style: codeStyle,
              scaler: scaler,
              width: box.maxWidth,
              height: box.maxHeight - timeLine,
            );
            final sizedCodeStyle = codeStyle.copyWith(
              fontSize: size,
              color: ink,
            );
            final codeText = Text(
              shift.code,
              maxLines: 1,
              style: sizedCodeStyle,
            );
            // Even the minimum can be wider than a narrow cell (e.g. WWW
            // at text x2). Fit that code alone, preserving the time's size.
            final Widget code =
                textWidth(shift.code, sizedCodeStyle, scaler) > room
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: cellContentInset,
                    ),
                    child: FittedBox(fit: BoxFit.scaleDown, child: codeText),
                  )
                : codeText;
            // The icon never stands taller than the code it precedes, and it
            // is only measured when the shift has one.
            final double iconSize = icon == null
                ? 0
                : math.min(
                    scaler.scale(cellIconSize),
                    textHeight(sizedCodeStyle, scaler),
                  );
            final showIcon =
                icon != null &&
                shiftIconFitsInCell(
                  code: shift.code,
                  codeStyle: sizedCodeStyle,
                  scaler: scaler,
                  width: box.maxWidth,
                  iconSize: iconSize,
                );
            final column = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showIcon)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShiftIconGlyph(
                        key: const ValueKey('cell-icon'),
                        icon: icon,
                        size: iconSize,
                        color: ink,
                      ),
                      const SizedBox(width: Sp.hair),
                      code,
                    ],
                  )
                else
                  code,
                if (time != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          time.text,
                          maxLines: 1,
                          softWrap: false,
                          style: timeStyle.copyWith(
                            fontSize: time.size,
                            color: timeColor,
                          ),
                        ),
                        // The shift has two segments and the cell does not say
                        // when the second one starts: a dot says it (H-T23-1).
                        if (time.twoSegments) ...[
                          const SizedBox(width: Sp.hair),
                          Container(
                            key: const ValueKey('cell-two-segments'),
                            width: Sp.cellSegmentDot,
                            height: Sp.cellSegmentDot,
                            decoration: BoxDecoration(
                              color: ink,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            );
            // The grid reserves these lines. A long time must never scale
            // the code with it: only the time representation adapts.
            return Center(
              // Small previews may still need fitting; the month reserves enough
              // height for every band's code and time before reaching here.
              child:
                  compact &&
                      box.maxHeight <
                          textHeight(sizedCodeStyle, scaler) + timeLine
                  ? FittedBox(fit: BoxFit.scaleDown, child: column)
                  : column,
            );
          },
        ),
      ),
    );
  }
}

/// The height of a line of [style] at the user's text scale: the real height
/// of the text, not the nominal one (the engine rounds the line up to a whole
/// pixel, and the font's own leading can add more), so the space reserved for
/// a line is the space the line really takes.
///
/// The glyphs do not change the height of the line, so a digit is enough to
/// measure it.
///
/// The measures are cached by style and scale (see [_textHeights]): the
/// grid measures the same styles in every cell, and the answer is always the
/// same.
double textHeight(TextStyle style, TextScaler scaler) {
  final key = (style, scaler);
  final cached = _textHeights.remove(key);
  if (cached != null) {
    _textHeights[key] = cached;
    return cached;
  }
  final painter = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  _rememberMeasure(_textHeights, key, height);
  return height;
}

/// Heights and widths already measured, by style (and text, for the widths)
/// and text scale. The styles of the design are few and measured over and
/// over; the size a code is fitted to is different in every cell, so the
/// cache keeps only the last [_textMeasureCacheSize] measures.
final LinkedHashMap<Object, double> _textHeights = LinkedHashMap();
final LinkedHashMap<Object, double> _textWidths = LinkedHashMap();

/// How many measures are kept. The styles of the design are measured in
/// every cell of the grid, so they stay in the cache; the fitted sizes, one
/// per cell, are the ones that fall out.
const int _textMeasureCacheSize = 256;

/// Read-only cache keys, oldest first, for verifying the bounded LRU policy.
@visibleForTesting
({List<Object> heights, List<Object> widths}) get debugCellMeasureKeys => (
  heights: List.unmodifiable(_textHeights.keys),
  widths: List.unmodifiable(_textWidths.keys),
);

@visibleForTesting
void debugClearCellMeasures() {
  _textHeights.clear();
  _textWidths.clear();
}

/// Remembers a measure and drops the oldest ones when the cache is full.
void _rememberMeasure(
  LinkedHashMap<Object, double> cache,
  Object key,
  double value,
) {
  cache[key] = value;
  while (cache.length > _textMeasureCacheSize) {
    cache.remove(cache.keys.first);
  }
}

/// The time of a cell: the whole range of the shift ("22–06") when it fits
/// in the width of the cell, the start of the shift ("22") when it does not.
/// At least the start is always there, in small: the cell is never only a
/// code (H-T18-6, «nunca solo color»).
///
/// A split shift says the start of each range ("09/17") when its two full
/// ranges do not fit, and keeps the start alone ("09") with the dot of the
/// two segments when even that does not fit (H-T23-1).
///
/// The size is the one of [style] (the user's text), down to [minSize] when
/// the width of the cell asks for it. Null when the shift has no schedule.
({String text, double size, bool twoSegments})? cellTimeInCell({
  required ShiftType shift,
  required TextStyle style,
  required TextScaler scaler,
  required double width,
  double minSize = AppTypography.cellTimeMinSize,
  bool hour12 = false,
}) {
  final base = style.fontSize!;
  // The room of the cell: the width of its own thickest border is kept
  // free, so the border of a chosen day never covers the text.
  final room = width - 2 * cellContentInset;
  final full = shift.compactTimeRange(hour12: hour12);
  if (full == null) return null;

  /// The size at which [text] fits in the room of the cell.
  double sizeThatFits(String text, double available) {
    final measured = textWidth(text, style, scaler);
    return measured <= 0 ? base : base * available / measured;
  }

  /// Whether [text] fits in the room of the cell at [minSize].
  bool fitsAtMin(String text, double available) =>
      textWidth(text, style.copyWith(fontSize: minSize), scaler) <= available;

  ({String text, double size}) pick(String text, double available) =>
      (text: text, size: sizeThatFits(text, available).clamp(minSize, base));

  if (fitsAtMin(full, room)) {
    final picked = pick(full, room);
    return (text: picked.text, size: picked.size, twoSegments: false);
  }
  final starts = shift.compactSplitStarts(hour12: hour12);
  if (starts != null && fitsAtMin(starts, room)) {
    final picked = pick(starts, room);
    return (text: picked.text, size: picked.size, twoSegments: false);
  }
  final startRoom =
      room - (shift.hasSegment2 ? Sp.hair + Sp.cellSegmentDot : 0);
  final start = shift.compactStart(hour12: hour12) ?? full;
  // Minutes stay visible when they fit. In a narrow cell keep the hour
  // (09 for 09:30); the exact start and both segments remain in the detail
  // and the cell's spoken label.
  final compactStart = shift.compactStartHour(hour12: hour12) ?? start;
  final picked = pick(
    fitsAtMin(start, startRoom) ? start : compactStart,
    startRoom,
  );
  return (text: picked.text, size: picked.size, twoSegments: shift.hasSegment2);
}

/// The size (dp, before the user's text scale) at which the code of a cell
/// is drawn: the size of [style], but never bigger than what fits the cell
/// — by its [width] and by the [height] it has left — and never smaller than
/// [minSize], so the code always reads (H-T18-5).
///
/// The width is measured with the user's text scale, like the rest of the
/// cell, and keeps the width of the cell's own border free (see
/// [cellContentInset]): the code is drawn inside the border of a chosen day.
/// The height is the room the line of the code has, and it is the *real*
/// height of the line that counts (see [textHeight]): a cell shorter than the
/// one the month grid reserves (the picture that is shared, the small
/// preview) gets a smaller code instead of an overflow.
double cellCodeSize({
  required String code,
  required TextStyle style,
  required TextScaler scaler,
  required double width,
  required double height,
  double minSize = AppTypography.cellCodeMinSize,
}) {
  final base = style.fontSize!;
  // By width: the code as it would be drawn, measured with the user's text.
  // The room of the cell keeps the width of its own thickest border free.
  final measured = textWidth(code, style, scaler);
  final byWidth = measured <= 0
      ? base
      : base *
            (width - 2 * cellContentInset).clamp(0, double.infinity) /
            measured;
  final floor = math.min(minSize, base);
  var size = math.min(base, byWidth);
  // By height: the line of the code must fit in what is left.
  var line = textHeight(style.copyWith(fontSize: size), scaler);
  for (var i = 0; i < 8 && line > height && size > floor; i++) {
    size = line <= 0 ? floor : math.max(floor, size * height / line - 0.05);
    line = textHeight(style.copyWith(fontSize: size), scaler);
  }
  return size.clamp(floor, base);
}

/// The width of [text] in [style] with the user's text scale.
///
/// The measures are cached (see [textHeight]): the same code is measured in
/// every cell of the grid.
double textWidth(String text, TextStyle style, TextScaler scaler) {
  final key = (text, style, scaler);
  final cached = _textWidths.remove(key);
  if (cached != null) {
    _textWidths[key] = cached;
    return cached;
  }
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  _rememberMeasure(_textWidths, key, width);
  return width;
}

/// Size (dp, before text scaling) of the icon beside the code in a cell.
const double cellIconSize = 12;

/// The rule that decides whether a cell [width] draws the icon before the
/// code: only when icon + gap + the code at its own size fit inside the
/// border of the cell (the thickest one, [cellContentInset] at each side)
/// with a margin of [Sp.hair] / 2 at each side, so the icon never makes the
/// code smaller and the border never covers it.
/// Measured with the user's text scale. On a 320 dp phone (cells of about
/// 42 dp, since the grid keeps the same page padding as the cards) a
/// single letter shows its icon at normal text size and not with larger text;
/// a code of 2 or 3 characters keeps the code alone until the cell is wide
/// (tablets, landscape).
bool shiftIconFitsInCell({
  required String code,
  required TextStyle codeStyle,
  required TextScaler scaler,
  required double width,
  double? iconSize,
}) {
  final needed =
      textWidth(code, codeStyle, scaler) +
      Sp.hair +
      (iconSize ?? scaler.scale(cellIconSize));
  return needed <= width - 2 * cellContentInset - Sp.hair;
}
