// -----------------------------------------------------------------------------
// Main shell: visitor home, navigation dock, admin access, idle screensaver.
// The screensaver is an in-app idle/attract screen; it does not turn the
// Android display off. WakelockPlus intentionally keeps the kiosk awake.
// -----------------------------------------------------------------------------
import 'dart:async';

import 'package:dachigam_kiosk/screens/admin.dart';
import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:dachigam_kiosk/store.dart';
import 'package:dachigam_kiosk/theme.dart';
import 'package:dachigam_kiosk/widgets/dock.dart';
import 'package:dachigam_kiosk/widgets/screen_saver.dart';
import 'package:dachigam_kiosk/widgets/top_bar.dart';
import 'package:flutter/material.dart';

import 'main.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  Timer? _tick;
  bool _ss = false;

  @override
  void initState() {
    super.initState();
    store.addListener(_onStore);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _check());
  }

  void _onStore() {
    if (mounted) setState(() {});
  }

  void _check() {
    final idle = DateTime.now().millisecondsSinceEpoch - store.lastActivity;
    if (store.adminOpen && idle > 5 * 60 * 1000) {
      goHome();
      return;
    }
    if (!_ss &&
        !store.adminOpen &&
        !store.videoPlaying &&
        idle > store.idleSeconds * 1000) {
      store.endSession();
      goHome();
      setState(() => _ss = true);
    }
  }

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

  @override
  void dispose() {
    _tick?.cancel();
    store.removeListener(_onStore);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) innerNav.currentState?.maybePop();
      },
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  TopBar(onAdmin: openAdmin),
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
                  Expanded(
                    child: Navigator(
                      key: innerNav,
                      onGenerateRoute: (_) =>
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                    ),
                  ),
                  const Dock(),
                ],
              ),
            ),
            if (_ss)
              Positioned.fill(child: Screensaver(onExit: _stopScreensaver)),
          ],
        ),
      ),
    );
  }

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
      // Always restore kiosk idle tracking if the admin page closes or throws.
      store.adminOpen = false;
      store.lastActivity = DateTime.now().millisecondsSinceEpoch;
      if (mounted) setState(() {});
    }
  }
}