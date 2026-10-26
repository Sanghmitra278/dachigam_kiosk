import 'package:flutter/material.dart';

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
        const SectionHead(
          'WILDLIFE DATABASE',
          'Wildlife of Dachigam',
          intro: 'Discover the animals and birds that inhabit this remarkable Himalayan landscape.',
        ),
        SizedBox(height: Sz.f(8)),
        Wrap(
          spacing: Sz.f(8),
          runSpacing: Sz.f(8),
          children: [
            _FilterChip(label: 'All species', selected: filter == 'All', onTap: () => setState(() => filter = 'All')),
            _FilterChip(label: 'Mammals', selected: filter == 'Mammal', onTap: () => setState(() => filter = 'Mammal')),
            _FilterChip(label: 'Birds', selected: filter == 'Bird', onTap: () => setState(() => filter = 'Bird')),
          ],
        ),
        SizedBox(height: Sz.f(14)),
        Row(
          children: [
            Text(filter == 'All' ? 'Explore species' : '$filter species', style: tDisplay(15)),
            const Spacer(),
            Text('${list.length} species', style: tBody(10, color: K.muted)),
          ],
        ),
        SizedBox(height: Sz.f(10)),
        _ResponsiveSpeciesGrid(
          children: [
            for (final s in list)
              InfoCard(
                image: str(s['image']),
                title: str(s['name']),
                sub: str(s['sci']),
                status: str(s['status']),
                heroTag: 'species-${str(s['id'])}',
                onTap: () => go(SpeciesScreen(id: str(s['id'])), 'species', str(s['id'])),
              ),
          ],
        ),
        SizedBox(height: Sz.f(12)),
        sampleNotice(),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: K.ink1,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? K.muted : K.line,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Sz.f(14),
            vertical: Sz.f(9),
          ),
          child: Text(
            label,
            style: tBody(
              11,
              color: selected ? Colors.white : K.muted,
            ),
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
        final columns = width >= 1500 ? 4 : width >= 1000 ? 3 : 2;
        return GridView.count(
          crossAxisCount: columns,
          crossAxisSpacing: Sz.f(12),
          mainAxisSpacing: Sz.f(12),
          childAspectRatio: width >= 1500 ? 0.88 : 0.82,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: children,
        );
      },
    );
  }
}
