import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'info_card.dart';
import '../widgets/species.dart';

class WildlifeScreen extends StatefulWidget {
  const WildlifeScreen({super.key});

  @override
  State<WildlifeScreen> createState() => _WildlifeScreenState();
}

class _WildlifeScreenState extends State<WildlifeScreen> {
  String filter = 'All';

  static const _forest = Color(0xFF0A1B13);
  static const _panel = Color(0xFF10271C);
  static const _panelBorder = Color(0xFF2D4B3A);
  static const _cream = Color(0xFFF3F0E6);
  static const _soft = Color(0xFFB5C5B7);
  static const _leaf = Color(0xFFB9D4B7);
  static const _orange = Color(0xFFE98A3A);

  /// Uses the dedicated local wildlife image when a species name matches.
  /// Keep the fallback so existing data images still work for other species.


  String _speciesImage(Map<String, dynamic> species) {
    final id = str(species['id']).toLowerCase().trim();
    final name = str(species['name']).toLowerCase().trim();

    const basePath = 'assets/content/wildlife/';

    // Match exact species IDs first.
    const imagesById = <String, String>{
      'hangul': 'hangul_kashmir_stag.jpg',
      'black-bear': 'asiatic_black_bear.jpg',
      'brown-bear': 'himalayan_brown_bear.jpg',
      'leopard': 'common_leopard.jpg',
      'musk-deer': 'musk_deer.jpg',
      'serow': 'serow.png',
      'marten': 'marten.png',
      'marmot': 'marmot.png',
      'monal': 'monal.jpg',
      'koklass': 'koklass_pheasant.jpg',
      'kashmir-flycatcher': 'kashmir_flycatcher.jpg',
      'lammergeier': 'lammergeier.jpg',
      'golden-oriole': 'golden_oriole.jpg',
      'pintail': 'pintail.jpg',
      'mallard': 'mallard.jpg',
      'greylag': 'greylag.jpg',
    };

    final imageFile = imagesById[id];
    if (imageFile != null) {
      return '$basePath$imageFile';
    }

    // Fallback to the species name if its ID is unknown.
    const imagesByName = <String, String>{
      'hangul': 'hangul_kashmir_stag.jpg',
      'kashmir stag': 'hangul_kashmir_stag.jpg',
      'asiatic black bear': 'asiatic_black_bear.jpg',
      'himalayan brown bear': 'himalayan_brown_bear.jpg',
      'common leopard': 'common_leopard.jpg',
      'kashmir musk deer': 'musk_deer.jpg',
      'himalayan serow': 'serow.jpg',
      'yellow-throated marten': 'marten.jpg',
      'long-tailed marmot': 'marmot.jpg',
      'himalayan monal': 'monal.jpg',
      'koklass pheasant': 'koklass_pheasant.jpg',
      'kashmir flycatcher': 'kashmir_flycatcher.jpg',
      'bearded vulture': 'lammergeier.jpg',
      'lammergeier': 'lammergeier.jpg',
      'golden oriole': 'golden_oriole.jpg',
      'northern pintail': 'pintail.jpg',
      'mallard': 'mallard.jpg',
      'greylag goose': 'greylag.jpg',
    };

    for (final entry in imagesByName.entries) {
      if (name == entry.key) {
        return '$basePath${entry.value}';
      }
    }

    // Preserve an existing filename, but keep it inside the wildlife folder.
    final existing = str(species['image']).trim().replaceAll(r'\', '/');
    if (existing.isNotEmpty) {
      final filename = existing.split('/').last;
      return '$basePath$filename';
    }

    return '${basePath}hangul_kashmir_stag.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final list = store.list('species').where((s) {
      final group = str(s['group']).toLowerCase();
      if (filter == 'All') return true;
      if (filter == 'Mammal') return group == 'mammal' || group == 'mammals';
      if (filter == 'Bird') return group == 'bird' || group == 'birds';
      return group == filter.toLowerCase();
    }).toList();

