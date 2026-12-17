import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/theme_context.dart';
import 'keyboard_done_bar.dart';

/// The one way to open a bottom sheet: root navigator, scroll-controlled
/// (tall content and the keyboard never clip it), safe area, max content
/// width, and the theme's radius and drag handle.
///
/// With [padded] the builder's content is wrapped in [AppSheetBody]
/// (scroll view, page gutter, keyboard inset), the layout most sheets want.
/// Without it the builder owns its layout (lists with their own scroll,
/// search sheets) and the keyboard inset.
///
/// A text field that has the focus when the sheet opens loses it for good: the
/// route below would otherwise give it the focus back when the sheet closes
/// and the keyboard would pop up again, as the day note did after saving an
/// overtime block (1.1.0 QA, iPhone F5). Anything else that has the focus (a
/// button a keyboard user pressed to open the sheet) keeps it and gets it
/// back, as the framework does.
///
/// A sheet whose content may be as tall as the screen (a long form) passes
/// [maxHeightShare]: it then stops short of the top, so a band of the dimmed
/// area is always left to tap and close it. Without it such a sheet fills
/// the screen under the status bar, where the scrim cannot be reached (1.4.0
/// QA, Android F1).
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool padded = false,
  bool isDismissible = true,
  bool enableDrag = true,
  double? maxHeightShare,
}) {
  final barrierLabel = context.l10n.close;
  dropTextFocus();
  return showModalBottomSheet<T>(
    context: Navigator.of(context, rootNavigator: true).context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    // The dimmed area is a button for TalkBack: it says what it does (it
    // read «Sombreado», H-T18-3).
    barrierLabel: barrierLabel,
    constraints: const BoxConstraints(maxWidth: Sp.maxContentWidth),
    builder: (ctx) {
      final body = padded ? AppSheetBody(child: builder(ctx)) : builder(ctx);
      if (maxHeightShare == null) return body;
      return ConstrainedBox(
        constraints: BoxConstraints(
          // The drag handle sits above the content and is part of the share.
          maxHeight: math.max(
            0,
            MediaQuery.sizeOf(ctx).height * maxHeightShare -
                kMinInteractiveDimension,
          ),
        ),
        child: body,
      );
    },
  );
}

/// Standard sheet body: bottom safe area, page gutter, keyboard inset.
///
/// Tapping an empty part of the sheet closes the keyboard, and while a
/// number pad is up (it has no Return key on iOS) a [KeyboardDoneBar] sits
/// above it (1.1.0 QA, F4). Buttons and fields take their own taps first.
/// The field being typed in is scrolled above the pad and the bar, so the
/// person never types blind (1.2.0 QA, iPhone F5).
///
/// With a [footer] (the sheet's main button) it is pinned under the scrolling
/// form, so it is on screen however long the form or large the text (QA M3 and
/// M5). It joins the end of the form instead, and scrolls with it, when the
/// keyboard is up or when pinned it would take more than [maxPinnedShare] of
/// the height (a landscape phone): the person then scrolls to it, as before.
class AppSheetBody extends StatefulWidget {
  const AppSheetBody({
    super.key,
    required this.child,
    this.footer,
    this.footerHeight = Sp.touch,
  });

  final Widget child;

  /// The widget pinned under the form, if any.
  final Widget? footer;

  /// Its height with the text size in use, a little over is fine: the pin is
  /// given up when this plus its gutter passes [maxPinnedShare] of the height.
  final double footerHeight;

  /// The share of the height the pinned [footer] may take.
  static const double maxPinnedShare = 0.4;

  @override
  State<AppSheetBody> createState() => _AppSheetBodyState();
}

class _AppSheetBodyState extends State<AppSheetBody> {
  bool _hadField = false;
  Size? _lastSize;
  BuildContext? _revealed;
  Timer? _settle;

