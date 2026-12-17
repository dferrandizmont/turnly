import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme_context.dart';
import 'adaptive.dart';

/// Keeps wide-window notices compact. A split screen can exclude its tools
/// pane with [endInset], so even a tall notice cannot cover the tools.
/// Narrow phones inherit their existing SnackBar theme unchanged.
class AppSnackBarLayout extends StatelessWidget {
  const AppSnackBarLayout({super.key, required this.child, this.endInset = 0});

  final Widget child;
  final double endInset;

  @override
  Widget build(BuildContext context) {
    // The same widgets above [child] in a narrow window and in a wide one:
    // returning [child] alone for one and wrapping it for the other moves it
    // in the tree, and turning a phone across the cut-off then mounted the
    // whole app again (the router lost the `extra` of the page, so Agenda and
    // Resumen came back as pushed pages with a back arrow and no bottom bar;
    // 1.4.0 QA, iOS F3). The window is as wide as the room this gets (the app
    // and the month fill it), so no LayoutBuilder is needed to tell.
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    if (width < Adaptive.splitLandscapeMin) {
      return Theme(data: theme, child: child);
    }
    final side = ((width - endInset - Sp.snackBarMaxWidth) / 2).clamp(
      Sp.l,
      double.infinity,
    );
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          insetPadding: EdgeInsets.fromLTRB(side, Sp.l, side + endInset, Sp.l),
        ),
      ),
      child: child,
    );
  }
}

/// The share of the bar the action may take and still sit beside the text,
/// for the notices that ask for it (`actionOverflowThreshold`). Material drops
/// the action under the text as soon as it takes a quarter of the bar, which
/// is the case of «Deshacer» on a narrow phone even at the normal text size,
/// and makes the swap notice a third of the screen at x1.5 (QA 1.3.1, m3).
/// Beside the text it costs one line less; only past this share (about x2)
/// does it still go below. The other notices keep Material's value.
const double kSnackBarActionInlineMax = 0.45;

/// How long a [SnackBar] of the app stays up before it goes away by itself.
const Duration kSnackBarDuration = Duration(seconds: 6);

/// Action notices remain available with accessible navigation. Otherwise they
/// keep the six-second timeout and the existing clearance below the grid.
SnackBar appSnackBar({
  BuildContext? context,
  required Widget content,
  SnackBarAction? action,
  Duration duration = kSnackBarDuration,
  double? actionOverflowThreshold,
}) {
  assert(
    action == null || context != null,
    'Action notices need their display context',
  );
  return SnackBar(
    content: content,
    action: action,
    duration: duration,
    actionOverflowThreshold: actionOverflowThreshold,
    persist:
        action != null &&
        (context != null && MediaQuery.accessibleNavigationOf(context)),
    showCloseIcon:
        action != null &&
        (context != null && MediaQuery.accessibleNavigationOf(context)),
  );
}

/// How much room the SnackBar shown with [showTrackedSnackBar] takes at the
/// bottom of the screen, or `null` when there is none. The month screen
/// watches it to leave that room under the grid, so the last row can be
/// scrolled clear of the notice (it floats over the body).
final snackBarCoverProvider = NotifierProvider<SnackBarCover, double?>(
  SnackBarCover.new,
);

class SnackBarCover extends Notifier<double?> {
  Object? _current;

  /// The token of the notice that is up, or `null`.
  Object? get current => _current;

  @override
  double? build() {
    _current = null;
    return null;
  }

  /// [token] is up; until it is measured, [estimate] dp are reserved.
  void shown(Object token, double estimate) {
    _current = token;
    state = estimate;
  }

  /// The real height of the notice, once laid out.
  void measured(Object token, double height) {
    if (!ref.mounted || _current != token || state == height) return;
    state = height;
  }

  /// [token] is gone; a newer SnackBar that replaced it keeps the cover.
  void gone(Object token) {
    if (!ref.mounted || _current != token) return;
    _current = null;
    state = null;
  }
}

/// A guess of the room a notice needs before it is measured: its text (more
/// lines as the text grows), the action button, which Material puts under the
/// text when it does not fit beside it, and the margins.
double snackBarClearance(BuildContext context) =>
    104 + (MediaQuery.textScalerOf(context).scale(14) - 14) * 6;

/// Shows an [appSnackBar] with [content] and [action] on the nearest
/// messenger (the one on screen goes first) and tells [snackBarCoverProvider]
/// how tall it is while it is up.
void showTrackedSnackBar(
  WidgetRef ref,
  BuildContext context, {
  required Widget content,
  SnackBarAction? action,
  Duration duration = kSnackBarDuration,
}) {
  _showTracked(
    ref.read(snackBarCoverProvider.notifier),
    ScaffoldMessenger.of(context),
    snackBarClearance(context),
    content: content,
    action: action,
    duration: duration,
  );
}

/// The same notice for a screen that is already gone (the "Deshacer" of an
/// import, said from the calendar): the [messenger], the [cover] and the
/// [clearance] are the ones that screen had.
///
/// With an [owner] the notice belongs to that screen: it is not shown when
/// the screen is already gone and it is taken down when the screen is left.
void showTrackedSnackBarAfter(
  SnackBarCover cover, {
  required ScaffoldMessengerState messenger,
  required double clearance,
  required Widget content,
  SnackBarAction? action,
  Duration duration = kSnackBarDuration,
  SnackBarOwner? owner,
  double? actionOverflowThreshold,
}) => _showTracked(
  cover,
  messenger,
  clearance,
  content: content,
  action: action,
  duration: duration,
  owner: owner,
  actionOverflowThreshold: actionOverflowThreshold,
);

