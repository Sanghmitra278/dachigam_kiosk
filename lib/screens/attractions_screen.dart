
import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'map_screen.dart';

class AttractionScreen extends StatelessWidget {
  final String id;

  const AttractionScreen({
    super.key,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    final a = find('attractions', id);

    if (a == null) {
      return const Center(
        child: Text('Attraction not found.'),
      );
    }

    final pin = str(a['pin']);
    final image = str(a['image']);
    final name = str(a['name']);
    final about = str(a['about']);
    final timing = str(a['timing']);
    final reach = str(a['reach']);

    return PageList(
      children: [
        // Main attraction image
        Hero(
          tag: 'attraction-$id',
          createRectTween: (begin, end) =>
              MaterialRectArcTween(
                begin: begin,
                end: end,
              ),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Sz.f(14)),
              child: Stack(
                children: [
                  MediaImage(
                    image,
                    aspect: 16 / 9,
                    radius: Sz.f(14),
                  ),

                  // Image overlay for a cinematic appearance
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                          ],
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // Attraction title over the image
                  Positioned(
                    left: Sz.f(22),
                    right: Sz.f(22),
                    bottom: Sz.f(20),
                    child: Text(
                      name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Sz.f(27),
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 8,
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

        SizedBox(height: Sz.f(22)),

        // Section heading
        SectionHead(
          'DISCOVER DACHIGAM',
          'About this place',
        ),

        Text(
          about,
          style: tBody(14, height: 1.7),
        ),

        SizedBox(height: Sz.f(22)),

        // Information cards
        SectionHead(
          'PLAN YOUR VISIT',
          'Visitor information',
        ),

        KV([
          ['Timings', timing],
          ['How to reach', reach],
        ]),

        // Map action
        if (pin.isNotEmpty) ...[
          SizedBox(height: Sz.f(22)),
          Btn(
            'Explore location on map',
            icon: Icons.map_outlined,
            primary: true,
            onTap: () => go(
              MapScreen(
                view: 'park',
                pin: pin,
              ),
              'maps',
              pin,
            ),
          ),
        ],
      ],
    );
  }
}
