// ---------------------------------------------------------------- Search
import 'dart:async';

import 'package:dachigam_kiosk/screens/plant_screen.dart';
import 'package:dachigam_kiosk/screens/visitor.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../store.dart';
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
                () =>
                go(SpeciesScreen(id: str(x['id'])), 'species', str(x['id'])),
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
                () =>
                go(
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
                () =>
                go(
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


  Widget _buildSearchField(String text) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF17372B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF416653),
        ),
      ),
      child: TextField(
        controller: q,
        autofocus: true,
        onChanged: changed,
        style: const TextStyle(
          color: Color(0xFFF1F5EC),
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: 'Animals, plants, places...',
          hintStyle: const TextStyle(
            color: Color(0xFF9BB2A3),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF8BE3B7),
            size: 25,
          ),
          suffixIcon: text.isEmpty
              ? null
              : IconButton(
            onPressed: () {
              q.clear();
              setState(() {});
            },
            icon: const Icon(
              Icons.close_rounded,
              color: Color(0xFFB6C8BD),
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 19,
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChips() {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: [
        for (final suggestion in suggestions)
          ActionChip(
            avatar: const Icon(
              Icons.north_east_rounded,
              size: 14,
              color: Color(0xFF9DE8C0),
            ),
            label: Text(suggestion),
            onPressed: () {
              q.text = suggestion;
              q.selection = TextSelection.collapsed(
                offset: q.text.length,
              );
              changed(suggestion);
            },
            backgroundColor: const Color(0xFF17372B),
            side: const BorderSide(color: Color(0xFF365B47)),
            labelStyle: const TextStyle(
              color: Color(0xFFE4EEE5),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 7,
            ),
          ),
      ],
    );
  }

  Widget _buildResultRow(_SearchResult result, String category) {
    final icon = switch (category) {
      'Wildlife' => Icons.pets_rounded,
      'Flora' => Icons.eco_rounded,
      'Places' => Icons.landscape_rounded,
      'Map' => Icons.map_rounded,
      'Gallery' => Icons.photo_library_rounded,
      'Emergency' => Icons.emergency_rounded,
      _ => Icons.menu_book_rounded,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Material(
        color: const Color(0xFF142F25),
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
            result.open();
          },
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF234A37),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    icon,
                    color: const Color(0xFF9DE8C0),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFF0F3EA),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (result.sub.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          result.sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFA2B6A8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF8BE3B7),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = q.text.trim();
    final res = text.length >= 2
        ? results(text)
        : <String, List<_SearchResult>>{};

    return PageList(
      children: [
        const SizedBox(height: 8),

        // Header
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF1C4432),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: const Color(0xFF416653),
                ),
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                color: Color(0xFF9DE8C0),
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore & Search',
                    style: TextStyle(
                      color: Color(0xFFF0F3EA),
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Discover Dachigam National Park',
                    style: TextStyle(
                      color: Color(0xFFA2B6A8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Search input
        _buildSearchField(text),

        const SizedBox(height: 22),

        if (text.isEmpty) ...[
          const Text(
            'QUICK SEARCH',
            style: TextStyle(
              color: Color(0xFFA2B6A8),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _buildSuggestionChips(),
          const SizedBox(height: 26),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1C4432),
                  Color(0xFF11291F),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF365B47),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.explore_rounded,
                  color: Color(0xFF9DE8C0),
                  size: 28,
                ),
                SizedBox(height: 14),
                Text(
                  'Your park guide',
                  style: TextStyle(
                    color: Color(0xFFF0F3EA),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Find wildlife species, native plants, '
                      'park attractions, visitor guidelines and maps.',
                  style: TextStyle(
                    color: Color(0xFFB3C6B8),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],

        if (text.length >= 2 && res.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 32,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF142F25),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF365B47),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  color: Color(0xFF8CA99A),
                  size: 42,
                ),
                const SizedBox(height: 12),
                const Text(
                  'No results found',
                  style: TextStyle(
                    color: Color(0xFFF0F3EA),
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Try a different keyword for "$text".',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFA2B6A8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

        for (final entry in res.entries) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: 12,
              bottom: 13,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    entry.key.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF9DE8C0),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C4432),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${entry.value.length} found',
                    style: const TextStyle(
                      color: Color(0xFFB7D9C3),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final result in entry.value.take(6))
            _buildResultRow(result, entry.key),
        ],

        const SizedBox(height: 20),
      ],
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final text = q.text.trim();
  //   final res = text.length >= 2
  //       ? results(text)
  //       : <String, List<_SearchResult>>{};
  //   return PageList(
  //     children: [
  //       const SectionHead('Search', 'Find anything'),
  //       TextField(
  //         controller: q,
  //         autofocus: true,
  //         onChanged: changed,
  //         style: tBody(13),
  //         decoration: InputDecoration(
  //           hintText: 'Search animals, plants, places, rules…',
  //           prefixIcon: const Icon(Icons.search, color: K.muted),
  //           suffixIcon: text.isEmpty
  //               ? null
  //               : IconButton(
  //             icon: const Icon(Icons.close),
  //             onPressed: () => setState(q.clear),
  //           ),
  //         ),
  //       ),
  //       if (text.isEmpty)
  //         ChipRow([
  //           for (final s in suggestions)
  //             ChipBtn(
  //               s,
  //               onTap: () {
  //                 q.text = s;
  //                 store.track('search', 'search', '', s.toLowerCase());
  //                 setState(() {});
  //               },
  //             ),
  //         ]),
  //       if (text.length >= 2 && res.isEmpty)
  //         Panel(
  //           child: Text(
  //             'Nothing found for "$text". Try another word.',
  //             style: tBody(11, color: K.muted),
  //           ),
  //         ),
  //       for (final e in res.entries) ...[
  //         Text(e.key.toUpperCase(), style: tEyebrow()),
  //         for (final r in e.value.take(6))
  //           ListRow(
  //             title: r.title,
  //             sub: r.sub,
  //             onTap: () {
  //               FocusManager.instance.primaryFocus?.unfocus();
  //               r.open();
  //             },
  //           ),
  //       ],
  //     ],
  //   );
  // }
}