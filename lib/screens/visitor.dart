import 'package:dachigam_kiosk/screens/plant_screen.dart';
import 'package:dachigam_kiosk/screens/visitor_guide_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import '../widgets/about_screen.dart';
import '../widgets/info_card.dart';
import '../widgets/wildlife.dart';
import 'attractions_screen.dart';
import 'bird_call_experience_card.dart';
import 'bird_call_screen.dart';
import 'intro_video_screen.dart';
import 'map_screen.dart';
import 'media_pages.dart';

Map<String, dynamic>? find(String key, String id) {
  for (final m in store.list(key)) {
    if (str(m['id']) == id) return m;
  }
  return null;
}

// ---------------------------------------------------------------- Home

class HomeScreen extends StatelessWidget {
  final Widget? heroHeader;

  const HomeScreen({super.key, this.heroHeader});

  static const String _hero = 'assets/images/hero_banner.jpg';

  Widget _photo(
    String path, {
    double? height,
    double radius = 14,
    BoxFit fit = BoxFit.cover,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        width: double.infinity,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height ?? 160,
            color: K.ink2,
            alignment: Alignment.center,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: K.muted,
              size: 32,
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String eyebrow, String title, double scale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: tEyebrow()),
        SizedBox(height: 5 * scale),
        Text(title, style: tDisplay(24 * scale)),
      ],
    );
  }

  Widget _factCard({
    required String image,
    required IconData icon,
    required String label,
    required String value,
    required double scale,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14 * scale),
        // border: Border.all(color: K.line, width: 1.2),
        border: Border.all(color: Colors.white, width: 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.28),
            blurRadius: 12 * scale,
            offset: Offset(0, 5 * scale),
          ),
          BoxShadow(
            color: K.gold.withValues(alpha: 0.06),
            blurRadius: 8 * scale,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13 * scale),
        child: SizedBox(
          height: 140 * scale,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/$image',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(color: K.ink2),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x5508140F), Color(0xD908140F)],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(14 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: K.gold, size: 27 * scale),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label.toUpperCase(), style: tEyebrow()),
                        SizedBox(height: 4 * scale),
                        Text(value, style: tDisplay(17 * scale)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureCard({
    required String image,
    required String title,
    required String description,
    required double scale,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: K.ink1,
        borderRadius: BorderRadius.circular(14 * scale),
        //border: Border.all(color: K.line, width: 1.2),
        border: Border.all(color: Colors.white, width: 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.28),
            blurRadius: 12 * scale,
            offset: Offset(0, 5 * scale),
          ),
          BoxShadow(
            color: K.gold.withValues(alpha: 0.06),
            blurRadius: 8 * scale,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Material(
        color: K.ink1,
        borderRadius: BorderRadius.circular(13 * scale),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.35,
                child: Image.asset(
                  'assets/images/$image',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: K.ink2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(12 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tDisplay(16 * scale)),
                    SizedBox(height: 4 * scale),
                    Text(description, style: tBody(11 * scale, color: K.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = MediaQuery.sizeOf(context).width;
        final kiosk = screenWidth >= 1000;
        final scale = kiosk
            ? (screenWidth / 1400).clamp(0.9, 1.35).toDouble()
            : (screenWidth / 400).clamp(0.85, 1.15).toDouble();

        final horizontalPadding = kiosk ? 32.0 * scale : 16.0 * scale;
        final contentWidth = kiosk ? 1500.0 : double.infinity;
        final factColumns = screenWidth >= 1200 ? 4 : 2;
        final featureColumns = screenWidth >= 1200 ? 4 : 2;
        final gap = 12.0 * scale;

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 28 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HERO PHOTOGRAPH
              SizedBox(
                // Keep the hero cinematic on kiosks, but compact on phones/AVD.
                height:
                    (kiosk ? 410 * scale : 270 * scale) +
                    (heroHeader == null ? 0 : (kiosk ? 105 : 78) * scale),
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      _hero,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(color: K.ink2),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.35, 1.0],
                          colors: [
                            Color(0xA008140F),
                            Color(0x3308140F),
                            Color(0xF008140F),
                          ],
                        ),
                      ),
                    ),
                    if (heroHeader != null)
                      Positioned(top: 0, left: 0, right: 0, child: heroHeader!),
                    Positioned(
                      left: (kiosk ? 32 : 16) * scale,
                      right: (kiosk ? 32 : 16) * scale,
                      bottom: (kiosk ? 26 : 16) * scale,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WELCOME TO DACHIGAM',
                            style: tEyebrow().copyWith(
                              color: K.chinar2,
                              letterSpacing: 1.5,
                              fontSize: kiosk ? 18 * scale : 9.5 * scale,
                            ),
                          ),
                          SizedBox(height: (kiosk ? 8 : 4) * scale),
                          Text(
                            'Dachigam National Park',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tDisplay(kiosk ? 38 * scale : 23 * scale)
                                .copyWith(color: K.text, height: 1.05),
                          ),
                          SizedBox(height: 4 * scale),
                          Text(
                            'Home of the Hangul, the Kashmir stag',
                            style: tBody(
                              kiosk ? 17 * scale : 11.5 * scale,
                              color: K.text,
                            ),
                          ),
                          SizedBox(height: (kiosk ? 16 : 10) * scale),
                          // Compact responsive actions for phone/AVD; flexible
                          // buttons stay side-by-side whenever they fit.
                          LayoutBuilder(
                            builder: (context, heroActions) {
                              final compactRow =
                                  !kiosk && heroActions.maxWidth >= 270;
                              final buttonStyle = FilledButton.styleFrom(
                                backgroundColor: K.chinar,
                                foregroundColor: K.onChinar,
                                minimumSize: Size(
                                  0,
                                  kiosk ? 50 * scale : 34 * scale,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: kiosk ? 18 * scale : 8 * scale,
                                  vertical: kiosk ? 14 * scale : 7 * scale,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              );

                              final filmButton = FilledButton.icon(
                                onPressed: () => go(
                                  const IntroVideoScreen(),
                                  'intro-video',
                                  'intro-video',
                                ),
                                style: buttonStyle,
                                icon: Icon(
                                  Icons.play_circle_outline,
                                  size: kiosk ? 22 * scale : 14 * scale,
                                ),
                                label: Text(
                                  'Watch Introduction Film',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tBody(
                                    kiosk ? 13 * scale : 9.5 * scale,
                                    color: K.onChinar,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              );

                              final guideButton = FilledButton.icon(
                                onPressed: () => go(
                                  const VisitorGuideScreen(),
                                  'visitor-guide',
                                  'visitor-guide',
                                ),
                                style: buttonStyle,
                                icon: Icon(
                                  Icons.menu_book_outlined,
                                  size: kiosk ? 22 * scale : 14 * scale,
                                ),
                                label: Text(
                                  'Read Visitor Guide',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tBody(
                                    kiosk ? 13 * scale : 9.5 * scale,
                                    color: K.onChinar,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              );

                              if (kiosk) {
                                return Wrap(
                                  spacing: 10 * scale,
                                  runSpacing: 8 * scale,
                                  children: [filmButton, guideButton],
                                );
                              }
                              if (compactRow) {
                                return Row(
                                  children: [
                                    Expanded(child: filmButton),
                                    SizedBox(width: 7 * scale),
                                    Expanded(child: guideButton),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  filmButton,
                                  SizedBox(height: 7 * scale),
                                  guideButton,
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding, 16 * scale,
                      horizontalPadding, 0,
                    ),
                    child: BirdCallExperienceCard(
                      onTap: () {
                        store.track('view', 'bird-calls');
                        openFull(const BirdCallScreen());
                      },
                    ),
                  ),
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: contentWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 26 * scale),

                        _sectionTitle(
                          '    At a glance',
                          '  Discover Dachigam',
                          scale,
                        ),
                        SizedBox(height: 6 * scale),
                        Text(
                          '   A few facts before you begin exploring.',
                          style: tBody(13 * scale, color: K.muted),
                        ),
                        SizedBox(height: 16 * scale),

                        // FACT IMAGE CARDS
                        LayoutBuilder(
                          builder: (context, box) {
                            final columns = box.maxWidth >= 1100
                                ? 4
                                : box.maxWidth >= 600
                                ? 4
                                : 2;
                            final cardWidth =
                                (box.maxWidth - gap * (columns - 1)) / columns;

                            return Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: _factCard(
                                    image: 'area.jpg',
                                    icon: Icons.landscape,
                                    label: 'Area',
                                    value: '141 km²',
                                    scale: scale,
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _factCard(
                                    image: 'altitude.jpg',
                                    icon: Icons.terrain,
                                    label: 'Altitude',
                                    value: '1,600–4,300 m',
                                    scale: scale,
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _factCard(
                                    image: 'since.jpg',
                                    icon: Icons.forest,
                                    label: 'National park since',
                                    value: '1981',
                                    scale: scale,
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _factCard(
                                    image: 'srinagar.jpg',
                                    icon: Icons.near_me,
                                    label: 'From Srinagar',
                                    value: 'About 22 km',
                                    scale: scale,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        SizedBox(height: 20 * scale),

                        // HANGUL DID-YOU-KNOW BANNER
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16 * scale),
                          child: Container(
                            color: K.ink1,
                            child: kiosk
                                ? Row(
                                    children: [
                                      Expanded(
                                        flex: 5,
                                        child: _photo(
                                          'assets/images/did_you_know.jpg',
                                          height: 170 * scale,
                                          radius: 0,
                                        ),
                                      ),
                                      Expanded(
                                        flex: 6,
                                        child: Padding(
                                          padding: EdgeInsets.all(22 * scale),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'DID YOU KNOW?',
                                                style: tEyebrow().copyWith(
                                                  color: K.chinar2,
                                                ),
                                              ),
                                              SizedBox(height: 10 * scale),
                                              Text(
                                                'Hangul stags shed their antlers every spring and grow a new set by autumn.',
                                                style: tBody(16 * scale),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _photo(
                                        'assets/images/did_you_know.jpg',
                                        height: 150 * scale,
                                        radius: 0,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.all(15 * scale),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'DID YOU KNOW?',
                                              style: tEyebrow().copyWith(
                                                color: K.chinar2,
                                              ),
                                            ),
                                            SizedBox(height: 6 * scale),
                                            Text(
                                              'Hangul stags shed their antlers every spring and grow a new set by autumn.',
                                              style: tBody(13 * scale),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        SizedBox(height: 28 * scale),

                        _sectionTitle(
                          '    Explore',
                          '  Nature, wildlife & heritage',
                          scale,
                        ),
                        SizedBox(height: 16 * scale),

                        // FEATURE PHOTOS
                        LayoutBuilder(
                          builder: (context, box) {
                            final columns = box.maxWidth >= 1100
                                ? featureColumns
                                : 2;
                            final cardWidth =
                                (box.maxWidth - gap * (columns - 1)) / columns;

                            return Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: [
                                SizedBox(
                                  width: cardWidth,
                                  child: _featureCard(
                                    image: 'wildlife.jpg',
                                    title: 'Wildlife',
                                    description:
                                        'Meet the park’s remarkable species.',
                                    scale: scale,
                                    onTap: () =>
                                        go(const WildlifeScreen(), 'wildlife'),
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _featureCard(
                                    image: 'flora.jpg',
                                    title: 'Flora',
                                    description:
                                        'Discover Kashmir’s plant life.',
                                    scale: scale,
                                    onTap: () =>
                                        go(const AboutScreen(), 'about'),
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: _featureCard(
                                    image: 'maps.jpg',
                                    title: 'Explore the landscape',
                                    description:
                                        'Find your way around the park.',
                                    scale: scale,
                                    onTap: () => go(const MapScreen(), 'maps'),
                                  ),
                                ),
                                SizedBox(
                                  width: cardWidth,
                                  child: Hero(
                                    tag: 'about',
                                    child: _featureCard(
                                      image: 'heritage.jpg',
                                      title: 'Heritage',
                                      description:
                                          'Explore the park’s natural story.',
                                      scale: scale,
                                      onTap: () => go(
                                        AttractionScreen(id: 'main-gate'),
                                        'about',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Flora
class FloraScreen extends StatelessWidget {
  const FloraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const SectionHead(
          'Flora',
          'Trees and plants',
          intro: "The forests that shelter Dachigam's wildlife.",
        ),
        Grid2([
          for (final f in store.list('flora'))
            InfoCard(
              image: str(f['image']),
              title: str(f['name']),
              sub: str(f['sci']),
              status: str(f['status']),
              heroTag: 'flora-${str(f['id'])}',
              onTap: () =>
                  go(PlantScreen(id: str(f['id'])), 'flora', str(f['id'])),
            ),
        ]),
        sampleNotice(),
      ],
    );
  }
}

// ---------------------------------------------------------------- Attractions
class AttractionsScreen extends StatelessWidget {
  const AttractionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const SectionHead(
          'Places to visit',
          'Attractions',
          intro: 'Inside the park and on its edge.',
        ),
        for (final a in store.list('attractions'))
          ListRow(
            image: str(a['image']),
            title: str(a['name']),
            sub: str(a['reach']),
            onTap: () => go(
              AttractionScreen(id: str(a['id'])),
              'attraction',
              str(a['id']),
            ),
          ),
        sampleNotice(),
      ],
    );
  }
}

// ---------------------------------------------------------------- Gallery
class GalleryScreen extends StatefulWidget {
  final String tab;

  const GalleryScreen({super.key, this.tab = 'photos'});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late String tab = widget.tab;

  @override
  Widget build(BuildContext context) {
    final photos = store.list('photos');
    final videos = store.list('videos');
    return PageList(
      children: [
        const SectionHead('Gallery', 'Photos and documentaries'),
        TabsBar(
          items: const [
            ['photos', 'Photo gallery'],
            ['videos', 'Videos and documentaries'],
          ],
          selected: tab,
          onSelect: (t) => setState(() => tab = t),
        ),
        if (tab == 'photos')
          photos.isEmpty
              ? const _Empty('No photos yet.')
              : Grid2([
                  for (var i = 0; i < photos.length; i++)
                    GestureDetector(
                      onTap: () {
                        store.track('item', 'gallery', str(photos[i]['id']));
                        openFull(PhotoViewer(start: i));
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(Sz.f(8)),
                        child: Stack(
                          children: [
                            MediaImage(str(photos[i]['src']), aspect: 4 / 5),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: EdgeInsets.fromLTRB(
                                  Sz.f(7),
                                  Sz.f(16),
                                  Sz.f(7),
                                  Sz.f(6),
                                ),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x0008140F),
                                      Color(0xE608140F),
                                    ],
                                  ),
                                ),
                                child: Text(
                                  str(photos[i]['title']),
                                  style: tBody(9, weight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ])
        else
          videos.isEmpty
              ? const _Empty('No videos yet.')
              : Grid2([
                  for (final v in videos)
                    Material(
                      color: K.ink1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sz.f(9)),
                        side: const BorderSide(color: K.line),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          store.track('item', 'gallery', str(v['id']));
                          openFull(VideoPage(video: v));
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                MediaImage(
                                  str(v['poster']).isEmpty
                                      ? 'media/art/dusk-500.jpg'
                                      : str(v['poster']),
                                  aspect: 16 / 9,
                                ),
                                Container(
                                  width: Sz.f(40),
                                  height: Sz.f(40),
                                  decoration: BoxDecoration(
                                    color: K.ink0.withValues(alpha: 0.7),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: K.text, width: 2),
                                  ),
                                  child: Icon(
                                    Icons.play_arrow,
                                    color: K.text,
                                    size: Sz.f(24),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.all(Sz.f(8)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Pill(
                                    str(v['kind']).isEmpty
                                        ? 'Video'
                                        : str(v['kind']),
                                  ),
                                  SizedBox(height: Sz.f(4)),
                                  Text(str(v['title']), style: tDisplay(12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ]),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;

  const _Empty(this.text);

  @override
  Widget build(BuildContext context) => Panel(
    child: Center(
      child: Padding(
        padding: EdgeInsets.all(Sz.f(16)),
        child: Text(text, style: tBody(11, color: K.muted)),
      ),
    ),
  );
}

// ---------------------------------------------------------------- Visitor guide
class GuideScreen extends StatefulWidget {
  final String tab;

  const GuideScreen({super.key, this.tab = 'guidelines'});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  late String tab = widget.tab;

  Widget numbered(List<String> items) => Column(
    children: gap([
      for (var i = 0; i < items.length; i++)
        Panel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: Sz.f(22),
                height: Sz.f(22),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: K.ink2,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: tBody(10, color: K.chinar2, weight: FontWeight.w700),
                ),
              ),
              SizedBox(width: Sz.f(10)),
              Expanded(child: Text(items[i], style: tBody(11.5))),
            ],
          ),
        ),
    ], Sz.f(6)),
  );

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (tab == 'guidelines') {
      body = numbered(asStrList(store.c['guidelines']));
    } else if (tab == 'rules') {
      body = numbered(asStrList(store.c['rules']));
    } else if (tab == 'faqs') {
      body = Column(
        children: gap([
          for (final f in store.list('faqs'))
            Container(
              decoration: BoxDecoration(
                color: K.ink1,
                border: Border.all(color: K.line),
                borderRadius: BorderRadius.circular(Sz.f(8)),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: K.chinar2,
                  collapsedIconColor: K.chinar2,
                  title: Text(
                    str(f['q']),
                    style: tBody(11.5, weight: FontWeight.w700),
                  ),
                  childrenPadding: EdgeInsets.fromLTRB(
                    Sz.f(14),
                    0,
                    Sz.f(14),
                    Sz.f(12),
                  ),
                  expandedAlignment: Alignment.centerLeft,
                  children: [Text(str(f['a']), style: tBody(11))],
                ),
              ),
            ),
        ], Sz.f(6)),
      );
    } else {
      final docs = store.list('documents');
      body = docs.isEmpty
          ? const _Empty('No documents yet.')
          : Column(
              children: gap([
                for (final d in docs)
                  ListRow(
                    icon: Icons.picture_as_pdf_outlined,
                    title: str(d['title']),
                    sub: 'PDF document. Tap to open.',
                    onTap: () {
                      store.track('item', 'guide', str(d['id']));
                      openFull(PdfPage(doc: d));
                    },
                  ),
              ], Sz.f(6)),
            );
    }
    return PageList(
      children: [
        const SectionHead(
          'Visitor guide',
          'Before you go',
          intro: 'Please read and follow these to keep the park safe for wildlife and visitors.',
        ),
        TabsBar(
          items: const [
            ['guidelines', 'Guidelines'],
            ['rules', 'Rules and regulations'],
            ['faqs', 'FAQs'],
            ['docs', 'Documents'],
          ],
          selected: tab,
          onSelect: (t) => setState(() => tab = t),
        ),
        body,
        sampleNotice(),
      ],
    );
  }
}

// ---------------------------------------------------------------- Emergency
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageList(
      children: [
        const SectionHead(
          'Help',
          'Emergency contacts',
          intro: 'In an emergency, call one of these numbers or tell the nearest park staff member.',
        ),
        for (final c in store.list('contacts'))
          Builder(
            builder: (_) {
              final n = str(c['number']);
              final numeric = RegExp(r'^[0-9 +\-]+$').hasMatch(n);
              final national = ['112', '108', '101', '100'].contains(n);
              return Panel(
                border: national ? K.alert : K.line,
                child: Row(
                  children: [
                    SizedBox(
                      width: Sz.f(78),
                      child: Text(
                        n,
                        style: numeric
                            ? tDisplay(24, color: K.alert)
                            : tBody(
                                9.5,
                                color: K.gold,
                                weight: FontWeight.w700,
                              ),
                      ),
                    ),
                    SizedBox(width: Sz.f(8)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            str(c['name']),
                            style: tBody(12.5, weight: FontWeight.w700),
                          ),
                          if (str(c['note']).isNotEmpty)
                            Text(
                              str(c['note']),
                              style: tBody(9.5, color: K.muted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        const Notice(
          'Never approach a wild animal. If you see an injured animal or a lost visitor, inform park staff immediately.',
        ),
      ],
    );
  }
}
