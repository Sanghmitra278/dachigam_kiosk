// ---------------------------------------------------------------- About

import 'package:flutter/material.dart';

import '../main.dart';
import '../screens/visitor.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import 'info_card.dart';

class SpeciesScreen extends StatelessWidget {
  final String id;

  const SpeciesScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final s = find('species', id);
    if (s == null) return const Center(child: Text('Not found.'));
    final related = store
        .list('species')
        .where((x) => x['group'] == s['group'] && x['id'] != s['id'])
        .take(4)
        .toList();
    final facts = asStrList(s['facts']);
    return PageList(
      children: [
        Stack(
          children: [
            MediaImage(str(s['image']), aspect: 16 / 10, radius: Sz.f(10)),
            if (isIllustration(str(s['image'])))
              Positioned(
                left: Sz.f(6),
                top: Sz.f(6),
                child: const IllustrationTag(),
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(str(s['group']).toUpperCase(), style: tEyebrow()),
            Text(str(s['name']), style: tDisplay(24)),
            Text(
              str(s['sci']),
              style: tBody(10.5, color: K.muted, style: FontStyle.italic),
            ),
          ],
        ),
        Align(alignment: Alignment.centerLeft, child: Pill(str(s['status']))),
        Text(str(s['about']), style: tBody(12, height: 1.55)),
        KV([
          ['Where to see', str(s['where'])],
          ['Conservation status', str(s['status'])],
        ]),
        if (facts.isNotEmpty) ...[
          Text('Quick facts', style: tDisplay(14)),
          for (final f in facts)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: tBody(11, color: K.chinar2)),
                Expanded(child: Text(f, style: tBody(11))),
              ],
            ),
        ],
        if (related.isNotEmpty) ...[
          Text('Also see', style: tDisplay(14)),
          Grid2([
            for (final r in related)
              InfoCard(
                image: str(r['image']),
                title: str(r['name']),
                sub: str(r['sci']),
                onTap: () => go(
                  SpeciesScreen(id: str(r['id'])),
                  'species',
                  str(r['id']),
                ),
              ),
          ]),
        ],
      ],
    );
  }
}