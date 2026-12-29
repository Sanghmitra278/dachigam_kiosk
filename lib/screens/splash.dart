import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Full-screen Dachigam National Park splash screen.
///
/// The background artwork contains the logo/title. This widget adds the
/// animated tagline and Material 3 linear progress indicator separately.
///
/// Example from main.dart:
/// home: DachigamSplashScreen(
///   nextScreenBuilder: (_) => const Shell(),
/// ),
class DachigamSplashScreen extends StatefulWidget {
  const DachigamSplashScreen({
    super.key,
    this.nextRoute = '/home',
    this.nextScreenBuilder,
    this.onFinished,
    this.duration = const Duration(milliseconds: 2800),
  });

  /// Named route to open when loading completes. Used if no builder/callback is supplied.
  final String nextRoute;

  /// Builds the next screen (for example, Shell) and replaces the splash route.
  /// This keeps Shell navigation inside the splash flow without importing main.dart.
  final WidgetBuilder? nextScreenBuilder;

  /// Optional custom navigation callback. Takes precedence over route navigation.
  final VoidCallback? onFinished;

  /// How long the progress bar takes to reach 100%.
  final Duration duration;

  @override
  State<DachigamSplashScreen> createState() => _DachigamSplashScreenState();
}

class _DachigamSplashScreenState extends State<DachigamSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;
  late final AnimationController _progressController;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Color(0xFF061D19),
      systemNavigationBarIconBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.light,
    ));

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.8, curve: Curves.easeOutCubic),
    );
    _scaleIn = Tween<double>(begin: 1.045, end: 1).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _navigationTimer ??= Timer(const Duration(milliseconds: 250), _goNext);
      }
    });

    _entranceController.forward();
    _progressController.forward();
  }

  void _goNext() {
    if (!mounted) return;
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }

    final navigator = Navigator.of(context);
    if (widget.nextScreenBuilder != null) {
      navigator.pushReplacement<void, void>(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 650),
          pageBuilder: (_, animation, _) => widget.nextScreenBuilder!(context),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubic,
            ),
            child: child,
          ),
        ),
      );
    } else {
      navigator.pushReplacementNamed(widget.nextRoute);
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    _progressController.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFF061D19),
      body: SizedBox.expand(
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _entranceController,
            builder: (context, child) => Opacity(
              opacity: reduceMotion ? 1 : _fadeIn.value,
              child: Transform.scale(
                scale: reduceMotion ? 1 : _scaleIn.value,
                child: child,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/dachigam_splash.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) => const ColoredBox(
                    color: Color(0xFF082923),
                    child: Center(
                      child: Icon(Icons.park_rounded,
                          color: Color(0xFFFFC36B), size: 64),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x18001512),
                        Colors.transparent,
                        Color(0x90001512),
                      ],
                      stops: [0, 0.58, 1],
                    ),
                  ),
                ),
                // Text and progress are real Flutter widgets, not baked into
                // the artwork, so they remain crisp on different screen sizes.
                Align(
                  alignment: const Alignment(0, 0.78),
                  child: SafeArea(
                    minimum: const EdgeInsets.fromLTRB(28, 12, 28, 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'A WILDER TOMORROW TOGETHER',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFF8EBDD),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 3.0,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 8),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AnimatedBuilder(
                          animation: _progressController,
                          builder: (context, _) => SizedBox(
                            width: 220,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: _progressController.value,
                                minHeight: 4,
                                backgroundColor: const Color(0x777D7568),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFFFFC36B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
