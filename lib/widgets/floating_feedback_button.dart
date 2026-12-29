import 'package:material_ui/material_ui.dart';

class FloatingFeedbackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const FloatingFeedbackButton({super.key, required this.onPressed});

  @override
  State<FloatingFeedbackButton> createState() => _FloatingFeedbackButtonState();
}

class _FloatingFeedbackButtonState extends State<FloatingFeedbackButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _glowAnimation;

  bool _isHovered = false;
  bool _isPressed = false;

  static const Color _gold = Color(0xFFFFD47C);
  static const Color _darkGreen = Color(0xFF123D29);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _glowAnimation = Tween<double>(
      begin: 0.12,
      end: 0.42,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);

    final scale = (screen.shortestSide / 768).clamp(0.80, 1.80).toDouble();

    final radius = BorderRadius.only(
      topLeft: Radius.circular(22 * scale),
      bottomLeft: Radius.circular(22 * scale),
    );

    return Semantics(
      button: true,
      label: 'Leave Your Feedback',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,

        onEnter: (_) {
          setState(() => _isHovered = true);
        },

        onExit: (_) {
          setState(() => _isHovered = false);
        },

        child: GestureDetector(
          behavior: HitTestBehavior.opaque,

          onTapDown: (_) {
            setState(() => _isPressed = true);
          },

          onTapUp: (_) {
            setState(() => _isPressed = false);
          },

          onTapCancel: () {
            setState(() => _isPressed = false);
          },

          onTap: widget.onPressed,

          child: AnimatedScale(
            scale: _isPressed ? 0.96 : 1.0,
            alignment: Alignment.centerRight,

            duration: const Duration(milliseconds: 180),

            child: AnimatedBuilder(
              animation: _glowAnimation,

              builder: (context, child) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),

                  width: (_isHovered ? 64 : 54) * scale,

                  constraints: BoxConstraints(minHeight: 210 * scale),

                  padding: EdgeInsets.symmetric(
                    vertical: 22 * scale,
                    horizontal: 12 * scale,
                  ),

                  decoration: BoxDecoration(
                    borderRadius: radius,

                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF0C1),
                        Color(0xFFFFD47C),
                        Color(0xFFD6A94E),
                      ],
                    ),

                    border: Border.all(
                      color: const Color(0xFFFFF1C8),
                      width: 1.3 * scale,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: _gold.withValues(alpha: _glowAnimation.value),
                        blurRadius: 22 * scale,
                        spreadRadius: 2 * scale,
                      ),

                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 14 * scale,
                        offset: const Offset(-4, 4),
                      ),
                    ],
                  ),

                  child: child,
                );
              },

              child: RotatedBox(
                quarterTurns: 3,

                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(
                      Icons.rate_review_outlined,
                      color: _darkGreen,
                      size: 23 * scale,
                    ),

                    SizedBox(width: 12 * scale),

                    Text(
                      'Leave Your Feedback',
                      style: TextStyle(
                        color: _darkGreen,
                        fontSize: 15 * scale,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