void _showTracked(
  SnackBarCover cover,
  ScaffoldMessengerState messenger,
  double clearance, {
  required Widget content,
  SnackBarAction? action,
  Duration duration = kSnackBarDuration,
  SnackBarOwner? owner,
  double? actionOverflowThreshold,
}) {
  if (owner != null && !owner.isAlive) return;
  final token = Object();
  final bar = appSnackBar(
    context: messenger.context,
    content: _HeightProbe(
      onHeight: (height) => cover.measured(token, height + Sp.l),
      child: content,
    ),
    action: action,
    duration: duration,
    actionOverflowThreshold: actionOverflowThreshold,
  );
  // The one on screen goes first: the new notice takes its place at once.
  // Hiding it would leave the new one queued behind its exit, where a page
  // that is left meanwhile could not take it down (it is not the one being
  // shown yet) and it would turn up on the next screen.
  messenger.removeCurrentSnackBar();
  final controller = messenger.showSnackBar(bar);
  cover.shown(token, clearance);
  owner?._adopt(token, messenger, cover);
  // `closed` ends when the bar leaves: by timeout, by its action or because
  // another one replaced it (which has already taken the cover over).
  controller.closed.then((_) {
    owner?._release(token);
    cover.gone(token);
  });
}

/// Reports the height of the [SnackBar] that holds [child]. The bar grows to
/// its full height as it comes in, so the probe looks at every frame of the
/// entrance and reports the tallest it sees.
class _HeightProbe extends StatefulWidget {
  const _HeightProbe({required this.child, required this.onHeight});

  final Widget child;
  final ValueChanged<double> onHeight;

  @override
  State<_HeightProbe> createState() => _HeightProbeState();
}

class _HeightProbeState extends State<_HeightProbe> {
  static const _watch = Duration(milliseconds: 800);

  Duration? _since;
  double _tallest = 0;

  @override
  void initState() {
    super.initState();
    _look();
  }

  void _look() {
    WidgetsBinding.instance.addPostFrameCallback((frame) {
      if (!mounted) return;
      _since ??= frame;
      RenderBox? box;
      context.visitAncestorElements((element) {
        if (element.widget is! SnackBar) return true;
        final render = element.renderObject;
        if (render is RenderBox && render.hasSize) box = render;
        return false;
      });
      final height = box?.size.height ?? 0;
      if (height > _tallest) {
        _tallest = height;
        widget.onHeight(height);
      }
      if (frame - _since! < _watch) _look();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Where the person was when something began: the page (route) a notice
/// belongs to. A notice said with the [SnackBarOwner] of [maybeOf] is not shown
/// if that page is no longer the one on top by the time it is said (the end of
/// a write the person did not wait for), and it is taken down when the page is
/// left, by going elsewhere or by opening another page over it: its
/// «Deshacer» makes no sense on another screen (QA 1.3.1, m3). Only the
/// notices said with this owner are taken down, never one of another page, and
/// sheets and dialogs over the page do not count as leaving it.
///
/// The page is told apart by its route, not only by where the router is: a
/// page opened again at the same address and depth is another page.
class SnackBarOwner {
  SnackBarOwner._(this._router, this._origin, this._route);

  /// The owner of the page [context] is in, or `null` outside the router.
  /// Taken when the action begins, before waiting for anything.
  static SnackBarOwner? maybeOf(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return null;
    // A sheet or a dialog is not a page: under one, the router tells where.
    final route = ModalRoute.of(context);
    return SnackBarOwner._(
      router,
      _where(router),
      route is PageRoute<dynamic> ? route : null,
    );
  }

  final GoRouter _router;
  final ({String uri, int depth}) _origin;
  final Route<dynamic>? _route;
  final Set<Object> _tokens = {};
  ScaffoldMessengerState? _messenger;
  SnackBarCover? _cover;
  bool _listening = false;

  static ({String uri, int depth}) _where(GoRouter router) {
    final config = router.routerDelegate.currentConfiguration;
    return (uri: config.uri.toString(), depth: config.matches.length);
  }

  /// False once the page is no longer the one on top: its route is gone (the
  /// person went back) or the router is somewhere else.
  bool get isAlive =>
      (_route == null || _route.isActive) && _where(_router) == _origin;

  void _adopt(
    Object token,
    ScaffoldMessengerState messenger,
    SnackBarCover cover,
  ) {
    _tokens.add(token);
    _messenger = messenger;
    _cover = cover;
    if (!_listening) {
      _listening = true;
      _router.routerDelegate.addListener(_routeChanged);
    }
  }

  void _release(Object token) {
    _tokens.remove(token);
    if (_tokens.isEmpty) _stopListening();
  }

  void _stopListening() {
    if (!_listening) return;
    _listening = false;
    _router.routerDelegate.removeListener(_routeChanged);
  }

  void _routeChanged() {
    // The router is in the middle of building and the route of a page that
    // was left is still active: look again after the frame, and hide the
    // notice only if the one that is up then is still one of this page's.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isAlive) return;
      final messenger = _messenger;
      if (messenger != null &&
          messenger.mounted &&
          _tokens.contains(_cover?.current)) {
        messenger.hideCurrentSnackBar();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
