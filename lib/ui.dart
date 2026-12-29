import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';

/// Scrollable page with the standard side gutter and spacing between blocks.
class PageList extends StatelessWidget {
  final List<Widget> children;

  const PageList({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(Sz.f(12), Sz.f(12), Sz.f(12), Sz.f(24)),
      children: gap(children, Sz.f(12)),
    );
  }
}

List<Widget> gap(List<Widget> items, double space) {
  final out = <Widget>[];
  for (var i = 0; i < items.length; i++) {
    if (i > 0) out.add(SizedBox(height: space, width: space));
    out.add(items[i]);
  }
  return out;
}

class SectionHead extends StatelessWidget {
  final String eyebrow, title;
  final String? intro;

  const SectionHead(this.eyebrow, this.title, {super.key, this.intro});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: tEyebrow()),
        SizedBox(height: Sz.f(4)),
        Text(title, style: tDisplay(22)),
        if (intro != null && intro!.isNotEmpty) ...[
          SizedBox(height: Sz.f(4)),
          Text(intro!, style: tBody(10.5, color: K.muted)),
        ],
      ],
    );
  }
}

class Notice extends StatelessWidget {
  final String text;
  final Color color;

  const Notice(this.text, {super.key, this.color = K.gold});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Sz.f(8), vertical: Sz.f(6)),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(Sz.f(6)),
      ),
      child: Text(text, style: tBody(8.5, color: color)),
    );
  }
}

Widget sampleNotice() => Notice(str(store.meta['sampleNotice']));

class Pill extends StatelessWidget {
  final String text;

  const Pill(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Sz.f(5), vertical: Sz.f(1.5)),
      decoration: BoxDecoration(
        border: Border.all(color: K.gold.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: tBody(9, color: K.gold, weight: FontWeight.w700),
      ),
    );
  }
}

class ChipBtn extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;

  const ChipBtn(this.label, {super.key, this.on = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: on ? K.chinar : K.ink1,
      shape: StadiumBorder(side: BorderSide(color: on ? K.chinar : K.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sz.f(10),
            vertical: Sz.f(5),
          ),
          child: Text(
            label,
            style: tBody(
              9.5,
              color: on ? K.onChinar : K.text,
              weight: on ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class ChipRow extends StatelessWidget {
  final List<Widget> children;

  const ChipRow(this.children, {super.key});

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: Sz.f(5), runSpacing: Sz.f(5), children: children);
}

class TabsBar extends StatelessWidget {
  final List<List<String>> items; // [id, label]
  final String selected;
  final ValueChanged<String> onSelect;

  const TabsBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sz.f(3)),
      decoration: BoxDecoration(
        color: K.ink1,
        border: Border.all(color: K.line),
        borderRadius: BorderRadius.circular(Sz.f(8)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final t in items)
              Padding(
                padding: EdgeInsets.only(right: Sz.f(3)),
                child: Material(
                  color: t[0] == selected ? K.ink2 : Colors.transparent,
                  borderRadius: BorderRadius.circular(Sz.f(6)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Sz.f(6)),
                    onTap: () => onSelect(t[0]),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sz.f(10),
                        vertical: Sz.f(7),
                      ),
                      decoration: t[0] == selected
                          ? BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: K.chinar,
                                  width: Sz.f(1.5),
                                ),
                              ),
                            )
                          : null,
                      child: Text(
                        t[1],
                        style: tBody(
                          9.5,
                          color: t[0] == selected ? K.text : K.muted,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Picture from content (bundled asset, imported file or uploaded file).
class MediaImage extends StatelessWidget {
  final String? src;
  final double? aspect;
  final double radius;
  final BoxFit fit;

  const MediaImage(
    this.src, {
    super.key,
    this.aspect,
    this.radius = 0,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final img = Image(
      image: store.image(src),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => Container(
        color: K.ink2,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: K.muted,
          size: Sz.f(18),
        ),
      ),
    );
    final Widget clipped = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: img,
    );
    return aspect == null
        ? clipped
        : AspectRatio(aspectRatio: aspect!, child: clipped);
  }
}

bool isIllustration(String? src) => (src ?? '').startsWith('media/art/');

class IllustrationTag extends StatelessWidget {
  const IllustrationTag({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: Sz.f(4), vertical: Sz.f(1)),
    decoration: BoxDecoration(
      color: K.ink0.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(Sz.f(3)),
    ),
    child: Text('Illustration', style: tBody(6.5, color: K.muted)),
  );
}

class Btn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool primary, danger, small;
  final VoidCallback? onTap;

  const Btn(
    this.label, {
    super.key,
    this.icon,
    this.primary = false,
    this.danger = false,
    this.small = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = primary ? K.chinar : (danger ? Colors.transparent : K.ink2);
    final fg = primary ? K.onChinar : (danger ? K.alert : K.text);
    final border = primary ? K.chinar : (danger ? K.alert : K.line);
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sz.f(7)),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sz.f(7)),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sz.f(small ? 8 : 11),
            vertical: Sz.f(small ? 4.5 : 7.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: Sz.f(small ? 10 : 12), color: fg),
                SizedBox(width: Sz.f(5)),
              ],
              Text(
                label,
                style: tBody(
                  small ? 9 : 11,
                  color: fg,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A button that asks for a second tap before running (kiosks have no confirm dialogs).
class ConfirmBtn extends StatefulWidget {
  final String label;
  final VoidCallback onConfirmed;
  final bool small;

  const ConfirmBtn(
    this.label, {
    super.key,
    required this.onConfirmed,
    this.small = true,
  });

  @override
  State<ConfirmBtn> createState() => _ConfirmBtnState();
}

class _ConfirmBtnState extends State<ConfirmBtn> {
  bool armed = false;

  @override
  Widget build(BuildContext context) {
    return Btn(
      armed ? 'Tap again to confirm' : widget.label,
      danger: true,
      small: widget.small,
      onTap: () {
        if (armed) {
          setState(() => armed = false);
          widget.onConfirmed();
        } else {
          setState(() => armed = true);
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) setState(() => armed = false);
          });
        }
      },
    );
  }
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color color;
  final Color border;

  const Panel({
    super.key,
    required this.child,
    this.padding,
    this.color = K.ink1,
    this.border = K.line,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? EdgeInsets.all(Sz.f(10)),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(Sz.f(9)),
    ),
    child: child,
  );
}

/// Label / value list.
class KV extends StatelessWidget {
  final List<List<String>> rows;

  const KV(this.rows, {super.key});

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        children: gap([
          for (final r in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: Sz.f(110),
                  child: Text(r[0], style: tBody(12, color: K.muted)),
                ),
                Expanded(child: Text(r[1], style: tBody(11))),
              ],
            ),
        ], Sz.f(5)),
      ),
    );
  }
}

