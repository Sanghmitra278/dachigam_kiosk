import 'package:flutter/material.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'map_screen.dart';

class AttractionScreen extends StatelessWidget {
  final String id;
  const AttractionScreen({super.key, required this.id});

  static const bg = Color(0xFF081A12);
  static const panel = Color(0xFF10271C);
  static const line = Color(0xFF315442);
  static const cream = Color(0xFFF4F0E5);
  static const muted = Color(0xFFB7C5B9);
  static const leaf = Color(0xFFB9D4B7);
  static const orange = Color(0xFFF19A42);

  Map<String, dynamic>? _attraction() {
    for (final item in store.list('attractions')) {
      if (str(item['id']) == id) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final a = _attraction();
    if (a == null) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          foregroundColor: cream,
          title: const Text('Attraction'),
        ),
        body: const Center(
          child: Text('Attraction not found.', style: TextStyle(color: cream)),
        ),
      );
    }

    final name = str(a['name']);
    final image = str(a['image']);
    final pin = str(a['pin']);
    final about = str(a['about']);
    final timing = str(a['timing']);
    final reach = str(a['reach']);
    final rawGallery = a['gallery'];
    final gallery = rawGallery is List
        ? rawGallery.map((e) => str(e)).where((e) => e.trim().isNotEmpty).toList()
        : <String>[];
    final photos = gallery.isNotEmpty ? gallery : (image.isNotEmpty ? [image] : <String>[]);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final kiosk = width >= 900;
            final pad = kiosk ? 28.0 : 16.0;

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1400),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(pad, pad, pad, pad * 1.5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _hero(context, name, image, kiosk),
                            SizedBox(height: kiosk ? 22 : 18),
                            _aboutCard(about, kiosk),
                            SizedBox(height: kiosk ? 24 : 20),
                            _heading(Icons.info_outline_rounded, 'Visitor information', kiosk),
                            const SizedBox(height: 12),
                            _visitorInfo(timing, reach, kiosk),
                            if (photos.isNotEmpty) ...[
                              SizedBox(height: kiosk ? 24 : 20),
                              Row(
                                children: [
                                  Icon(Icons.photo_library_outlined, color: orange, size: kiosk ? 30 : 24),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Gallery',
                                      style: TextStyle(
                                        color: cream,
                                        fontSize: kiosk ? 24 : 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${photos.length} ${photos.length == 1 ? 'photo' : 'photos'}',
                                    style: const TextStyle(color: leaf, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _gallery(photos, kiosk),
                            ],
                            SizedBox(height: kiosk ? 26 : 22),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: pin.trim().isEmpty
                                    ? null
                                    : () => go(MapScreen(view: 'park', pin: pin), 'maps', pin),
                                icon: const Icon(Icons.map_outlined),
                                label: const Text('Explore location on map'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: orange,
                                  foregroundColor: const Color(0xFF1C2118),
                                  disabledBackgroundColor: line,
                                  disabledForegroundColor: muted,
                                  padding: EdgeInsets.symmetric(vertical: kiosk ? 22 : 15),
                                  textStyle: TextStyle(fontSize: kiosk ? 18 : 13, fontWeight: FontWeight.w800),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, String name, String image, bool kiosk) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(kiosk ? 24 : 18),
      child: SizedBox(
        width: double.infinity,
        height: kiosk ? 440 : 245,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              MediaImage(image, aspect: 16 / 10, radius: 0)
            else
              const ColoredBox(color: panel),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .32, .62, 1],
                  colors: [Color(0x40000000), Color(0x08000000), Color(0x55061710), Color(0xF0081A12)],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _circleButton(
                Icons.arrow_back_rounded,
                'Back',
                    () => Navigator.of(context).maybePop(),
                kiosk,
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: bg.withValues(alpha: .84),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: line),
                ),
                child: Text(
                  'DACHIGAM PARK',
                  style: TextStyle(color: leaf, fontSize: kiosk ? 11 : 8, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                ),
              ),
            ),
            Positioned(
              left: kiosk ? 28 : 16,
              right: kiosk ? 28 : 16,
              bottom: kiosk ? 26 : 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco_outlined, color: leaf, size: 17),
                      const SizedBox(width: 7),
                      Text(
                        'DISCOVER DACHIGAM',
                        style: TextStyle(color: leaf, fontSize: kiosk ? 13 : 9, fontWeight: FontWeight.w800, letterSpacing: 1.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: cream,
                      fontSize: kiosk ? 42 : 27,
                      height: 1.06,
                      fontWeight: FontWeight.w800,
                      shadows: const [Shadow(color: Colors.black54, blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Color(0xFFE4D3B0), size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Dachigam National Park, Srinagar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: cream.withValues(alpha: .9), fontSize: kiosk ? 16 : 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: kiosk ? 78 : 54,
                    height: 3,
                    decoration: BoxDecoration(color: orange, borderRadius: BorderRadius.circular(4)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, String tooltip, VoidCallback onPressed, bool kiosk) {
    return Material(
      color: bg.withValues(alpha: .82),
      shape: const CircleBorder(side: BorderSide(color: line)),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: cream),
        iconSize: kiosk ? 26 : 21,
        constraints: BoxConstraints.tightFor(width: kiosk ? 50 : 40, height: kiosk ? 50 : 40),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _aboutCard(String about, bool kiosk) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(kiosk ? 24 : 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF123123), Color(0xFF0D2118)],
        ),
        borderRadius: BorderRadius.circular(kiosk ? 20 : 14),
        border: Border.all(color: const Color(0xFF3D7054)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.eco_rounded, color: leaf, size: kiosk ? 34 : 27),
          SizedBox(width: kiosk ? 16 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About this place', style: TextStyle(color: cream, fontSize: kiosk ? 27 : 19, fontWeight: FontWeight.w800)),
                SizedBox(height: kiosk ? 12 : 8),
                Text(
                  about.isEmpty ? 'Discover this place and its role in the Dachigam landscape.' : about,
                  style: TextStyle(color: cream.withValues(alpha: .9), fontSize: kiosk ? 17 : 12, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(IconData icon, String title, bool kiosk) {
    return Row(
      children: [
        Icon(icon, color: orange, size: kiosk ? 32 : 25),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(color: cream, fontSize: kiosk ? 25 : 18, fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _visitorInfo(String timing, String reach, bool kiosk) {
    Widget info(IconData icon, String title, String value) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: leaf, size: kiosk ? 30 : 23),
          SizedBox(width: kiosk ? 14 : 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: leaf, fontSize: kiosk ? 17 : 12, fontWeight: FontWeight.w800)),
                SizedBox(height: kiosk ? 8 : 5),
                Text(
                  value.isEmpty ? 'Please check locally before visiting.' : value,
                  style: TextStyle(color: cream.withValues(alpha: .92), fontSize: kiosk ? 16 : 11, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: kiosk ? 20 : 13, vertical: kiosk ? 20 : 14),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(kiosk ? 18 : 12),
        border: Border.all(color: line),
      ),
      child: kiosk
          ? Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: info(Icons.access_time_rounded, 'Timings', timing)),
          Container(width: 1, height: 82, margin: const EdgeInsets.symmetric(horizontal: 18), color: line),
          Expanded(child: info(Icons.location_on_outlined, 'How to reach', reach)),
        ],
      )
          : Column(
        children: [
          info(Icons.access_time_rounded, 'Timings', timing),
          const SizedBox(height: 12),
          Container(height: 1, color: line),
          const SizedBox(height: 12),
          info(Icons.location_on_outlined, 'How to reach', reach),
        ],
      ),
    );
  }

  Widget _gallery(List<String> images, bool kiosk) {
    final shown = images.take(kiosk ? 5 : 4).toList();
    return SizedBox(
      height: kiosk ? 150 : 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shown.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) => Container(
          width: kiosk ? 190 : 104,
          decoration: BoxDecoration(
            border: Border.all(color: index == 0 ? orange : line, width: index == 0 ? 2 : 1),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaImage(shown[index], aspect: 4 / 3, radius: 0),
        ),
      ),
    );
  }
}
