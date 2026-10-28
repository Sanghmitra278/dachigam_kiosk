import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// The one shared app state. Created in main() before runApp.
late Store store;

const String appVersion = '2.0.0';
const String defaultPin = '1234';

Map<String, dynamic> asMap(dynamic v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

List<Map<String, dynamic>> asMapList(dynamic v) =>
    v is List ? v.map((e) => asMap(e)).toList() : <Map<String, dynamic>>[];

List<String> asStrList(dynamic v) =>
    v is List ? v.map((e) => '$e').toList() : <String>[];

String str(dynamic v) => v == null ? '' : '$v';

num asNum(dynamic v, [num d = 0]) => v is num ? v : (num.tryParse('$v') ?? d);

String hashPin(String p) {
  var h = 2166136261;
  for (final c in 'dk-salt:$p'.codeUnits) {
    h ^= c;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h.toRadixString(16);
}

String uid(String prefix) =>
    '$prefix${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${math.Random().nextInt(1 << 20).toRadixString(36)}';

String dayKey(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Where a media file lives: an app file (uploaded / imported) or a bundled asset.
class MediaRef {
  final String? file;
  final String? asset;

  const MediaRef({this.file, this.asset});
}

class Store extends ChangeNotifier {
  late Directory docs;
  late Map<String, dynamic>
  base; // content from the imported package or the bundled assets
  late Map<String, dynamic> c; // live content (admin edits included)
  String? importedDir; // docs/content when a content package was imported
  String? contentError;
  Map<String, dynamic> settings = {};
  List<dynamic> feedback = [];
  Map<String, dynamic> analytics = {'sessions': [], 'events': []};

  bool adminOpen = false;
  bool videoPlaying = false;
  int lastActivity = DateTime.now().millisecondsSinceEpoch;
  Map<String, dynamic>? session;

  // ---------- loading ----------
  Future<void> init() async {
    docs = await getApplicationDocumentsDirectory();
    await Directory('${docs.path}/media').create(recursive: true);
    await _loadContent();
    settings = asMap(await _readJson('settings.json'));
    final f = await _readJson('feedback.json');
    feedback = f is List ? f : [];
    final a = await _readJson('analytics.json');
    if (a is Map) analytics = a.cast<String, dynamic>();
    analytics['sessions'] ??= [];
    analytics['events'] ??= [];
  }

  Future<void> _loadContent() async {
    contentError = null;
    importedDir = null;
    Map<String, dynamic>? imported;
    final imp = File('${docs.path}/content/content.json');
    if (imp.existsSync()) {
      try {
        imported = asMap(jsonDecode(await imp.readAsString()));
        importedDir = '${docs.path}/content';
      } catch (e) {
        contentError =
            'The imported content.json has an error ($e). Showing the built-in content.';
      }
    }
    base =
        imported ??
        asMap(
          jsonDecode(
            await rootBundle.loadString('assets/content/content.json'),
          ),
        );
    final ov = await _readJson('content_override.json');
    if (ov is Map &&
        ov['data'] is Map &&
        asNum(ov['baseVersion']) >= asNum(base['version'])) {
      c = asMap(ov['data']);
    } else {
      c = _clone(base);
    }
  }

  Map<String, dynamic> _clone(Map<String, dynamic> m) =>
      asMap(jsonDecode(jsonEncode(m)));

  Future<dynamic> _readJson(String name) async {
    try {
      final f = File('${docs.path}/$name');
      if (!f.existsSync()) return null;
      return jsonDecode(await f.readAsString());
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeJson(String name, Object data) async {
    try {
      await File('${docs.path}/$name').writeAsString(jsonEncode(data));
    } catch (e) {
      debugPrint('save failed $name: $e');
    }
  }

  // ---------- content ----------
  Map<String, dynamic> get meta => asMap(c['meta']);

  Map<String, dynamic> get park => asMap(c['park']);

  List<Map<String, dynamic>> list(String key) => asMapList(c[key]);

  int get idleSeconds => asNum(
    settings['idleSeconds'] ?? asMap(c['settings'])['idleSeconds'],
    60,
  ).toInt();

  int get slideSeconds => asNum(
    settings['slideSeconds'] ?? asMap(c['settings'])['slideSeconds'],
    7,
  ).toInt();

  dynamic getPath(String path) {
    dynamic o = c;
    for (final k in path.split('.')) {
      if (o is Map) {
        o = o[k];
      } else {
        return null;
      }
    }
    return o;
  }

  void setPath(String path, dynamic value) {
    final ks = path.split('.');
    Map o = c;
    for (final k in ks.sublist(0, ks.length - 1)) {
      o[k] ??= <String, dynamic>{};
      o = o[k] as Map;
    }
    o[ks.last] = value;
  }

  Future<void> saveContent() async {
    await _writeJson('content_override.json', {
      'baseVersion': base['version'] ?? 0,
      'saved': DateTime.now().millisecondsSinceEpoch,
      'data': c,
    });
    notifyListeners();
  }

  Future<void> resetContent() async {
    final f = File('${docs.path}/content_override.json');
    if (f.existsSync()) await f.delete();
    c = _clone(base);
    notifyListeners();
  }

  bool get hasOverride =>
      File('${docs.path}/content_override.json').existsSync();

  // ---------- media ----------
  // MediaRef mediaRef(String? src) {
  //   final s = src ?? '';
  //   if (s.startsWith('local:')) {
  //     return MediaRef(file: '${docs.path}/${s.substring(6)}');
  //   }
  //   if (importedDir != null) {
  //     final f = File('$importedDir/$s');
  //     if (f.existsSync()) return MediaRef(file: f.path);
  //   }
  //   return MediaRef(asset: 'assets/content/$s');
  // }

  MediaRef mediaRef(String? src) {
    final s = (src ?? '').replaceAll(r'\', '/').trim();

    if (s.isEmpty) {
      return const MediaRef(
        asset: 'assets/content/wildlife/hangul_kashmir_stag.jpg',
      );
    }

    if (s.startsWith('local:')) {
      return MediaRef(file: '${docs.path}/${s.substring(6)}');
    }

    // Full Flutter asset paths must not get the prefix added again.
    if (s.startsWith('assets/')) {
      return MediaRef(asset: s);
    }

    // Preserve imported media support.
    if (importedDir != null) {
      final f = File('$importedDir/$s');
      if (f.existsSync()) {
        return MediaRef(file: f.path);
      }
    }

    // Existing relative paths resolve under assets/content/.
    return MediaRef(asset: 'assets/content/$s');
  }

  ImageProvider image(String? src) {
    final r = mediaRef(src);
    return r.file != null
        ? FileImage(File(r.file!)) as ImageProvider
        : AssetImage(r.asset!);
  }

  Future<String> readText(String path) async {
    final r = mediaRef(path);
    if (r.file != null) return File(r.file!).readAsString();
    return rootBundle.loadString(r.asset!);
  }

  List<File> localMedia() {
    final d = Directory('${docs.path}/media');
    if (!d.existsSync()) return [];
    final l = d.listSync().whereType<File>().toList();
    l.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return l;
  }

  /// Copies a picked file into the kiosk's own storage and returns its src value ("local:media/...").
  Future<String> addLocalMedia(String path) async {
    final ext = path.contains('.') ? path.split('.').last.toLowerCase() : 'bin';
    final name = '${uid('m')}.$ext';
    await File(path).copy('${docs.path}/media/$name');
    return 'local:media/$name';
  }

  // ---------- feedback ----------
  Future<void> addFeedback(Map<String, dynamic> f) async {
    feedback.add(f);
    await _writeJson('feedback.json', feedback);
  }

  Future<void> clearFeedback() async {
    feedback = [];
    await _writeJson('feedback.json', feedback);
    notifyListeners();
  }

  // ---------- analytics ----------
  List<dynamic> get sessions => analytics['sessions'] as List;

  List<dynamic> get events => analytics['events'] as List;

  void activity() {
    lastActivity = DateTime.now().millisecondsSinceEpoch;
    if (session == null && !adminOpen) startSession();
    session?['e'] = lastActivity;
  }

  void startSession() {
    final now = DateTime.now().millisecondsSinceEpoch;
    session = {'s': now, 'e': now, 'n': 0};
  }

  void endSession() {
    final s = session;
    if (s != null && asNum(s['n']) > 0) {
      s['e'] = lastActivity;
      sessions.add(s);
      _persistAnalytics();
    }
    session = null;
  }

  void track(String kind, String section, [String id = '', String q = '']) {
    if (adminOpen) return;
    if (session == null) startSession();
    session!['n'] = asNum(session!['n']) + 1;
    events.add({
      't': DateTime.now().millisecondsSinceEpoch,
      'k': kind,
      'sec': section,
      'id': id,
      'q': q,
    });
    _persistAnalytics();
  }

  void _persistAnalytics() {
    if (events.length > 20000) {
      analytics['events'] = events.sublist(events.length - 20000);
    }
    if (sessions.length > 5000) {
      analytics['sessions'] = sessions.sublist(sessions.length - 5000);
    }
    _writeJson('analytics.json', analytics);
  }

  Future<void> clearAnalytics() async {
    analytics = {'sessions': [], 'events': []};
    await _writeJson('analytics.json', analytics);
    notifyListeners();
  }

  void loadDemoAnalytics() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final r = math.Random(7);
    const secs = [
      'wildlife',
      'species',
      'maps',
      'gallery',
      'guide',
      'attractions',
      'flora',
      'emergency',
      'feedback',
    ];
    final sp = list('species');
    for (var d = 13; d >= 0; d--) {
      final n = (18 + r.nextDouble() * 40 - (d == 0 ? 20 : 0)).round();
      for (var i = 0; i < n; i++) {
        final s = now - d * 86400000 - (r.nextDouble() * 8 * 3600000).round();
        sessions.add({
          's': s,
          'e': s + 30000 + (r.nextDouble() * 240000).round(),
          'n': 2 + r.nextInt(9),
          'demo': true,
        });
        for (var k = 0; k < 3; k++) {
          final sec =
              secs[(r.nextDouble() * r.nextDouble() * secs.length).floor()];
          events.add({
            't': s + k * 9000,
            'k': 'view',
            'sec': sec,
            'id': sec == 'species' && sp.isNotEmpty
                ? sp[(r.nextDouble() * r.nextDouble() * sp.length)
                      .floor()]['id']
                : '',
            'q': '',
            'demo': true,
          });
        }
      }
    }
    for (final q in [
      'hangul',
      'bear',
      'permit',
      'timings',
      'marsar',
      'hokersar',
    ]) {
      events.add({
        't': now,
        'k': 'search',
        'sec': 'search',
        'id': '',
        'q': q,
        'demo': true,
      });
    }
    sessions.sort((a, b) => asNum(a['s']).compareTo(asNum(b['s'])));
    _persistAnalytics();
    notifyListeners();
  }

  // ---------- settings ----------
  bool checkPin(String p) =>
      hashPin(p) == (settings['pinHash'] ?? hashPin(defaultPin));

  Future<void> setPin(String p) async {
    settings['pinHash'] = hashPin(p);
    await _writeJson('settings.json', settings);
  }

  Future<void> saveSettings(Map<String, dynamic> s) async {
    settings.addAll(s);
    await _writeJson('settings.json', settings);
    notifyListeners();
  }

  // ---------- backup / import ----------
  Future<Uint8List> buildBackup({required bool withMedia}) async {
    final media = <Map<String, dynamic>>[];
    if (withMedia) {
      for (final f in localMedia()) {
        media.add({
          'name': f.uri.pathSegments.last,
          'data': base64Encode(await f.readAsBytes()),
        });
      }
    }
    final b = {
      'kind': 'dachigam-kiosk-backup',
      'app': appVersion,
      'made': DateTime.now().toIso8601String(),
      'baseVersion': base['version'],
      'content': c,
      'feedback': feedback,
      'analytics': analytics,
      'settings': settings,
      'media': media,
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(b)));
  }

  /// Restores a backup (.json) or imports a content package (.zip). Returns a message for the admin.
  Future<String> importFile(String path) async {
    final bytes = await File(path).readAsBytes();
    if (path.toLowerCase().endsWith('.zip')) {
      final arch = ZipDecoder().decodeBytes(bytes);
      final target = Directory('${docs.path}/content');
      var count = 0;
      for (final f in arch.files) {
        if (!f.isFile) continue;
        final n = f.name.replaceAll('\\', '/');
        final i = n.indexOf('content/');
        if (i < 0) continue;
        final rel = n.substring(i + 'content/'.length);
        if (rel.isEmpty || rel.contains('..')) continue;
        final out = File('${target.path}/$rel');
        await out.parent.create(recursive: true);
        await out.writeAsBytes(f.content as List<int>);
        count++;
      }
      if (count == 0) {
        return 'No content folder found in this zip. It must contain content/content.json.';
      }
      await _loadContent();
      notifyListeners();
      return 'Content package imported ($count files). Content version ${base['version']}.';
    }
    final j = jsonDecode(utf8.decode(bytes));
    if (j is Map && j['kind'] == 'dachigam-kiosk-backup') {
      c = asMap(j['content']);
      feedback = j['feedback'] is List ? j['feedback'] as List : [];
      analytics = asMap(j['analytics']);
      analytics['sessions'] ??= [];
      analytics['events'] ??= [];
      settings = asMap(j['settings']);
      for (final m in asMapList(j['media'])) {
        await File('${docs.path}/media/${m['name']}')
            .writeAsBytes(base64Decode(str(m['data'])));
      }
      await saveContent();
      await _writeJson('feedback.json', feedback);
      await _writeJson('analytics.json', analytics);
      await _writeJson('settings.json', settings);
      notifyListeners();
      return 'Backup restored.';
    }
    if (j is Map && j['meta'] != null && j['species'] != null) {
      c = asMap(j);
      await saveContent();
      return 'Content imported.';
    }
    return 'This file is not a kiosk backup or content file.';
  }

  Future<void> removeImportedContent() async {
    final d = Directory('${docs.path}/content');
    if (d.existsSync()) await d.delete(recursive: true);
    await _loadContent();
    notifyListeners();
  }
}

/// Native kiosk lock (Android lock-task mode). See MainActivity.kt.
class Kiosk {
  static const _ch = MethodChannel('dachigam/kiosk');

  static Future<bool> isDeviceOwner() async {
    try {
      return (await _ch.invokeMethod<bool>('isDeviceOwner')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> startLock() async {
    try {
      return (await _ch.invokeMethod<bool>('startLock')) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Removes the device-owner lock (for maintenance or handing the panel back). Cannot be undone without adb.
  static Future<bool> clearOwner() async {
    try {
      return (await _ch.invokeMethod<bool>('clearOwner')) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> stopLock() async {
    try {
      return (await _ch.invokeMethod<bool>('stopLock')) ?? false;
    } catch (_) {
      return false;
    }
  }
}
