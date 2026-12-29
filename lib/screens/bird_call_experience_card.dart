import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class BirdCallExperienceCard extends StatefulWidget {
  const BirdCallExperienceCard({super.key, required this.onTap,
    this.imagePath = 'assets/content/birds/himalayan_bulbul.jpg'});
  final VoidCallback onTap;
  final String imagePath;

  @override
  State<BirdCallExperienceCard> createState() => _BirdCallExperienceCardState();
}

class _BirdCallExperienceCardState extends State<BirdCallExperienceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this, duration: const Duration(seconds: 3),
  );
  bool _pressed = false;
  static const gold = Color(0xFFE5C47E);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, area) {
      final width = area.maxWidth;
      final wide = width >= 850;
      final stacked = width < 300 || MediaQuery.textScalerOf(context).scale(16) > 22;
      final scale = wide ? (width / 1050).clamp(1.0, 1.5).toDouble() : 1.0;
      final radius = BorderRadius.circular(20 * scale);
      final photoWidth = width * (wide ? .36 : .32);
      final photo = Stack(fit: StackFit.expand, children: [
        Image.asset(widget.imagePath, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const ColoredBox(
            color: Color(0xFF244E39),
            child: Center(child: Icon(Icons.eco_outlined, color: gold, size: 48)),
          )),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          colors: [Color(0x00132F24), Color(0x66132F24)],
          begin: Alignment.centerLeft, end: Alignment.centerRight,
        ))),
      ]);
      final content = Padding(
        padding: EdgeInsets.all((wide ? 24 : 12) * scale),
        child: Column(mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('INTERACTIVE EXPERIENCE', style: TextStyle(color: gold,
            fontSize: (wide ? 12 : 9) * scale, letterSpacing: 1.2,
            fontWeight: FontWeight.w700)),
          SizedBox(height: 6 * scale),
          Text('Voices of the Wild', style: TextStyle(color: const Color(0xFFFFF1D5),
            fontSize: (wide ? 31 : 20) * scale, fontFamily: 'serif', fontWeight: FontWeight.w700)),
          SizedBox(height: 5 * scale),
          Text("Discover the melodies of Dachigam's birds.", style: TextStyle(
            color: const Color(0xFFBFD5C6), fontSize: (wide ? 16 : 12) * scale, height: 1.35)),
          SizedBox(height: 8 * scale),
          RepaintBoundary(child: SizedBox(width: wide ? 240 * scale : 140, height: 24 * scale,
            child: CustomPaint(painter: _WavePainter(_wave)))),
          SizedBox(height: 8 * scale),
          Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
            decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(40)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.headphones_rounded, size: 17 * scale, color: const Color(0xFF123B29)),
              SizedBox(width: 6 * scale),
              Flexible(child: Text('Listen to Bird Calls', style: TextStyle(
                color: const Color(0xFF123B29), fontSize: (wide ? 15 : 11) * scale, fontWeight: FontWeight.w800))),
              SizedBox(width: 5 * scale),
              Icon(Icons.arrow_forward_rounded, color: const Color(0xFF123B29), size: 15 * scale),
            ]),
          ),
        ]),
      );
      return Semantics(button: true, label: 'Voices of the Wild. Listen to Bird Calls',
        child: AnimatedScale(scale: _pressed ? .985 : 1, duration: const Duration(milliseconds: 150),
          child: Container(decoration: BoxDecoration(borderRadius: radius,
            boxShadow: const [BoxShadow(color: Color(0x226FCC94), blurRadius: 20, spreadRadius: 1)]),
            child: Material(color: const Color(0xFF183C2D),
              shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: gold, width: 1)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: widget.onTap, onHighlightChanged: (value) {
                if (mounted) setState(() => _pressed = value);
              }, child: Ink(decoration: const BoxDecoration(gradient: LinearGradient(
                colors: [Color(0xFF214B37), Color(0xFF102B22)],
              )), child: stacked
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(height: 150, child: photo), content])
                : IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(width: photoWidth, child: photo), Expanded(child: content),
                  ])),
              )),
            ),
          ),
        ),
      );
    });
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.animation) : super(repaint: animation);
  final Animation<double> animation;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFE5C47E)..strokeWidth = 2..strokeCap = StrokeCap.round;
    const count = 30;
    for (var i = 0; i < count; i++) {
      final x = (i + .5) * size.width / count;
      final phase = i * .81 + animation.value * math.pi * 2;
      final half = size.height * (.12 + .32 * math.pow(math.sin(phase), 2));
      canvas.drawLine(Offset(x, size.height / 2 - half), Offset(x, size.height / 2 + half), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => oldDelegate.animation != animation;
}
