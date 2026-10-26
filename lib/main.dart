import 'dart:async';

import 'package:dachigam_kiosk/shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'screens/splash.dart';
import 'store.dart';
import 'theme.dart';
import 'ui.dart';

// -----------------------------------------------------------------------------
// Navigation keys and shared navigation helpers
// -----------------------------------------------------------------------------
final rootNav = GlobalKey<NavigatorState>();
final innerNav = GlobalKey<NavigatorState>();

/// Opens a visitor screen inside the content area and records it for analytics.
void go(Widget page, String section, [String id = '']) {
  innerNav.currentState?.push(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
    ),
  );
  store.track('view', section, id);
}

/// Replaces the current visitor screen (used for tab changes).
void swap(Widget page) {
  innerNav.currentState?.pushReplacement(
    PageRouteBuilder(
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
    ),
  );
}

void goHome() {
  rootNav.currentState?.popUntil((r) => r.isFirst);
  innerNav.currentState?.popUntil((r) => r.isFirst);
}

/// Full-screen pages (photo viewer, video, PDF) that cover the whole kiosk.
Future<T?> openFull<T>(Widget page) =>
    rootNav.currentState!.push<T>(MaterialPageRoute(builder: (_) => page));

// -----------------------------------------------------------------------------
// App startup: kiosk orientation, immersive UI, persistent store, keep-awake,
// and optional Android kiosk lock task.
// -----------------------------------------------------------------------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) =>
      debugPrint('Flutter error: ${d.exceptionAsString()}');
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  store = Store();
  await store.init();
  try {
    await WakelockPlus.enable();
  } catch (_) {}
  if (store.settings['lockOnStart'] != false && await Kiosk.isDeviceOwner()) {
    await Kiosk.startLock();
  }
  runApp(const KioskApp());
}

// -----------------------------------------------------------------------------
// App root and global activity detection
// -----------------------------------------------------------------------------
class KioskApp extends StatelessWidget {
  const KioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dachigam Kiosk',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      navigatorKey: rootNav,
      builder: (context, child) {
        Sz.update(MediaQuery.sizeOf(context).width);
        // Every touch anywhere in the app (including full-screen pages and admin) counts as activity.
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => store.activity(),
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.noScaling),
            child: child!,
          ),
        );
      },
      // Show the branded splash first, then replace it with the main kiosk shell.
      home: DachigamSplashScreen(
        onFinished: () {
          rootNav.currentState?.pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const Shell()),
          );
       },
     ),
    );
  }
}

// Visitor-facing shell chrome: branded, welcoming, and intentionally distinct
// from the hidden administration interface.
class TopBar extends StatefulWidget {
  final VoidCallback onAdmin;

  const TopBar({super.key, required this.onAdmin});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  Timer? _clock, _hold;
  bool _holding = false;
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _hold?.cancel();
    super.dispose();
  }

  void _down() {
    _hold?.cancel();
    setState(() => _holding = true);
    _hold = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _holding = false);
      widget.onAdmin();
    });
  }

  void _up() {
    _hold?.cancel();
    if (mounted && _holding) setState(() => _holding = false);
  }

  @override
  Widget build(BuildContext context) {
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    final time = '$h:${n.minute.toString().padLeft(2, '0')} ${n.hour < 12 ? 'am' : 'pm'}';
    final date = '${_days[n.weekday - 1]}, ${n.day} ${_months[n.month - 1]}';
    final title = str(store.meta['title']).trim().isEmpty
        ? 'Dachigam National Park'
        : str(store.meta['title']);

    return Container(
      padding: EdgeInsets.fromLTRB(Sz.f(14), Sz.f(9), Sz.f(14), Sz.f(10)),
      decoration: BoxDecoration(
        color: K.ink0,
        border: Border(bottom: BorderSide(color: K.line.withValues(alpha: 0.8))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTapDown: (_) => _down(),
            onTapUp: (_) => _up(),
            onTapCancel: _up,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: Sz.f(42),
              height: Sz.f(42),
              decoration: BoxDecoration(
                color: K.ink2,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _holding ? K.gold : K.line,
                  width: _holding ? Sz.f(2) : 1,
                ),
              ),
              alignment: Alignment.center,
              child: Antler(size: Sz.f(25), color: K.chinar2),
            ),
          ),
          SizedBox(width: Sz.f(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tDisplay(13.5, color: K.text),
                ),
                SizedBox(height: Sz.f(3)),
                Row(
                  children: [
                    Container(
                      width: Sz.f(6), height: Sz.f(6),
                      decoration: const BoxDecoration(color: K.zoneHigh, shape: BoxShape.circle),
                    ),
                    SizedBox(width: Sz.f(5)),
                    Flexible(
                      child: Text(
                        'VISITOR EXPERIENCE  •  WILDLIFE & HERITAGE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tBody(7.2, color: K.muted, weight: FontWeight.w700).copyWith(
                          letterSpacing: Sz.f(0.45),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: Sz.f(8)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: Sz.f(9), vertical: Sz.f(6)),
            decoration: BoxDecoration(
              color: K.ink1,
              borderRadius: BorderRadius.circular(Sz.f(10)),
              border: Border.all(color: K.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(time, style: tBody(10.5, color: K.text, weight: FontWeight.w700)),
                Text(date, style: tBody(7.5, color: K.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class Pulse extends StatefulWidget {
  const Pulse({super.key});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final glow = 0.18 + (_controller.value * 0.16);
        return Transform.scale(
          scale: 1 + (_controller.value * 0.025),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sz.f(22),
              vertical: Sz.f(12),
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [K.chinar2, K.chinar],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: K.gold.withValues(alpha: 0.85)),
              boxShadow: [
                BoxShadow(
                  color: K.chinar.withValues(alpha: glow),
                  blurRadius: Sz.f(18),
                  spreadRadius: Sz.f(1),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Touch to explore',
                  style: tBody(13, color: K.onChinar, weight: FontWeight.w700),
                ),
                SizedBox(width: Sz.f(9)),
                Icon(Icons.arrow_forward_rounded,
                    color: K.onChinar, size: Sz.f(17)),
              ],
            ),
          ),
        );
      },
    );
  }
}