    return PageList(
      children: [
        _introHeader(list.length),
        SizedBox(height: Sz.f(16)),
        _filterRow(),
        SizedBox(height: Sz.f(20)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filter == 'All' ? 'Explore species' : '$filter species',
                    style: tDisplay(18, color: _cream).copyWith(height: 1.1),
                  ),
                  SizedBox(height: Sz.f(4)),
                  Text(
                    'Discover the wildlife of the Himalayas',
                    style: tBody(10, color: _soft),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sz.f(10),
                vertical: Sz.f(6),
              ),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _panelBorder),
              ),
              child: Text(
                '${list.length} species',
                style: tBody(9, color: _leaf, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
        SizedBox(height: Sz.f(12)),
        _ResponsiveSpeciesGrid(
          children: [
            for (final s in list)
              InfoCard(
                image: _speciesImage(s),
                title: str(s['name']),
                sub: str(s['sci']),
                status: str(s['status']),
                heroTag: 'species-${str(s['id'])}',
                onTap: () => go(
                  SpeciesScreen(id: str(s['id'])),
                  'species',
                  str(s['id']),
                ),
              ),
          ],
        ),
        SizedBox(height: Sz.f(14)),
        sampleNotice(),
      ],
    );
  }

  Widget _introHeader(int count) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Sz.f(18)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF183A29), Color(0xFF10251A), Color(0xFF0D1E15)],
        ),
        borderRadius: BorderRadius.circular(Sz.f(18)),
        border: Border.all(color: const Color(0xFF345B42)),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -Sz.f(7),
            top: -Sz.f(12),
            child: Icon(
              Icons.forest_rounded,
              size: Sz.f(94),
              color: Colors.white.withValues(alpha: 0.045),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sz.f(9),
                      vertical: Sz.f(5),
                    ),
                    decoration: BoxDecoration(
                      color: _leaf.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _leaf.withValues(alpha: 0.24)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.eco_outlined, color: _leaf, size: Sz.f(12)),
                        SizedBox(width: Sz.f(5)),
                        Text(
                          'WILDLIFE DATABASE',
                          style: tBody(
                            8,
                            color: _leaf,
                            weight: FontWeight.w800,
                          ).copyWith(letterSpacing: 1.1),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.pets_outlined, color: _orange, size: Sz.f(20)),
                ],
              ),
              SizedBox(height: Sz.f(12)),
              Text(
                'Wildlife of Dachigam',
                style: tDisplay(
                  23,
                  color: _cream,
                ).copyWith(height: 1.08, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: Sz.f(7)),
              Text(
                'Meet the animals and birds that call this remarkable '
                'Himalayan landscape home.',
                style: tBody(11, color: _soft).copyWith(height: 1.5),
              ),
              SizedBox(height: Sz.f(14)),
              Row(
                children: [
                  _miniStat(Icons.forest_outlined, 'Himalayan habitat'),
                  SizedBox(width: Sz.f(12)),
                  _miniStat(Icons.visibility_outlined, '$count listed'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: _orange, size: Sz.f(13)),
        SizedBox(width: Sz.f(5)),
        Text(label, style: tBody(9, color: _cream)),
      ],
    );
  }

  Widget _filterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'All species',
            icon: Icons.grid_view_rounded,
            selected: filter == 'All',
            onTap: () => setState(() => filter = 'All'),
          ),
          SizedBox(width: Sz.f(8)),
          _FilterChip(
            label: 'Mammals',
            icon: Icons.pets_outlined,
            selected: filter == 'Mammal',
            onTap: () => setState(() => filter = 'Mammal'),
          ),
          SizedBox(width: Sz.f(8)),
          _FilterChip(
            label: 'Birds',
            icon: Icons.flutter_dash_rounded,
            selected: filter == 'Bird',
            onTap: () => setState(() => filter = 'Bird'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  static const _panel = Color(0xFF10271C);
  static const _border = Color(0xFF2D4B3A);
  static const _cream = Color(0xFFF3F0E6);
  static const _soft = Color(0xFFB5C5B7);
  static const _orange = Color(0xFFE98A3A);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _orange : _panel,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? _orange : _border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sz.f(12),
            vertical: Sz.f(9),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: Sz.f(13),
                color: selected ? const Color(0xFF1A2118) : _soft,
              ),
              SizedBox(width: Sz.f(6)),
              Text(
                label,
                style: tBody(
                  12,
                  color: selected ? const Color(0xFF1A2118) : _cream,
                  weight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponsiveSpeciesGrid extends StatelessWidget {
  final List<Widget> children;

  const _ResponsiveSpeciesGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1500
            ? 4
            : width >= 1000
            ? 3
            : 2;

        return GridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: Sz.f(12),
          mainAxisSpacing: Sz.f(12),
          // Keep cards tall enough for names, scientific names and status labels.
          childAspectRatio: width >= 1500
              ? 0.88
              : width >= 600
              ? 0.76
              : 0.78,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: children,
        );
      },
    );
  }
}
