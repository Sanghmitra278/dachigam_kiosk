import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class PlantScreen extends StatelessWidget {
  final String id;

  const PlantScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final f = find('flora', id);

    if (f == null) {
      return const Center(child: Text('Not found.'));
    }

    final image = str(f['image']);
    final heroTag = 'flora-$id';

    return PageList(
      children: [
        Hero(
          tag: heroTag,
          createRectTween: (begin, end) =>
              MaterialRectArcTween(begin: begin, end: end),
          child: Material(
            color: Colors.transparent,
            child: MediaImage(
              image,
              aspect: 16 / 10,
              radius: Sz.f(10),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              str(f['type']).toUpperCase(),
              style: tEyebrow(),
            ),
            Text(
              str(f['name']),
              style: tDisplay(24),
            ),
            Text(
              str(f['sci']),
              style: tBody(
                10.5,
                color: K.muted,
                style: FontStyle.italic,
              ),
            ),
          ],
        ),
        Text(
          str(f['about']),
          style: tBody(12, height: 1.55),
        ),
        KV([
          ['Importance', str(f['uses'])],
        ]),
      ],
    );
  }
}