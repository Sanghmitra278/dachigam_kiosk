import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class Screensaver extends StatefulWidget {
  final VoidCallback onExit;

  const Screensaver({super.key, required this.onExit});

  @override
  State<Screensaver> createState() => _ScreensaverState();
}

class _ScreensaverState extends State<Screensaver> {
  Timer? _slideTimer;
  int _index = 0;

  // Paths are relative to assets/content/.
  late final List<String> _slides = const [
    'media/dachigam/dachigam-lake.jpg',
    'media/dachigam/dachigam-forest.jpg',
    'media/dachigam/hangul-deer.jpg',
    'media/dachigam/snowy-mountains.jpg',
  ];

  int get _slideSeconds => store.slideSeconds.clamp(3, 60).toInt();

  @override
  void initState() {
    super.initState();
    _slideTimer = Timer.periodic(Duration(seconds: _slideSeconds), (_) {
      if (mounted && _slides.length > 1) {
        setState(() => _index = (_index + 1) % _slides.length);
      }
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final isWide = screen.width >= 900;
    final isShort = screen.height < 700;
    final title = str(store.meta['title']).trim().isEmpty
        ? 'Dachigam National Park'
        : str(store.meta['title']);
    final subtitle = str(store.meta['subtitle']).trim().isEmpty
        ? 'DEPARTMENT OF WILDLIFE PROTECTION, JAMMU & KASHMIR'
        : str(store.meta['subtitle']).toUpperCase();
    final tagline = str(store.meta['tagline']).trim().isEmpty
        ? 'Home of the Hangul, the Kashmir stag'
        : str(store.meta['tagline']);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onExit,
      onPanDown: (_) => widget.onExit(),
      child: Material(
        color: K.ink0,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 1300),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: TweenAnimationBuilder<double>(
                key: ValueKey(_slides[_index]),
                tween: Tween<double>(begin: 1.04, end: 1.10),
                duration: Duration(seconds: _slideSeconds),
                curve: Curves.easeInOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: SizedBox.expand(child: MediaImage(_slides[_index])),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x44071310),
                    Color(0x05071310),
                    Color(0x1A071310),
                    Color(0xC9082119),
                  ],
                  stops: [0.0, 0.30, 0.58, 1.0],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  Sz.f(18),
                  Sz.f(18),
                  Sz.f(18),
                  Sz.f(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sz.f(16),
                        vertical: Sz.f(9),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xD9123028),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: const Color(0xFFFFD98A).withValues(alpha: 0.82),
                          width: 1.1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.nature_people_outlined,
                            color: const Color(0xFFFFD98A),
                            size: Sz.f(16),
                          ),
                          SizedBox(width: Sz.f(9)),
                          Text(
                            'WILDLIFE  •  NATURE  •  HERITAGE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tBody(
                              9,
                              color: Colors.white,
                              weight: FontWeight.w700,
                            ).copyWith(letterSpacing: Sz.f(1.25)),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 25),
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 850 : 620,
                        ),
                        child: _buildGlassPanel(
                          title: title,
                          subtitle: subtitle,
                          tagline: tagline,
                          isWide: isWide,
                          isShort: isShort,
                        ),
                      ),
                    ),
                    const Spacer(flex: 1),
                    Text(
                      'TOUCH ANYWHERE TO EXPLORE',
                      textAlign: TextAlign.center,
                      style: tBody(
                        8.5,
                        color: Colors.white.withValues(alpha: 0.94),
                        weight: FontWeight.w700,
                      ).copyWith(letterSpacing: Sz.f(1.8)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassPanel({
    required String title,
    required String subtitle,
    required String tagline,
    required bool isWide,
    required bool isShort,
  }) {
    final panelRadius = Sz.f(28);
    final logoSize = isWide ? Sz.f(78) : Sz.f(70);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // The top padding creates room for the badge to overlap the panel.
        Padding(
          padding: EdgeInsets.only(top: logoSize * 0.52),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(panelRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0x2FD5EDE2),
                      Color(0x8B95CAB5),
                      Color(0x1D0C5E44),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(panelRadius),
                  border: Border.all(
                    color: const Color(0xFFC0F6D8).withValues(alpha: 0.88),
                    width: 1.25,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8AF4C4).withValues(alpha: 0.16),
                      blurRadius: 32,
                      spreadRadius: 1,
                    ),
                    const BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 28,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Subtle botanical details on both sides of the glass.
                    Positioned(
                      left: -Sz.f(7),
                      top: Sz.f(34),
                      bottom: Sz.f(22),
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.20,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(
                                Icons.eco,
                                size: Sz.f(43),
                                color: const Color(0xFFB8E7A1),
                              ),
                              Icon(
                                Icons.eco,
                                size: Sz.f(35),
                                color: const Color(0xFFB8E7A1),
                              ),
                              Icon(
                                Icons.eco,
                                size: Sz.f(48),
                                color: const Color(0xFFB8E7A1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -Sz.f(8),
                      top: Sz.f(42),
                      bottom: Sz.f(18),
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.17,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Icon(
                                Icons.eco,
                                size: Sz.f(39),
                                color: const Color(0x62DEE6DA),
                              ),
                              Icon(
                                Icons.eco,
                                size: Sz.f(48),
                                color: const Color(0xFFB8E7A1),
                              ),
                              Icon(
                                Icons.eco,
                                size: Sz.f(32),
                                color: const Color(0xFFB8E7A1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        Sz.f(30),
                        isShort ? Sz.f(29) : Sz.f(34),
                        Sz.f(30),
                        isShort ? Sz.f(18) : Sz.f(22),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: tEyebrow(color: const Color(0xFFFFD47C))
                                .copyWith(
                                  fontSize: Sz.f(isWide ? 10 : 8.2),
                                  letterSpacing: Sz.f(0.75),
                                  height: 1.55,
                                ),
                          ),
                          SizedBox(height: Sz.f(isShort ? 7 : 10)),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: Sz.f(isWide ? 35 : 27),
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              height: 1.08,
                              letterSpacing: -0.35,
                              shadows: const [
                                Shadow(
                                  color: Color(0x44000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: Sz.f(isShort ? 8 : 11)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: Sz.f(38),
                                height: 1.5,
                                color: const Color(0xFFFFD47C),
                              ),
                              SizedBox(width: Sz.f(8)),
                              Icon(
                                Icons.eco_outlined,
                                size: Sz.f(13),
                                color: const Color(0xFFC0F6D8),
                              ),
                              SizedBox(width: Sz.f(8)),
                              Container(
                                width: Sz.f(38),
                                height: 1.5,
                                color: const Color(0xFFFFD47C),
                              ),
                            ],
                          ),
                          SizedBox(height: Sz.f(isShort ? 8 : 10)),
                          Text(
                            tagline,
                            textAlign: TextAlign.center,
                            style: tBody(
                              isWide ? 14 : 12.5,
                              color: Colors.white.withValues(alpha: 0.96),
                            ).copyWith(height: 1.4, letterSpacing: 0.1),
                          ),
                          SizedBox(height: Sz.f(isShort ? 14 : 18)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Sz.f(isWide ? 25 : 19),
                              vertical: Sz.f(isShort ? 10 : 11),
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xD92D8B60), Color(0xD913553D)],
                              ),
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(
                                color: const Color(0xFF9CF2C7),
                                width: 1.25,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7DF2B9)
                                      .withValues(alpha: 0.23),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.landscape_outlined,
                                  color: const Color(0xFFC7FFE4),
                                  size: Sz.f(18),
                                ),
                                SizedBox(width: Sz.f(10)),
                                Text(
                                  'EXPLORE THE PARK',
                                  style: tBody(
                                    9.5,
                                    color: Colors.white,
                                    weight: FontWeight.w800,
                                  ).copyWith(letterSpacing: Sz.f(1.25)),
                                ),
                                SizedBox(width: Sz.f(11)),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: const Color(0xFFFFD47C),
                                  size: Sz.f(18),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Centered emblem overlaps the panel's top edge.
        Positioned(
          top: 0,
          child: Container(
            width: logoSize,
            height: logoSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xF04C916B), Color(0xF00D3E2D)],
              ),
              border: Border.all(color: const Color(0xFFFFD47C), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(Sz.f(isWide ? 13 : 11)),
              child: CustomPaint(
                painter: const HangulAntlerPainter(color: Color(0xFFFFF1B8)),
                size: Size.square(Sz.f(isWide ? 39 : 34)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Custom Hangul/stag antler emblem matching the reference design.
class HangulAntlerPainter extends CustomPainter {
  final Color color;

  const HangulAntlerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    // Left antler: central beam and three rising tines.
    final left = Path()
      ..moveTo(w * .49, h * .68)
      ..cubicTo(w * .43, h * .57, w * .34, h * .43, w * .22, h * .20)
      ..moveTo(w * .37, h * .45)
      ..lineTo(w * .17, h * .43)
      ..moveTo(w * .31, h * .34)
      ..lineTo(w * .30, h * .16)
      ..moveTo(w * .42, h * .55)
      ..lineTo(w * .23, h * .58);
    canvas.drawPath(left, p);

    // Right antler mirrors the left.
    final right = Path()
      ..moveTo(w * .51, h * .68)
      ..cubicTo(w * .57, h * .57, w * .66, h * .43, w * .78, h * .20)
      ..moveTo(w * .63, h * .45)
      ..lineTo(w * .83, h * .43)
      ..moveTo(w * .69, h * .34)
      ..lineTo(w * .70, h * .16)
      ..moveTo(w * .58, h * .55)
      ..lineTo(w * .77, h * .58);
    canvas.drawPath(right, p);

    // Small central stag face and muzzle.
    final face = Path()
      ..moveTo(w * .43, h * .58)
      ..lineTo(w * .45, h * .72)
      ..quadraticBezierTo(w * .50, h * .80, w * .55, h * .72)
      ..lineTo(w * .57, h * .58)
      ..moveTo(w * .45, h * .70)
      ..lineTo(w * .39, h * .76)
      ..moveTo(w * .55, h * .70)
      ..lineTo(w * .61, h * .76);
    canvas.drawPath(face, p);
  }

  @override
  bool shouldRepaint(covariant HangulAntlerPainter oldDelegate) =>
      oldDelegate.color != color;
}