  /// The field that was focused when the device turned. While it keeps the
  /// focus the keyboard is still settling into its new size, even if a frame
  /// in between reports no keyboard at all, so the long wait applies until it
  /// has been run with the keyboard up.
  BuildContext? _turnedField;

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  /// Brings the focused field into view above the keyboard (and above the
  /// Done bar when [bar] says a number pad is up), once the bar has made room
  /// for itself and again when the keyboard has finished rising. [field] is
  /// whether a text field has the focus with the keyboard up (a frame with no
  /// keyboard, as the first one of a turn, is not).
  ///
  /// The sheet reaches under the keyboard, so the scroll view alone only
  /// brings a field into the sheet, not above the keyboard (1.4.0 QA, Android
  /// F3: the closing day of Ajustes › Horas y dinero in landscape).
  void _reveal(bool field, bool bar, Size size) {
    final focused = FocusManager.instance.primaryFocus?.context;
    // Turning the device with the keyboard up re-lays the sheet out: the field
    // that was in view can end under the keyboard, so it is revealed again.
    final turned = _lastSize != null && _lastSize != size;
    _lastSize = size;
    if (turned) _turnedField = focused;
    if (_turnedField != null && !identical(focused, _turnedField)) {
      _turnedField = null;
    }
    final settling = _turnedField != null;
    final fresh =
        field && (!_hadField || !identical(focused, _revealed) || turned);
    _hadField = field;
    if (!field) {
      _revealed = null;
      _settle?.cancel();
      return;
    }
    if (!fresh) return;
    _revealed = focused;
    void show() {
      final ctx = FocusManager.instance.primaryFocus?.context;
      if (!mounted || ctx == null || !ctx.mounted) return;
      final box = ctx.findRenderObject();
      final scrollable = Scrollable.maybeOf(ctx);
      if (box is! RenderBox || !box.attached || scrollable == null) return;
      // The sheet is still sliding in: where the field is now says nothing
      // about where it ends up. The wait below asks again.
      final route = ModalRoute.of(context);
      if (route?.animation?.isCompleted == false) return;
      final viewport = scrollable.context.findRenderObject();
      if (viewport is! RenderBox || !viewport.attached) return;
      // The sheet reaches under the keyboard and the Done bar: what is
      // visible ends above both, with a line of room for a helper or error.
      final media = MediaQuery.of(context);
      final visibleBottom =
          media.size.height -
          media.viewInsets.bottom -
          (bar ? KeyboardDoneBar.height : 0) -
          Sp.xxl;
      final visibleTop = viewport.localToGlobal(Offset.zero).dy + Sp.s;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      var delta = bottom - visibleBottom;
      if (delta > 0) {
        // Never push the field itself off the top.
        delta = math.min(delta, top - visibleTop);
      } else if (top < visibleTop) {
        // Scrolled past the top (the sheet was still moving when it was
        // first brought into view): back up, never past the field's bottom.
        delta = math.max(top - visibleTop, bottom - visibleBottom);
      } else {
        return;
      }
      if (delta == 0) return;
      final position = scrollable.position;
      final target = (position.pixels + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      // Reduce motion: the page jumps instead of gliding.
      if (MediaQuery.disableAnimationsOf(context)) {
        position.jumpTo(target);
      } else {
        position.animateTo(target, duration: Motion.state, curve: Motion.curve);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => show());
    _settle?.cancel();
    // After a turn the keyboard takes longer to settle into its new size, and
    // a sheet that opens with the keyboard (a field with the focus from the
    // start) takes as long as its own slide.
    _settle = Timer(Duration(milliseconds: settling ? 900 : 400), () {
      show();
      _turnedField = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: ListenableBuilder(
        listenable: FocusManager.instance,
        builder: (context, _) {
          // Only the sheet on top: one opened from another (the form of a
          // type over the list) leaves the one below without the bar.
          final keyboard =
              inset > 0 && (ModalRoute.of(context)?.isCurrent ?? true);
          final bar = keyboard && numberPadHasFocus();
          _reveal(
            keyboard && textFieldHasFocus(),
            bar,
            MediaQuery.sizeOf(context),
          );
          final footer = widget.footer;
          return Stack(
            children: [
              SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final pinned =
                        footer != null &&
                        inset == 0 &&
                        widget.footerHeight + Sp.m + Sp.l <=
                            box.maxHeight * AppSheetBody.maxPinnedShare;
                    final scroll = SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        Sp.page,
                        0,
                        Sp.page,
                        Sp.l + inset + (bar ? KeyboardDoneBar.height : 0),
                      ),
                      child: footer == null || pinned
                          ? widget.child
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                widget.child,
                                const SizedBox(height: Sp.l),
                                footer,
                              ],
                            ),
                    );
                    if (!pinned) return scroll;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Flexible(child: scroll),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Sp.page,
                            Sp.m,
                            Sp.page,
                            Sp.l,
                          ),
                          child: footer,
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (bar)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: inset,
                  child: const KeyboardDoneBar(),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Whether a text field has the focus.
bool textFieldHasFocus() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Unfocuses the primary focus only when it is an editable text field (a
/// button reached with Tab keeps it, so the person does not lose their place).
void dropTextFocus() {
  final focus = FocusManager.instance.primaryFocus;
  final context = focus?.context;
  if (focus == null || context == null) return;
  final isText =
      context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
  if (isText) focus.unfocus();
}