/// Two-column grid that sizes rows to their content.
class Grid2 extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const Grid2(this.children, {super.key, this.spacing = 8});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: Sz.f(spacing)),
              Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: gap(rows, Sz.f(spacing)));
  }
}

class ListRow extends StatelessWidget {
  final IconData? icon;
  final String? image;
  final String title;
  final String sub;
  final VoidCallback onTap;

  const ListRow({
    super.key,
    this.icon,
    this.image,
    required this.title,
    this.sub = '',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: K.ink1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sz.f(9)),
        side: const BorderSide(color: K.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Sz.f(9)),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sz.f(10),
            vertical: Sz.f(9),
          ),
          child: Row(
            children: [
              if (image != null) ...[
                SizedBox(
                  width: Sz.f(64),
                  child: MediaImage(image, aspect: 4 / 3, radius: Sz.f(5)),
                ),
                SizedBox(width: Sz.f(10)),
              ],
              if (icon != null) ...[
                Icon(icon, color: K.muted, size: Sz.f(16)),
                SizedBox(width: Sz.f(10)),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tDisplay(12)),
                    if (sub.isNotEmpty)
                      Text(sub, style: tBody(9, color: K.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: K.muted, size: Sz.f(16)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hangul antler emblem.
class Antler extends StatelessWidget {
  final double size;
  final Color color;

  const Antler({super.key, required this.size, this.color = K.chinar});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _AntlerPainter(color));
}

class _AntlerPainter extends CustomPainter {
  final Color color;

  _AntlerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(12 * s, 21 * s)
      ..cubicTo(12 * s, 15 * s, 10 * s, 11 * s, 7 * s, 8 * s)
      ..moveTo(12 * s, 21 * s)
      ..cubicTo(12 * s, 15 * s, 14 * s, 11 * s, 17 * s, 8 * s);
    const tines = [
      [7.0, 8.0, 4.0, 5.5],
      [8.6, 10.3, 5.2, 10.6],
      [10.2, 13.4, 6.9, 14.4],
      [17.0, 8.0, 20.0, 5.5],
      [15.4, 10.3, 18.8, 10.6],
      [13.8, 13.4, 17.1, 14.4],
    ];
    for (final t in tines) {
      path
        ..moveTo(t[0] * s, t[1] * s)
        ..lineTo(t[2] * s, t[3] * s);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _AntlerPainter old) => old.color != color;
}

void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: tBody(10, color: K.ink0, weight: FontWeight.w700),
      ),
      backgroundColor: K.text,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ),
  );
}

String fmtLL(double lat, double lng) =>
    '${lat.abs().toStringAsFixed(4)}° ${lat >= 0 ? 'N' : 'S'}, ${lng.abs().toStringAsFixed(4)}° ${lng >= 0 ? 'E' : 'W'}';
