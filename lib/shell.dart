import 'dart:async';

import 'package:dachigam_kiosk/screens/admin.dart';
import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:dachigam_kiosk/screens/feedback_screen.dart';
import 'package:dachigam_kiosk/store.dart';
import 'package:dachigam_kiosk/theme.dart';
import 'package:dachigam_kiosk/widgets/dock.dart';
import 'package:dachigam_kiosk/widgets/floating_feedback_button.dart';
import 'package:dachigam_kiosk/widgets/screen_saver.dart';
import 'package:dachigam_kiosk/widgets/top_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'core/idle_policy.dart';
import 'main.dart';

// ----------------------------------------------------------
// Feedback route observer
// Detects whether the feedback screen is currently visible.
// ----------------------------------------------------------

class FeedbackRouteObserver extends NavigatorObserver {
  final void Function(bool feedbackOpen, bool homeOpen) onChanged;

  FeedbackRouteObserver(this.onChanged);

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    super.didChangeTop(topRoute, previousTopRoute);

    onChanged(
      topRoute.settings.name == 'feedback',
      topRoute.settings.name == 'home',
    );
  }
}

// ----------------------------------------------------------
// Main Shell
// ----------------------------------------------------------

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  Timer? _tick;

  bool _ss = false;
  bool _isHomePage = true;
  // Tracks feedback screen visibility.
  bool _feedbackOpen = false;

  // Prevents duplicate feedback navigation.
  bool _feedbackOpening = false;

  late final FeedbackRouteObserver _feedbackObserver;

  @override
  void initState() {
    super.initState();

    _feedbackObserver = FeedbackRouteObserver((feedbackOpen, homeOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        if (_feedbackOpen != feedbackOpen || _isHomePage != homeOpen) {
          setState(() {
            _feedbackOpen = feedbackOpen;
            _isHomePage = homeOpen;
          });
        }
      });
    });

    store.addListener(_onStore);

    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _check());
  }

  void _onStore() {
    if (mounted) setState(() {});
  }

  // ----------------------------------------------------------
  // Idle screensaver management
  // ----------------------------------------------------------

  void _check() {
    if (!mounted) return;

    final idle = DateTime.now().millisecondsSinceEpoch -
        store.lastActivity;

    final action = IdlePolicy.evaluate(
      idleMs: idle,
      idleSeconds: store.idleSeconds,
      adminOpen: store.adminOpen,
      videoPlaying: store.videoPlaying,
      screensaverActive: _ss,
    );

    switch (action) {
      case IdleAction.exitAdmin:
        goHome();
        return;

      case IdleAction.startScreensaver:
        startScreensaver();
        return;

      case IdleAction.none:
        return;
    }
  }

  // void _check() {
  //   if (!mounted) return;
  //
  //   final idle = DateTime.now().millisecondsSinceEpoch - store.lastActivity;
  //
  //   // Automatically exit admin mode after inactivity.
  //   if (store.adminOpen && idle > 5 * 60 * 1000) {
  //     goHome();
  //     return;
  //   }
  //
  //   // Start screensaver when the kiosk is idle.
  //   if (!_ss &&
  //       !store.adminOpen &&
  //       !store.videoPlaying &&
  //       idle > store.idleSeconds * 1000) {
  //     store.endSession();
  //
  //     goHome();
  //
  //     setState(() => _ss = true);
  //   }
  // }

  void startScreensaver() {
    if (!mounted) return;

    store.endSession();

    goHome();

    setState(() => _ss = true);
  }

  void _stopScreensaver() {
    store.lastActivity = DateTime.now().millisecondsSinceEpoch;

    setState(() => _ss = false);
  }

  // ----------------------------------------------------------
  // Floating feedback button action
  // ----------------------------------------------------------

  Future<void> _openFeedback() async {
    if (_feedbackOpen ||
        _feedbackOpening ||
        _ss ||
        store.adminOpen ||
        store.videoPlaying) {
      return;
    }

    store.lastActivity = DateTime.now().millisecondsSinceEpoch;

    final navigator = innerNav.currentState;

    if (navigator == null) return;

    // Immediately hide the feedback button.
    setState(() {
      _feedbackOpening = true;
      _feedbackOpen = true;
    });

    try {
      await navigator.push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'feedback'),
          builder: (_) => const FeedbackScreen(),
        ),
      );
    } finally {
      // Restore button after leaving feedback screen.
      if (mounted) {
        setState(() {
          _feedbackOpening = false;
          _feedbackOpen = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // Feedback button visibility
  // ----------------------------------------------------------

  bool get _showFeedbackButton {
    return !_ss &&
        !store.adminOpen &&
        !store.videoPlaying &&
        !_feedbackOpen &&
        !_feedbackOpening;
  }

  @override
  void dispose() {
    _tick?.cancel();

    store.removeListener(_onStore);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);

    final isMobile = screen.width < 600;

    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: false,

      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          innerNav.currentState?.maybePop();
        }
      },

      child: Scaffold(
        body: Stack(
          clipBehavior: Clip.none,

          children: [
            // ------------------------------------------------
            // Main visitor application
            // ------------------------------------------------

            SafeArea(
              child: Column(
                children: [
                  if (!_isHomePage) TopBar(onAdmin: openAdmin),
                  // Content error notification.
                  if (store.contentError != null)
                    Container(
                      width: double.infinity,
                      color: K.alert,
                      padding: EdgeInsets.all(Sz.f(6)),
                      child: Text(
                        store.contentError!,
                        style: tBody(
                          9,
                          color: K.onAlert,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),

                  // ------------------------------------------
                  // Main navigation area
                  // ------------------------------------------
                  Expanded(
                    child: Navigator(
                      key: innerNav,

                      observers: [_feedbackObserver],

                      onGenerateRoute: (_) => MaterialPageRoute(
                        settings: const RouteSettings(name: 'home'),

                        builder: (_) => HomeScreen(
                          heroHeader: TopBar(
                            onAdmin: openAdmin,
                            transparent: true,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom navigation dock.
                  const Dock(),
                ],
              ),
            ),

            // ------------------------------------------------
            // Vertical floating feedback button
            // ------------------------------------------------
            if (_showFeedbackButton && !keyboardVisible)
              Positioned.fill(
                child: SafeArea(
                  child: Align(
                    // Slightly lower on mobile.
                    // Vertically centred on large kiosks.
                    alignment: isMobile
                        ? const Alignment(1.0, 0.25)
                        : Alignment.centerRight,

                    child: FloatingFeedbackButton(onPressed: _openFeedback),
                  ),
                ),
              ),

            // ------------------------------------------------
            // Interactive bird screensaver
            // ------------------------------------------------
            if (_ss)
              Positioned.fill(child: Screensaver(onExit: _stopScreensaver)),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // Admin access
  // ----------------------------------------------------------

  Future<void> openAdmin() async {
    final navigatorContext = rootNav.currentContext;

    if (navigatorContext == null || !mounted) return;

    final ok = await showDialog<bool>(
      context: navigatorContext,
      builder: (_) => const PinPad(),
    );

    if (ok != true || !mounted) return;

    store.adminOpen = true;

    store.endSession();

    try {
      await openFull(AdminScreen(onPreviewScreensaver: startScreensaver));
    } finally {
      // Restore kiosk idle tracking when admin closes.

      store.adminOpen = false;

      store.lastActivity = DateTime.now().millisecondsSinceEpoch;

      if (mounted) {
        setState(() {});
      }
    }
  }
}
