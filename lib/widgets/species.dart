
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../screens/visitor.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';

class SpeciesScreen extends StatefulWidget {
  final String id;

  const SpeciesScreen({super.key, required this.id});

  @override
  State<SpeciesScreen> createState() => _SpeciesScreenState();
}

class _SpeciesScreenState extends State<SpeciesScreen> {
  bool _saved = false;

  static const _bg = Color(0xFF0A1B13);
  static const _panel = Color(0xFF142F25);
  static const _border = Color(0xFF426D55);
  static const _cream = Color(0xFFF3F0E6);
  static const _muted = Color(0xFFB5C5B7);
  static const _mint = Color(0xFF91E9B8);
  static const _gold = Color(0xFFF1A33D);

  @override
  Widget build(BuildContext context) {
    final s = find('species', widget.id);

    if (s == null) {
      return const Center(child: Text('Species not found.'));
    }

    final id = str(s['id']);
    final name = str(s['name']);
    final image = str(s['image']);
    final sci = str(s['sci']);
    final group = str(s['group']);

    final status = str(s['status']);
    final about = str(s['about']);
    final where = str(s['where']);
    final facts = asStrList(s['facts']);

    final related = store.list('species').where((x) {
      return x['group'] == s['group'] && x['id'] != s['id'];
    }).take(8).toList();

    return PageList(
      children: [
        // HERO IMAGE
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _border, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.20),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(21),
                child: MediaImage(
                  image,
                  aspect: 1.28,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Text(
                  '1/1',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            if (isIllustration(image))
              const Positioned(
                top: 12,
                left: 12,
                child: IllustrationTag(),
              ),
          ],
        ),

        // SPECIES TITLE AND ACTIONS
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: _gold),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          group.toLowerCase() == 'bird'
                              ? Icons.flutter_dash_rounded
                              : Icons.pets_rounded,
                          color: _gold,
                          size: 15,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          group.toUpperCase(),
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: tDisplay(28, color: _cream).copyWith(
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    sci,
                    style: tBody(
                      14,
                      color: _muted,
                      style: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                _roundAction(
                  icon: _saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  onTap: () {
                    setState(() => _saved = !_saved);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _saved
                              ? '$name saved for this visit.'
                              : '$name removed from saved items.',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 5),
                Text(
                  'Save',
                  style: tBody(10, color: _cream),
                ),
                const SizedBox(height: 12),
                _roundAction(
                  icon: Icons.share_outlined,
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(text: '$name — $sci\n$status'),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Species details copied to clipboard.'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 5),
                Text(
                  'Share',
                  style: tBody(10, color: _cream),
                ),
              ],
            ),
          ],
        ),

        // CONSERVATION STATUS
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF10281C),
              border: Border.all(color: _mint, width: 1.2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.eco_rounded,
                  color: _mint,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: _cream,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // DESCRIPTION
        Text(
          about,
          style: tBody(14, color: _cream, height: 1.65),
        ),

        // HABITAT AND CONSERVATION INFORMATION
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF18392B),
                Color(0xFF10271D),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _border, width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _detailInfo(
                  icon: Icons.location_on_rounded,
                  title: 'Where to see',
                  value: where,
                  color: _gold,
                ),
              ),
              Container(
                width: 1,
                height: 88,
                margin: const EdgeInsets.symmetric(horizontal: 13),
                color: _border,
              ),
              Expanded(
                child: _detailInfo(
                  icon: Icons.shield_rounded,
                  title: 'Conservation status',
                  value: status,
                  color: _mint,
                ),
              ),
            ],
          ),
        ),

        // QUICK FACTS
        Row(
          children: [
            const Icon(
              Icons.article_outlined,
              color: _gold,
              size: 23,
            ),
            const SizedBox(width: 10),
            Text(
              'Quick facts',
              style: tDisplay(19, color: _cream).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        if (facts.isEmpty)
          Text(
            'No quick facts available.',
            style: tBody(12, color: _muted),
          )
        else
          for (var i = 0; i < facts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF18392B),
                      border: Border.all(color: _border),
                    ),
                    child: Icon(
                      _factIcon(i),
                      color: _mint,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      facts[i],
                      style: tBody(13, color: _cream, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

        // RELATED SPECIES
        if (related.isNotEmpty) ...[
          Row(
            children: [
              const Icon(
                Icons.biotech,
                color: _gold,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Also see',
                  style: tDisplay(19, color: _cream).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${related.length} species',
                style: tBody(10, color: _gold),
              ),
            ],
          ),
          SizedBox(
            height: 142,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: related.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final r = related[index];

                return SizedBox(
                  width: 145,
                  child: Material(
                    color: _panel,
                    borderRadius: BorderRadius.circular(15),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => go(
                        SpeciesScreen(id: str(r['id'])),
                        'species',
                        str(r['id']),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: MediaImage(
                              str(r['image']),
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(9),
                            child: Text(
                              str(r['name']),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tBody(
                                11,
                                color: _cream,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],

        const SizedBox(height: 10),
      ],
    );
  }

  Widget _roundAction({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFF10271D),
      shape: CircleBorder(
        side: BorderSide(color: _mint.withValues(alpha: 0.75)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: _cream,
            size: 23,
          ),
        ),
      ),
    );
  }

  Widget _detailInfo({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.10),
            border: Border.all(color: color.withValues(alpha: 0.7)),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 11),
        Text(
          title,
          style: tBody(11, color: _muted),
        ),
        const SizedBox(height: 5),
        Text(
          value.isEmpty ? 'Not specified' : value,
          style: tBody(12, color: _cream, height: 1.45),
        ),
      ],
    );
  }

  IconData _factIcon(int index) {
    const icons = [
      Icons.ac_unit_rounded,
      Icons.groups_rounded,
      Icons.forest_rounded,
      Icons.visibility_rounded,
      Icons.pets_rounded,
    ];

    return icons[index % icons.length];
  }
}
