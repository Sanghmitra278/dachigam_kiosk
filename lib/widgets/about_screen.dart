import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.onBack, this.onExplore, this.onSearch});

  final VoidCallback? onBack;
  final VoidCallback? onExplore;
  final VoidCallback? onSearch;

  static const Color forest = Color(0xFF08271D);
  static const Color forestCard = Color(0xFF10372A);
  static const Color mint = Color(0xFF86E9BD);
  static const Color muted = Color(0xFFA5B8AC);
  static const Color gold = Color(0xFFF0B56C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: forest,
      body: Stack(
        children: [
          // Scrollable content stays behind the floating navigation.
          Positioned.fill(
            child: CustomScrollView(
              slivers: [
              //  SliverToBoxAdapter(child: _appHeader()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 125),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const Text(
                        'ABOUT',
                        style: TextStyle(
                          color: gold,
                          fontSize: 12,
                          letterSpacing: 2.2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Dachigam National Park',
                        style: TextStyle(
                          color: Color(0xFFF4F1E8),
                          fontSize: 29,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Home of the Hangul, the Kashmir stag',
                        style: TextStyle(
                          color: muted,
                          fontSize: 16,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Replace with your actual iris image asset.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: AspectRatio(
                          aspectRatio: 1.7,
                          child: Image.asset(
                            'assets/content/media/art/iris.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: forestCard,
                              child: Center(
                                child: Hero(
                                  tag: 'dachigam-hero',
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(19),
                                    child: Image.asset(
                                      'assets/images/flora.jpg',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      const _Paragraph(
                        'Dachigam National Park lies about 22 km from '
                        'Srinagar on the slopes of the Zabarwan range. '
                        'Its forests, grasslands and alpine meadows are '
                        'the last stronghold of the Hangul, the Kashmir stag.',
                      ),
                      const SizedBox(height: 20),
                      const _Paragraph(
                        'The park is commonly divided into Lower Dachigam, '
                        'the forested western part near Harwan where Hangul '
                        'spend the winter, and Upper Dachigam, the high '
                        'meadows and ridges to the east that rise to Marsar Lake.',
                      ),
                      const SizedBox(height: 20),
                      const _Paragraph(
                        'The area was protected as a royal game reserve '
                        'from the early twentieth century and was declared '
                        'a national park in 1981. The Dagwan river runs '
                        'through its length.',
                      ),
                      const SizedBox(height: 22),

                      _factsCard(),
                    ]),
                  ),
                ),
              ],
            ),
          ),

          // Compact floating navigation, positioned above system UI.
        ],
      ),
    );
  }

  Widget _appHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF214B3B))),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: forestCard,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF315A47)),
            ),
            child: const Icon(Icons.nature, size: 31, color: gold),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dachigam National Park',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFF4F1E8),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '● VISITOR EXPERIENCE  •  WILDLIFE & HERITAGE',
                  maxLines: 2,
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    height: 1.5,
                    letterSpacing: .5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _factsCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: forestCard.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF3E7659), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.forest_rounded, color: mint, size: 24),
              SizedBox(width: 10),
              Text(
                'KEY FACTS',
                style: TextStyle(
                  color: mint,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF39654D)),
          const SizedBox(height: 6),
          _factRow(Icons.terrain, 'Area', 'About 141 km²'),
          _factRow(Icons.landscape_outlined, 'Altitude', 'About 1,600–4,200 m'),
          _factRow(Icons.water, 'River', 'Dagwan'),
        ],
      ),
    );
  }

  Widget _factRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: const Color(0xFF477B5D)),
            ),
            child: Icon(icon, color: mint, size: 19),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 76,
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ),
          Container(width: 1, height: 25, color: const Color(0xFF39654D)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFFF4F1E8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dockItem(
    IconData icon,
    String label, {
    required bool selected,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: selected ? mint : Colors.white.withValues(alpha: .06),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? mint : Colors.white.withValues(alpha: .15),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: mint.withValues(alpha: .24),
                        blurRadius: 13,
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              color: selected ? forest : const Color(0xFFE3EEE7),
              size: 22,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: selected ? mint : const Color(0xFFE3EEE7),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: selected ? 22 : 0,
            height: 2,
            decoration: BoxDecoration(
              color: mint,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFE2E8E0),
        fontSize: 15.5,
        height: 1.62,
        letterSpacing: .1,
      ),
    );
  }
}
