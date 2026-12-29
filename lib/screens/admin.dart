import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../store.dart';
import '../theme.dart';
import '../ui.dart';

// ---------------------------------------------------------------- PIN pad
class PinPad extends StatefulWidget {
  const PinPad({super.key});

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  static int _fails = 0;
  static int _lockUntil = 0;
  String pin = '';
  String err = '';

  void key(String k) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lockUntil > now) {
      setState(() => err = 'Too many wrong attempts. Try again in a minute.');
      return;
    }
    if (k == 'OK' && store.checkPin(pin)) {
      _fails = 0;
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      if (k == 'C') {
        pin = '';
      } else if (k == 'OK') {
        _fails++;
        if (_fails >= 5) {
          _lockUntil = now + 60000;
          _fails = 0;
          err = 'Too many wrong attempts. Try again in a minute.';
        } else {
          err = 'Wrong PIN. Try again.';
        }
        pin = '';
      } else if (pin.length < 6) {
        pin += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: K.ink1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sz.f(12)),
        side: const BorderSide(color: K.line),
      ),
      child: SizedBox(
        width: Sz.f(230),
        child: Padding(
          padding: EdgeInsets.all(Sz.f(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Administrator login', style: tDisplay(14)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text('Enter the admin PIN', style: tBody(10, color: K.muted)),
              SizedBox(height: Sz.f(10)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < math.max(4, pin.length); i++)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: Sz.f(5)),
                      width: Sz.f(11),
                      height: Sz.f(11),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < pin.length ? K.chinar : Colors.transparent,
                        border: Border.all(
                          color: i < pin.length ? K.chinar : K.muted,
                          width: 2,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: Sz.f(8)),
              SizedBox(
                height: Sz.f(16),
                child: Text(
                  err,
                  style: tBody(9.5, color: K.alert, weight: FontWeight.w700),
                ),
              ),
              SizedBox(height: Sz.f(6)),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 3,
                mainAxisSpacing: Sz.f(6),
                crossAxisSpacing: Sz.f(6),
                childAspectRatio: 1.5,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final k in [
                    '1',
                    '2',
                    '3',
                    '4',
                    '5',
                    '6',
                    '7',
                    '8',
                    '9',
                    'C',
                    '0',
                    'OK',
                  ])
                    Material(
                      color: k == 'OK' ? K.chinar : K.ink2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Sz.f(7)),
                        side: const BorderSide(color: K.line),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(Sz.f(7)),
                        onTap: () => key(k),
                        child: Center(
                          child: Text(
                            k,
                            style: tBody(
                              14,
                              weight: FontWeight.w700,
                              color: k == 'OK' ? K.onChinar : K.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Editor definitions
class Field {
  final String key, label, type; // text, textarea, select, lines, number, media
  final List<String>
  options; // select options, or media kind (image / video / pdf)
  const Field(
    this.key,
    this.label, [
    this.type = 'text',
    this.options = const [],
  ]);
}

class EditDef {
  final String key, label, titleKey;
  final List<Field> fields;
  final bool lines, object;

  const EditDef(
    this.key,
    this.label, {
    this.titleKey = 'name',
    this.fields = const [],
    this.lines = false,
    this.object = false,
  });
}

const editDefs = <EditDef>[
  EditDef(
    'species',
    'Wildlife',
    fields: [
      Field('name', 'Name'),
      Field('sci', 'Scientific name'),
      Field('group', 'Group', 'select', ['Mammal', 'Bird']),
      Field('status', 'Conservation status'),
      Field('where', 'Where to see'),
      Field('about', 'Description', 'textarea'),
      Field('facts', 'Quick facts (one per line)', 'lines'),
      Field('image', 'Photo', 'media', ['image']),
    ],
  ),
  EditDef(
    'flora',
    'Flora',
    fields: [
      Field('name', 'Name'),
      Field('sci', 'Scientific name'),
      Field('type', 'Type', 'select', [
        'Tree',
        'Shrub',
        'Herb',
        'Grass',
        'Flower',
      ]),
      Field('about', 'Description', 'textarea'),
      Field('uses', 'Importance'),
      Field('image', 'Photo', 'media', ['image']),
    ],
  ),
  EditDef(
    'attractions',
    'Attractions',
    fields: [
      Field('name', 'Name'),
      Field('about', 'Description', 'textarea'),
      Field('timing', 'Timings'),
      Field('reach', 'How to reach'),
      Field('pin', 'Map place id (optional)'),
      Field('image', 'Photo', 'media', ['image']),
    ],
  ),
  EditDef(
    'maps.pins',
    'Map places',
    fields: [
      Field('name', 'Name'),
      Field('kind', 'Type (e.g. Entry, Lake, Ramsar site)'),
      Field('group', 'Map', 'select', ['Park', 'Wetland', 'Town']),
      Field('about', 'Description', 'textarea'),
      Field('lat', 'Latitude, decimal degrees (e.g. 34.1490)', 'number'),
      Field('lng', 'Longitude, decimal degrees (e.g. 74.9000)', 'number'),
    ],
  ),
  EditDef(
    'photos',
    'Photo gallery',
    titleKey: 'title',
    fields: [
      Field('title', 'Caption'),
      Field('src', 'Photo', 'media', ['image']),
    ],
  ),
  EditDef(
    'videos',
    'Videos',
    titleKey: 'title',
    fields: [
      Field('title', 'Title'),
      Field('kind', 'Type', 'select', ['Documentary', 'Video']),
      Field('src', 'Video file', 'media', ['video']),
      Field('poster', 'Poster image (optional)', 'media', ['image']),
    ],
  ),
  EditDef(
    'documents',
    'PDF documents',
    titleKey: 'title',
    fields: [
      Field('title', 'Title'),
      Field('src', 'PDF file', 'media', ['pdf']),
    ],
  ),
  EditDef(
    'faqs',
    'FAQs',
    titleKey: 'q',
    fields: [Field('q', 'Question'), Field('a', 'Answer', 'textarea')],
  ),
  EditDef(
    'contacts',
    'Emergency contacts',
    fields: [
      Field('name', 'Name'),
      Field('number', 'Number'),
      Field('note', 'Note'),
    ],
  ),
  EditDef(
    'park.facts',
    'Key facts',
    titleKey: 'label',
    fields: [Field('label', 'Label'), Field('value', 'Value')],
  ),
  EditDef('guidelines', 'Visitor guidelines', lines: true),
  EditDef('rules', 'Rules and regulations', lines: true),
  EditDef('park.about', 'About the park', lines: true),
  EditDef('park.didYouKnow', 'Did you know', lines: true),
  EditDef(
    'meta',
    'Titles and notice',
    object: true,
    fields: [
      Field('title', 'Kiosk title'),
      Field('subtitle', 'Subtitle'),
      Field('tagline', 'Tagline'),
      Field(
        'sampleNotice',
        'Notice shown under sections (clear it when content is final)',
        'textarea',
      ),
    ],
  ),
];

const _imageExt = ['jpg', 'jpeg', 'png', 'webp'];
const _videoExt = ['mp4', 'webm', 'mkv'];
const _pdfExt = ['pdf'];

List<String> _extFor(String kind) =>
    kind == 'image' ? _imageExt : (kind == 'video' ? _videoExt : _pdfExt);

Future<void> saveBytes(
  BuildContext context,
  String name,
  Uint8List bytes,
) async {
  try {
    final p = await FilePicker.saveFile(
      dialogTitle: 'Save $name',
      fileName: name,
      bytes: bytes,
    );
    if (context.mounted) {
      showToast(context, p == null ? 'Not saved' : 'Saved $name');
    }
  } catch (e) {
    if (context.mounted) showToast(context, 'Could not save: $e');
  }
}

String csv(List<List<dynamic>> rows) => rows
    .map(
      (r) => r
          .map((c) {
            final s = str(c);
            return RegExp(r'[",\n]').hasMatch(s)
                ? '"${s.replaceAll('"', '""')}"'
                : s;
          })
          .join(','),
    )
    .join('\n');

String fmtDur(num ms) {
  final s = (ms / 1000).round();
  return s < 60 ? '${s}s' : '${s ~/ 60}m ${s % 60}s';
}

String fmtDate(num ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------- Admin screen
class AdminScreen extends StatefulWidget {
  final VoidCallback onPreviewScreensaver;

  const AdminScreen({super.key, required this.onPreviewScreensaver});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String tab = 'content';

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (tab) {
      case 'media':
        body = const _MediaTab();
        break;
      case 'feedback':
        body = const _FeedbackTab();
        break;
      case 'analytics':
        body = const _AnalyticsTab();
        break;
      case 'backup':
        body = const _BackupTab();
        break;
      case 'settings':
        body = _SettingsTab(
          onPreviewScreensaver: () {
            Navigator.of(context).pop();
            widget.onPreviewScreensaver();
          },
        );
        break;
      default:
        body = const _ContentTab();
    }
    return Scaffold(
      backgroundColor: K.ink0,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sz.f(12),
                vertical: Sz.f(8),
              ),
              color: K.ink1,
              child: Row(
                children: [
                  Expanded(
                    child: Text('Kiosk administration', style: tDisplay(15)),
                  ),
                  Btn(
                    'Exit admin',
                    small: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Container(
              color: K.ink1,
              padding: EdgeInsets.fromLTRB(Sz.f(12), 0, Sz.f(12), Sz.f(8)),
              child: TabsBar(
                items: const [
                  ['content', 'Content'],
                  ['media', 'Media'],
                  ['feedback', 'Feedback'],
                  ['analytics', 'Analytics'],
                  ['backup', 'Backup'],
                  ['settings', 'Settings'],
                ],
                selected: tab,
                onSelect: (t) => setState(() => tab = t),
              ),
            ),
            Expanded(
              child: KeyedSubtree(key: ValueKey(tab), child: body),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Content tab
class _ContentTab extends StatefulWidget {
  const _ContentTab();

  @override
  State<_ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<_ContentTab> {
  EditDef def = editDefs.first;
  int? editIndex; // null = list, -1 = new item
  final ctl = <String, TextEditingController>{};
  final sel = <String, String>{};
  final linesCtl = TextEditingController();

  @override
  void dispose() {
    for (final c in ctl.values) {
      c.dispose();
    }
    linesCtl.dispose();
    super.dispose();
  }

  List<dynamic> get _list {
    final v = store.getPath(def.key);
    if (v is List) return v;
    final l = <dynamic>[];
    store.setPath(def.key, l);
    return l;
  }

  void _openForm(Map<String, dynamic> item) {
    for (final c in ctl.values) {
      c.dispose();
    }
    ctl.clear();
    sel.clear();
    for (final f in def.fields) {
      final v = item[f.key];
      if (f.type == 'select') {
        sel[f.key] = f.options.contains(str(v)) ? str(v) : f.options.first;
      } else {
        ctl[f.key] = TextEditingController(
          text: f.type == 'lines' ? asStrList(v).join('\n') : str(v),
        );
      }
    }
  }

  Map<String, dynamic> _readForm() {
    final o = <String, dynamic>{};
    for (final f in def.fields) {
      if (f.type == 'select') {
        o[f.key] = sel[f.key];
      } else if (f.type == 'lines') {
        o[f.key] = ctl[f.key]!.text
            .split('\n')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (f.type == 'number') {
        o[f.key] = double.tryParse(ctl[f.key]!.text.trim()) ?? 0;
      } else {
        o[f.key] = ctl[f.key]!.text.trim();
      }
    }
    return o;
  }

  void _pick(EditDef d) {
    setState(() {
      def = d;
      editIndex = null;
      if (d.lines) linesCtl.text = asStrList(store.getPath(d.key)).join('\n');
      if (d.object) _openForm(asMap(store.getPath(d.key)));
    });
  }

  Future<void> _save() async {
    final it = _readForm();
    if (str(it[def.fields.first.key]).isEmpty) {
      showToast(context, 'Please fill in ${def.fields.first.label}');
      return;
    }
    final list = _list;
    if (editIndex == -1) {
      final name = str(it['name'])
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-');
      it['id'] = (def.key == 'species' || def.key == 'flora') && name.isNotEmpty
          ? name
          : uid('x');
      list.add(it);
    } else {
      final old = asMap(list[editIndex!]);
      list[editIndex!] = {...old, ...it};
    }
    await store.saveContent();
    if (!mounted) return;
    showToast(context, 'Saved');
    setState(() => editIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    final chips = ChipRow([
      for (final d in editDefs)
        ChipBtn(d.label, on: d.key == def.key, onTap: () => _pick(d)),
    ]);
    Widget panel;
    if (def.lines) {
      if (linesCtl.text.isEmpty) {
        linesCtl.text = asStrList(store.getPath(def.key)).join('\n');
      }
      panel = Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: gap([
            Text(def.label, style: tDisplay(14)),
            Text('One item per line.', style: tBody(9, color: K.muted)),
            TextField(controller: linesCtl, maxLines: 14, style: tBody(10.5)),
            Btn(
              'Save',
              primary: true,
              onTap: () async {
                store.setPath(
                  def.key,
                  linesCtl.text
                      .split('\n')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList(),
                );
                await store.saveContent();
                if (context.mounted) showToast(context, 'Saved');
              },
            ),
          ], Sz.f(8)),
        ),
      );
    } else if (def.object) {
      if (ctl.isEmpty) _openForm(asMap(store.getPath(def.key)));
      panel = Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: gap([
            Text(def.label, style: tDisplay(14)),
            ..._formFields(),
            Btn(
              'Save',
              primary: true,
              onTap: () async {
                store.setPath(def.key, {
                  ...asMap(store.getPath(def.key)),
                  ..._readForm(),
                });
                await store.saveContent();
                if (context.mounted) showToast(context, 'Saved');
              },
            ),
          ], Sz.f(8)),
        ),
      );
    } else if (editIndex != null) {
      panel = Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: gap([
            Text(
              '${editIndex == -1 ? 'Add to' : 'Edit in'} ${def.label}',
              style: tDisplay(14),
            ),
            ..._formFields(),
            Row(
              children: [
                Btn('Save', primary: true, onTap: _save),
                SizedBox(width: Sz.f(6)),
                Btn('Cancel', onTap: () => setState(() => editIndex = null)),
              ],
            ),
          ], Sz.f(8)),
        ),
      );
    } else {
      final list = _list;
      panel = Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${def.label} (${list.length})',
                    style: tDisplay(14),
                  ),
                ),
                Btn(
                  '+ Add',
                  primary: true,
                  small: true,
                  onTap: () => setState(() {
                    _openForm({});
                    editIndex = -1;
                  }),
                ),
              ],
            ),
            SizedBox(height: Sz.f(6)),
            for (var i = 0; i < list.length; i++)
              Container(
                padding: EdgeInsets.symmetric(vertical: Sz.f(5)),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: K.line)),
                ),
                child: Row(
                  children: [
                    if (str(asMap(list[i])['image']).isNotEmpty ||
                        def.key == 'photos')
                      Padding(
                        padding: EdgeInsets.only(right: Sz.f(8)),
                        child: SizedBox(
                          width: Sz.f(48),
                          child: MediaImage(
                            str(asMap(list[i])['image']).isNotEmpty
                                ? str(asMap(list[i])['image'])
                                : str(asMap(list[i])['src']),
                            aspect: 4 / 3,
                            radius: Sz.f(4),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        str(asMap(list[i])[def.titleKey]),
                        style: tBody(10.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      onPressed: i == 0
                          ? null
                          : () async {
                              final t = list[i];
                              list[i] = list[i - 1];
                              list[i - 1] = t;
                              await store.saveContent();
                              setState(() {});
                            },
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_downward, size: 18),
                      onPressed: i == list.length - 1
                          ? null
                          : () async {
                              final t = list[i];
                              list[i] = list[i + 1];
                              list[i + 1] = t;
                              await store.saveContent();
                              setState(() {});
                            },
                    ),
                    Btn(
                      'Edit',
                      small: true,
                      onTap: () => setState(() {
                        _openForm(asMap(list[i]));
                        editIndex = i;
                      }),
                    ),
                    SizedBox(width: Sz.f(4)),
                    ConfirmBtn(
                      'Delete',
                      onConfirmed: () async {
                        list.removeAt(i);
                        await store.saveContent();
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return ListView(
      padding: EdgeInsets.all(Sz.f(12)),
      children: gap([chips, panel], Sz.f(10)),
    );
  }

  List<Widget> _formFields() {
    final out = <Widget>[];
    for (final f in def.fields) {
      out.add(Text(f.label, style: tBody(10, weight: FontWeight.w700)));
      switch (f.type) {
        case 'select':
          out.add(
            DropdownButton<String>(
              value: sel[f.key],
              isExpanded: true,
              dropdownColor: K.ink1,
              items: [
                for (final o in f.options)
                  DropdownMenuItem(
                    value: o,
                    child: Text(o, style: tBody(10.5)),
                  ),
              ],
              onChanged: (v) =>
                  setState(() => sel[f.key] = v ?? f.options.first),
            ),
          );
          break;
        case 'media':
          out.add(_mediaField(f));
          break;
        default:
          out.add(
            TextField(
              controller: ctl[f.key],
              maxLines: f.type == 'textarea' || f.type == 'lines' ? 5 : 1,
              keyboardType: f.type == 'number'
                  ? const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    )
                  : TextInputType.text,
              style: tBody(10.5),
            ),
          );
      }
    }
    return out;
  }

  Widget _mediaField(Field f) {
    final kind = f.options.isEmpty ? 'image' : f.options.first;
    final c = ctl[f.key]!;
    final local = store
        .localMedia()
        .where(
          (m) => _extFor(kind).contains(m.path.split('.').last.toLowerCase()),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: gap([
        Row(
          children: [
            if (kind == 'image' && c.text.isNotEmpty) ...[
              SizedBox(
                width: Sz.f(64),
                child: MediaImage(c.text, aspect: 4 / 3, radius: Sz.f(4)),
              ),
              SizedBox(width: Sz.f(8)),
            ],
            Expanded(
              child: TextField(
                controller: c,
                style: tBody(10),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: Sz.f(6),
          runSpacing: Sz.f(6),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Btn(
              'Upload from USB',
              icon: Icons.upload_file,
              small: true,
              onTap: () async {
                try {
                  // This field accepts one file, so use the v12+ single-file API.
                  final file = await FilePicker.pickFile(
                    type: FileType.custom,
                    allowedExtensions: _extFor(kind),
                  );

                  // null means the user cancelled the picker.
                  if (file == null) return;

                  final path = file.path;
                  if (path == null || path.isEmpty) {
                    if (mounted) {
                      showToast(context, 'Could not access the selected file.');
                    }
                    return;
                  }

                  final src = await store.addLocalMedia(path);

                  if (mounted) {
                    setState(() => c.text = src);
                  }
                } catch (e) {
                  if (mounted) {
                    showToast(context, 'Could not select file: $e');
                  }
                }
              },
            ),
            if (local.isNotEmpty)
              DropdownButton<String>(
                hint: Text(
                  'Choose from media on this kiosk',
                  style: tBody(9.5, color: K.muted),
                ),
                dropdownColor: K.ink1,
                items: [
                  for (final m in local)
                    DropdownMenuItem(
                      value: 'local:media/${m.uri.pathSegments.last}',
                      child: Text(m.uri.pathSegments.last, style: tBody(9.5)),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => c.text = v);
                },
              ),
          ],
        ),
        Text(
          'Or type a file name from the content package, for example media/hangul-1.jpg',
          style: tBody(8.5, color: K.muted),
        ),
      ], Sz.f(6)),
    );
  }
}

// ---------------------------------------------------------------- Media tab
class _MediaTab extends StatefulWidget {
  const _MediaTab();

  @override
  State<_MediaTab> createState() => _MediaTabState();
}

class _MediaTabState extends State<_MediaTab> {
  bool addToLists = true;
  String msg = '';

  Future<void> upload() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [..._imageExt, ..._videoExt, ..._pdfExt],
    );

    if (files.isEmpty) return;

    var n = 0;

    for (final f in files) {
      final path = f.path;
      if (path == null) continue;

      final src = await store.addLocalMedia(path);
      n++;

      if (!addToLists) continue;

      final ext = path.split('.').last.toLowerCase();

      final title = f.name
          .replaceAll(RegExp(r'\.[^.]+$'), '')
          .replaceAll(RegExp(r'[-_]+'), ' ');

      if (_imageExt.contains(ext)) {
        (store.c['photos'] as List).add({
          'id': uid('p'),
          'title': title,
          'src': src,
        });
      } else if (_videoExt.contains(ext)) {
        (store.c['videos'] as List).add({
          'id': uid('v'),
          'title': title,
          'kind': 'Video',
          'src': src,
        });
      } else if (_pdfExt.contains(ext)) {
        (store.c['documents'] as List).add({
          'id': uid('d'),
          'title': title,
          'src': src,
        });
      }
    }

    if (addToLists) {
      await store.saveContent();
    }

    if (mounted) {
      setState(() => msg = '$n file(s) added.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final files = store.localMedia();
    final total = files.fold<int>(0, (s, f) => s + f.lengthSync());
    return ListView(
      padding: EdgeInsets.all(Sz.f(12)),
      children: gap([
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Add photos, videos or PDFs', style: tDisplay(14)),
              Text(
                'Files are copied into the kiosk. Photos JPG/WebP under 1.5 MB, videos MP4 (H.264) under 300 MB, PDFs under 20 MB.',
                style: tBody(9.5, color: K.muted),
              ),
              Row(
                children: [
                  Checkbox(
                    value: addToLists,
                    onChanged: (v) => setState(() => addToLists = v ?? true),
                  ),
                  Expanded(
                    child: Text(
                      'Also add to the photo gallery, video list or document list',
                      style: tBody(10),
                    ),
                  ),
                ],
              ),
              Btn(
                'Choose files (USB or device storage)',
                icon: Icons.upload_file,
                primary: true,
                onTap: upload,
              ),
              if (msg.isNotEmpty) Text(msg, style: tBody(10, color: K.gold)),
            ], Sz.f(8)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Media on this kiosk (${files.length}, ${(total / 1e6).toStringAsFixed(1)} MB)',
                style: tDisplay(14),
              ),
              SizedBox(height: Sz.f(6)),
              if (files.isEmpty)
                Text(
                  'No uploaded media yet. Media inside the app package is not listed here.',
                  style: tBody(10, color: K.muted),
                ),
              for (final f in files)
                Container(
                  padding: EdgeInsets.symmetric(vertical: Sz.f(5)),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: K.line)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: Sz.f(56),
                        height: Sz.f(40),
                        child:
                            _imageExt.contains(
                              f.path.split('.').last.toLowerCase(),
                            )
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(Sz.f(4)),
                                child: Image.file(f, fit: BoxFit.cover),
                              )
                            : Center(
                                child: Text(
                                  f.path.split('.').last.toUpperCase(),
                                  style: tBody(9, color: K.muted),
                                ),
                              ),
                      ),
                      SizedBox(width: Sz.f(8)),
                      Expanded(
                        child: Text(
                          '${f.uri.pathSegments.last}\n${(f.lengthSync() / 1e6).toStringAsFixed(1)} MB',
                          style: tBody(9.5),
                        ),
                      ),
                      ConfirmBtn(
                        'Delete',
                        onConfirmed: () async {
                          await f.delete();
                          if (mounted) setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ], Sz.f(10)),
    );
  }
}

// ---------------------------------------------------------------- Feedback tab
class _FeedbackTab extends StatelessWidget {
  const _FeedbackTab();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final f = asMapList(store.feedback);
        final n = f.length;
        final avg = n == 0
            ? 0
            : f.fold<num>(0, (s, x) => s + asNum(x['rating'])) / n;
        final week = f
            .where(
              (x) =>
                  asNum(x['t']) >
                  DateTime.now().millisecondsSinceEpoch - 7 * 86400000,
            )
            .length;
        final withC = f.where((x) => str(x['comment']).isNotEmpty).length;
        final dist = [
          for (var r = 5; r >= 1; r--)
            [r, f.where((x) => asNum(x['rating']) == r).length],
        ];
        final mx = dist.map((d) => d[1]).fold<int>(1, math.max);
        return ListView(
          padding: EdgeInsets.all(Sz.f(12)),
          children: gap([
            _Kpis([
              ['Responses', '$n'],
              ['Average rating', n == 0 ? '–' : avg.toStringAsFixed(1)],
              ['Last 7 days', '$week'],
              ['With comments', '$withC'],
            ]),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ratings', style: tDisplay(14)),
                  SizedBox(height: Sz.f(6)),
                  for (final d in dist) _BarRow('${d[0]} star', d[1], mx),
                ],
              ),
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Recent feedback', style: tDisplay(14)),
                      ),
                      Btn(
                        'Export CSV',
                        small: true,
                        onTap: () => saveBytes(
                          context,
                          'feedback.csv',
                          Uint8List.fromList(
                            utf8.encode(
                              csv([
                                [
                                  'date',
                                  'rating',
                                  'origin',
                                  'liked',
                                  'comment',
                                ],
                                for (final x in f)
                                  [
                                    DateTime.fromMillisecondsSinceEpoch(
                                      asNum(x['t']).toInt(),
                                    ).toIso8601String(),
                                    x['rating'],
                                    x['origin'],
                                    asStrList(x['likes']).join('; '),
                                    x['comment'],
                                  ],
                              ]),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: Sz.f(6)),
                      ConfirmBtn('Clear all', onConfirmed: store.clearFeedback),
                    ],
                  ),
                  SizedBox(height: Sz.f(6)),
                  if (n == 0)
                    Text('No feedback yet.', style: tBody(10, color: K.muted)),
                  for (final x in f.reversed.take(50))
                    Container(
                      padding: EdgeInsets.symmetric(vertical: Sz.f(5)),
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: K.line)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${fmtDate(asNum(x['t']))}  ·  ${x['rating']} star  ·  ${str(x['origin'])}',
                            style: tBody(9, color: K.muted),
                          ),
                          if (asStrList(x['likes']).isNotEmpty)
                            Text(
                              'Liked: ${asStrList(x['likes']).join(', ')}',
                              style: tBody(9.5),
                            ),
                          if (str(x['comment']).isNotEmpty)
                            Text(str(x['comment']), style: tBody(10)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ], Sz.f(10)),
        );
      },
    );
  }
}

class _Kpis extends StatelessWidget {
  final List<List<String>> items;

  const _Kpis(this.items);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: Sz.f(6)),
          Expanded(
            child: Panel(
              padding: EdgeInsets.all(Sz.f(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    items[i][0].toUpperCase(),
                    style: tBody(7, color: K.muted),
                  ),
                  Text(items[i][1], style: tDisplay(17)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value, max;

  const _BarRow(this.label, this.value, this.max);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sz.f(2.5)),
      child: Row(
        children: [
          SizedBox(
            width: Sz.f(110),
            child: Text(
              label,
              style: tBody(9.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Container(
              height: Sz.f(7),
              decoration: BoxDecoration(
                color: K.ink2,
                borderRadius: BorderRadius.circular(99),
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: max == 0 ? 0 : value / max,
                child: Container(
                  decoration: BoxDecoration(
                    color: K.chinar,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: Sz.f(34),
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: tBody(9.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Analytics tab
class _AnalyticsTab extends StatelessWidget {
  const _AnalyticsTab();

  static const names = {
    'about': 'About the park',
    'wildlife': 'Wildlife',
    'species': 'Wildlife',
    'flora': 'Flora',
    'plant': 'Flora',
    'maps': 'Maps',
    'attractions': 'Attractions',
    'attraction': 'Attractions',
    'gallery': 'Gallery',
    'guide': 'Visitor guide',
    'feedback': 'Feedback',
    'emergency': 'Emergency',
    'search': 'Search',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final s = asMapList(store.sessions);
        final e = asMapList(store.events);
        final now = DateTime.now().millisecondsSinceEpoch;
        final today = dayKey(now);
        final sToday = s
            .where((x) => dayKey(asNum(x['s']).toInt()) == today)
            .length;
        final s7 = s.where((x) => asNum(x['s']) > now - 7 * 86400000).length;
        final avg = s.isEmpty
            ? 0
            : s.fold<num>(0, (a, x) => a + asNum(x['e']) - asNum(x['s'])) /
                  s.length;
        final days = <MapEntry<String, int>>[];
        for (var i = 13; i >= 0; i--) {
          final k = dayKey(now - i * 86400000);
          days.add(
            MapEntry(
              k,
              s.where((x) => dayKey(asNum(x['s']).toInt()) == k).length,
            ),
          );
        }
        final secs = <String, int>{}, items = <String, int>{};
        final searches = <String>[];
        for (final x in e) {
          final sec = str(x['sec']);
          if (x['k'] == 'view' && sec != 'home' && sec != 'search') {
            secs[names[sec] ?? sec] = (secs[names[sec] ?? sec] ?? 0) + 1;
          }
          if (x['k'] == 'view' && sec == 'species' && str(x['id']).isNotEmpty) {
            items[str(x['id'])] = (items[str(x['id'])] ?? 0) + 1;
          }
          if (x['k'] == 'search') searches.add(str(x['q']));
        }
        String spName(String id) {
          for (final sp in store.list('species')) {
            if (str(sp['id']) == id) return str(sp['name']);
          }
          return id;
        }

        List<Widget> bars(
          Map<String, int> m, [
          String Function(String)? label,
        ]) {
          final l = m.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final top = l.take(8).toList();
          if (top.isEmpty) {
            return [Text('No data yet.', style: tBody(10, color: K.muted))];
          }
          final mx = top.first.value;
          return [
            for (final x in top)
              _BarRow(label == null ? x.key : label(x.key), x.value, mx),
          ];
        }

        return ListView(
          padding: EdgeInsets.all(Sz.f(12)),
          children: gap([
            _Kpis([
              ['Visitors today', '$sToday'],
              ['Last 7 days', '$s7'],
              ['All time', '${s.length}'],
              ['Avg. time at kiosk', s.isEmpty ? '–' : fmtDur(avg)],
            ]),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Visitor sessions, last 14 days', style: tDisplay(14)),
                  SizedBox(height: Sz.f(8)),
                  SizedBox(
                    height: Sz.f(130),
                    width: double.infinity,
                    child: CustomPaint(painter: _DayChart(days)),
                  ),
                  SizedBox(height: Sz.f(6)),
                  Text(
                    'A session starts at the first touch and ends after ${store.idleSeconds} seconds without a touch.',
                    style: tBody(9, color: K.muted),
                  ),
                ],
              ),
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Most opened sections', style: tDisplay(14)),
                  SizedBox(height: Sz.f(6)),
                  ...bars(secs),
                ],
              ),
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Most viewed species', style: tDisplay(14)),
                  SizedBox(height: Sz.f(6)),
                  ...bars(items, spName),
                ],
              ),
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent searches', style: tDisplay(14)),
                  SizedBox(height: Sz.f(6)),
                  searches.isEmpty
                      ? Text(
                          'No searches yet.',
                          style: tBody(10, color: K.muted),
                        )
                      : ChipRow([
                          for (final q in searches.reversed.take(20))
                            ChipBtn(q, onTap: () {}),
                        ]),
                ],
              ),
            ),
            Wrap(
              spacing: Sz.f(6),
              runSpacing: Sz.f(6),
              children: [
                Btn(
                  'Export sessions CSV',
                  onTap: () => saveBytes(
                    context,
                    'kiosk-sessions.csv',
                    Uint8List.fromList(
                      utf8.encode(
                        csv([
                          ['start', 'end', 'seconds', 'screens_opened'],
                          for (final x in s)
                            [
                              DateTime.fromMillisecondsSinceEpoch(
                                asNum(x['s']).toInt(),
                              ).toIso8601String(),
                              DateTime.fromMillisecondsSinceEpoch(
                                asNum(x['e']).toInt(),
                              ).toIso8601String(),
                              ((asNum(x['e']) - asNum(x['s'])) / 1000).round(),
                              x['n'],
                            ],
                        ]),
                      ),
                    ),
                  ),
                ),
                Btn(
                  'Load demo data',
                  onTap: () {
                    store.loadDemoAnalytics();
                    showToast(
                      context,
                      'Demo data loaded. Clear it before handover.',
                    );
                  },
                ),
                ConfirmBtn(
                  'Clear analytics',
                  small: false,
                  onConfirmed: store.clearAnalytics,
                ),
              ],
            ),
          ], Sz.f(10)),
        );
      },
    );
  }
}

class _DayChart extends CustomPainter {
  final List<MapEntry<String, int>> days;

  _DayChart(this.days);

  @override
  void paint(Canvas canvas, Size size) {
    final left = Sz.f(20), bottom = Sz.f(16), top = Sz.f(6);
    final h = size.height - bottom - top, w = size.width - left;
    final mx = math.max(4, days.fold<int>(0, (m, d) => math.max(m, d.value)));
    final step = (mx / 4).ceil();
    final topV = step * 4;
    final grid = Paint()
      ..color = K.line
      ..strokeWidth = 1;
    void label(String t, Offset o, {TextAlign align = TextAlign.right}) {
      final tp = TextPainter(
        text: TextSpan(
          text: t,
          style: tBody(7, color: K.muted),
        ),
        textDirection: TextDirection.ltr,
        textAlign: align,
      )..layout();
      final dx = align == TextAlign.right
          ? o.dx - tp.width
          : o.dx - tp.width / 2;
      tp.paint(canvas, Offset(dx, o.dy - tp.height / 2));
    }

    for (var g = 0; g <= 4; g++) {
      final y = top + h * (1 - g / 4);
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      label('${g * step}', Offset(left - 4, y));
    }
    final bw = w / days.length;
    for (var i = 0; i < days.length; i++) {
      final bh = h * days[i].value / topV;
      final x = left + i * bw + bw * 0.18;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top + h - bh, bw * 0.64, bh),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        r,
        Paint()..color = i == days.length - 1 ? K.chinar : K.river,
      );
      if (i % 2 == 1 || i == days.length - 1) {
        final k = days[i].key;
        label(
          '${k.substring(8)}/${k.substring(5, 7)}',
          Offset(x + bw * 0.32, size.height - bottom / 2),
          align: TextAlign.center,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DayChart old) => true;
}

// ---------------------------------------------------------------- Backup tab
class _BackupTab extends StatefulWidget {
  const _BackupTab();

  @override
  State<_BackupTab> createState() => _BackupTabState();
}

class _BackupTabState extends State<_BackupTab> {
  bool withMedia = true;
  String msg = '';

  Future<void> export() async {
    final bytes = await store.buildBackup(withMedia: withMedia);
    if (!mounted) return;
    await saveBytes(
      context,
      'dachigam-kiosk-backup-${dayKey(DateTime.now().millisecondsSinceEpoch)}.json',
      bytes,
    );
  }

  Future<void> import() async {
    try {
      // Only one backup/package is needed; pickFile() returns null on cancel.
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json', 'zip'],
      );

      if (file == null) return;

      final path = file.path;
      if (path == null || path.isEmpty) {
        if (mounted) {
          setState(() => msg = 'Unable to access the selected file.');
        }
        return;
      }

      if (mounted) {
        setState(() => msg = 'Importing…');
      }

      final result = await store.importFile(path);

      if (mounted) {
        setState(() => msg = result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => msg = 'Import failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(Sz.f(12)),
      children: gap([
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Export a backup', style: tDisplay(14)),
              Text(
                'Saves all content, uploaded media, feedback, analytics and settings in one file. Save it to the USB drive.',
                style: tBody(9.5, color: K.muted),
              ),
              Row(
                children: [
                  Checkbox(
                    value: withMedia,
                    onChanged: (v) => setState(() => withMedia = v ?? true),
                  ),
                  Text(
                    'Include uploaded media (larger file)',
                    style: tBody(10),
                  ),
                ],
              ),
              Btn(
                'Export backup',
                icon: Icons.save_alt,
                primary: true,
                onTap: export,
              ),
            ], Sz.f(8)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Restore or import from USB', style: tDisplay(14)),
              Text(
                'Choose a backup file (.json) made by this kiosk, or a content package (.zip) containing a content folder with content.json, media and maps.',
                style: tBody(9.5, color: K.muted),
              ),
              Btn(
                'Choose file',
                icon: Icons.upload_file,
                primary: true,
                onTap: import,
              ),
              if (msg.isNotEmpty) Text(msg, style: tBody(10, color: K.gold)),
            ], Sz.f(8)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Reset', style: tDisplay(14)),
              Text(
                'Content version ${store.base['version']}${store.importedDir != null ? ' (imported package)' : ' (built into the app)'}. ${store.hasOverride ? 'Admin edits are saved on this kiosk.' : 'No admin edits.'}',
                style: tBody(9.5, color: K.muted),
              ),
              Wrap(
                spacing: Sz.f(6),
                runSpacing: Sz.f(6),
                children: [
                  ConfirmBtn(
                    'Discard admin edits',
                    small: false,
                    onConfirmed: () async {
                      await store.resetContent();
                      if (mounted) {
                        setState(() => msg = 'Admin edits discarded.');
                      }
                    },
                  ),
                  if (store.importedDir != null)
                    ConfirmBtn(
                      'Remove imported package',
                      small: false,
                      onConfirmed: () async {
                        await store.removeImportedContent();
                        if (mounted) {
                          setState(
                            () => msg = 'Imported package removed. Using built-in content.',
                          );
                        }
                      },
                    ),
                ],
              ),
            ], Sz.f(8)),
          ),
        ),
      ], Sz.f(10)),
    );
  }
}

// ---------------------------------------------------------------- Settings tab
class _SettingsTab extends StatefulWidget {
  final VoidCallback onPreviewScreensaver;

  const _SettingsTab({required this.onPreviewScreensaver});

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  final p1 = TextEditingController(), p2 = TextEditingController();
  late final idle = TextEditingController(text: '${store.idleSeconds}');
  late final slide = TextEditingController(text: '${store.slideSeconds}');
  String pinMsg = '';
  bool? owner;

  @override
  void initState() {
    super.initState();
    Kiosk.isDeviceOwner().then((v) {
      if (mounted) setState(() => owner = v);
    });
  }

  @override
  void dispose() {
    for (final c in [p1, p2, idle, slide]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final px =
        '${(mq.size.width * mq.devicePixelRatio).round()} × ${(mq.size.height * mq.devicePixelRatio).round()} px';
    InputDecoration dec(String l) => InputDecoration(
      labelText: l,
      labelStyle: tBody(10, color: K.muted),
    );
    return ListView(
      padding: EdgeInsets.all(Sz.f(12)),
      children: gap([
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Change admin PIN', style: tDisplay(14)),
              TextField(
                controller: p1,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: dec('New PIN (4 to 6 digits)'),
                style: tBody(11),
              ),
              TextField(
                controller: p2,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: dec('Repeat new PIN'),
                style: tBody(11),
              ),
              Btn(
                'Save PIN',
                primary: true,
                onTap: () async {
                  if (!RegExp(r'^\d{4,6}$').hasMatch(p1.text)) {
                    setState(() => pinMsg = 'Use 4 to 6 digits.');
                    return;
                  }
                  if (p1.text != p2.text) {
                    setState(() => pinMsg = 'The two PINs do not match.');
                    return;
                  }
                  await store.setPin(p1.text);
                  p1.clear();
                  p2.clear();
                  setState(() => pinMsg = 'PIN changed.');
                },
              ),
              if (pinMsg.isNotEmpty)
                Text(
                  pinMsg,
                  style: tBody(10, color: K.gold, weight: FontWeight.w700),
                ),
            ], Sz.f(8)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Screensaver', style: tDisplay(14)),
              TextField(
                controller: idle,
                keyboardType: TextInputType.number,
                decoration: dec(
                  'Start after (seconds without a touch, 20-600)',
                ),
                style: tBody(11),
              ),
              TextField(
                controller: slide,
                keyboardType: TextInputType.number,
                decoration: dec('Seconds per slide (3-30)'),
                style: tBody(11),
              ),
              Wrap(
                spacing: Sz.f(6),
                children: [
                  Btn(
                    'Save',
                    primary: true,
                    onTap: () async {
                      await store.saveSettings({
                        'idleSeconds': (int.tryParse(idle.text) ?? 60).clamp(
                          20,
                          600,
                        ),
                        'slideSeconds': (int.tryParse(slide.text) ?? 7).clamp(
                          3,
                          30,
                        ),
                      });
                      if (context.mounted) showToast(context, 'Saved');
                    },
                  ),
                  Btn(
                    'Preview screensaver',
                    onTap: widget.onPreviewScreensaver,
                  ),
                ],
              ),
            ], Sz.f(8)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: gap([
              Text('Kiosk lock', style: tDisplay(14)),
              Text(
                owner == null
                    ? 'Checking…'
                    : owner!
                    ? 'This app is the device owner: the kiosk is fully locked and starts this app automatically.'
                    : 'This app is not the device owner. Locking will ask for screen pinning. See the deployment guide, step A7, to make it the device owner.',
                style: tBody(9.5, color: K.muted),
              ),
              Row(
                children: [
                  Switch(
                    value: store.settings['lockOnStart'] != false,
                    onChanged: (v) => store
                        .saveSettings({'lockOnStart': v})
                        .then((_) => setState(() {})),
                  ),
                  Expanded(
                    child: Text(
                      'Lock automatically when the app starts',
                      style: tBody(10),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: Sz.f(6),
                runSpacing: Sz.f(6),
                children: [
                  Btn(
                    'Lock now',
                    icon: Icons.lock_outline,
                    onTap: () async {
                      final ok = await Kiosk.startLock();
                      if (context.mounted) {
                        showToast(
                          context,
                          ok ? 'Kiosk locked' : 'Could not lock',
                        );
                      }
                    },
                  ),
                  Btn(
                    'Unlock for maintenance',
                    icon: Icons.lock_open,
                    onTap: () async {
                      final ok = await Kiosk.stopLock();
                      if (context.mounted) {
                        showToast(
                          context,
                          ok
                              ? 'Unlocked. Lock again when done.'
                              : 'Could not unlock',
                        );
                      }
                    },
                  ),
                  if (owner == true)
                    ConfirmBtn(
                      'Remove device-owner lock',
                      small: false,
                      onConfirmed: () async {
                        final ok = await Kiosk.clearOwner();
                        if (mounted) setState(() => owner = ok ? false : owner);
                        if (context.mounted) {
                          showToast(
                            context,
                            ok
                                ? 'Device-owner lock removed.'
                                : 'Could not remove the lock',
                          );
                        }
                      },
                    ),
                ],
              ),
            ], Sz.f(8)),
          ),
        ),
        KV([
          ['App version', appVersion],
          ['Content version', str(store.base['version'])],
          ['Screen', px],
          ['Storage folder', store.docs.path],
          ['Supplied by', 'Pasnet India Pvt Ltd'],
        ]),
      ], Sz.f(10)),
    );
  }
}
