// ---------------------------------------------------------------- Search
import 'dart:async';

import 'package:dachigam_kiosk/screens/plant_screen.dart';
import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:flutter/material.dart';

import '../main.dart';
import '../store.dart';
import '../theme.dart';
import '../ui.dart';
import '../widgets/species.dart';
import 'attractions_screen.dart';
import 'map_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchResult {
  final String title, sub;
  final VoidCallback open;

  _SearchResult(this.title, this.sub, this.open);
}

class _SearchScreenState extends State<SearchScreen> {
  final q = TextEditingController();
  Timer? _log;
  static const suggestions = [
    'Hangul',
    'Bear',
    'Chinar',
    'Permit',
    'Hokersar',
    'Marsar',
  ];

  @override
  void dispose() {
    q.dispose();
    _log?.cancel();
    super.dispose();
  }

  void changed(String v) {
    setState(() {});
    _log?.cancel();
    _log = Timer(const Duration(milliseconds: 1500), () {
      final t = v.trim().toLowerCase();
      if (t.length >= 3) store.track('search', 'search', '', t);
    });
  }

  Map<String, List<_SearchResult>> results(String raw) {
    final s = raw.trim().toLowerCase();
    bool m(List<dynamic> fields) =>
        fields.any((f) => str(f).toLowerCase().contains(s));
    final out = <String, List<_SearchResult>>{};
    void add(String group, _SearchResult r) => (out[group] ??= []).add(r);
    for (final x in store.list('species')) {
      if (m([x['name'], x['sci'], x['about'], x['where'], x['group']])) {
        add(
          'Wildlife',
          _SearchResult(
            str(x['name']),
            str(x['sci']),
                () => go(SpeciesScreen(id: str(x['id'])), 'species', str(x['id'])),
          ),
        );
      }
    }
    for (final x in store.list('flora')) {
      if (m([x['name'], x['sci'], x['about'], x['uses']])) {
        add(
          'Flora',
          _SearchResult(
            str(x['name']),
            str(x['sci']),
                () => go(PlantScreen(id: str(x['id'])), 'plant', str(x['id'])),
          ),
        );
      }
    }
    for (final x in store.list('attractions')) {
      if (m([x['name'], x['about'], x['reach']])) {
        add(
          'Places',
          _SearchResult(
            str(x['name']),
            str(x['reach']),
                () => go(
              AttractionScreen(id: str(x['id'])),
              'attraction',
              str(x['id']),
            ),
          ),
        );
      }
    }
    for (final x in asMapList(asMap(store.c['maps'])['pins'])) {
      if (m([x['name'], x['about'], x['kind']])) {
        add(
          'Map',
          _SearchResult(
            str(x['name']),
            str(x['kind']),
                () => go(
              MapScreen(
                view: str(x['group']) == 'Park' ? 'park' : 'wetlands',
                pin: str(x['id']),
              ),
              'maps',
              str(x['id']),
            ),
          ),
        );
      }
    }
    for (final g in asStrList(store.c['guidelines'])) {
      if (m([g])) {
        add(
          'Visitor guide',
          _SearchResult(
            g,
            'Guideline',
                () => go(const GuideScreen(tab: 'guidelines'), 'guide'),
          ),
        );
      }
    }
    for (final g in asStrList(store.c['rules'])) {
      if (m([g])) {
        add(
          'Visitor guide',
          _SearchResult(
            g,
            'Rule',
                () => go(const GuideScreen(tab: 'rules'), 'guide'),
          ),
        );
      }
    }
    for (final f in store.list('faqs')) {
      if (m([f['q'], f['a']])) {
        add(
          'Visitor guide',
          _SearchResult(
            str(f['q']),
            'FAQ',
                () => go(const GuideScreen(tab: 'faqs'), 'guide'),
          ),
        );
      }
    }
    for (final p in store.list('photos')) {
      if (m([p['title']])) {
        add(
          'Gallery',
          _SearchResult(
            str(p['title']),
            'Photo',
                () => go(const GalleryScreen(), 'gallery'),
          ),
        );
      }
    }
    for (final c in store.list('contacts')) {
      if (m([c['name'], c['note']])) {
        add(
          'Emergency',
          _SearchResult(
            str(c['name']),
            str(c['number']),
                () => go(const EmergencyScreen(), 'emergency'),
          ),
        );
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final text = q.text.trim();
    final res = text.length >= 2
        ? results(text)
        : <String, List<_SearchResult>>{};
    return PageList(
      children: [
        const SectionHead('Search', 'Find anything'),
        TextField(
          controller: q,
          autofocus: true,
          onChanged: changed,
          style: tBody(13),
          decoration: InputDecoration(
            hintText: 'Search animals, plants, places, rules…',
            prefixIcon: const Icon(Icons.search, color: K.muted),
            suffixIcon: text.isEmpty
                ? null
                : IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(q.clear),
            ),
          ),
        ),
        if (text.isEmpty)
          ChipRow([
            for (final s in suggestions)
              ChipBtn(
                s,
                onTap: () {
                  q.text = s;
                  store.track('search', 'search', '', s.toLowerCase());
                  setState(() {});
                },
              ),
          ]),
        if (text.length >= 2 && res.isEmpty)
          Panel(
            child: Text(
              'Nothing found for "$text". Try another word.',
              style: tBody(11, color: K.muted),
            ),
          ),
        for (final e in res.entries) ...[
          Text(e.key.toUpperCase(), style: tEyebrow()),
          for (final r in e.value.take(6))
            ListRow(
              title: r.title,
              sub: r.sub,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
                r.open();
              },
            ),
        ],
      ],
    );
  }
}