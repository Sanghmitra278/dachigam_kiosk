import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';
import 'package:video_player/video_player.dart';

import '../store.dart';
import '../theme.dart';
import '../ui.dart';

/// Bar with a title and a close button, used by all full-screen media pages.
class _FullBar extends StatelessWidget {
  final String title;
  const _FullBar(this.title);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: Sz.f(12), vertical: Sz.f(8)),
      decoration: const BoxDecoration(color: K.ink1, border: Border(bottom: BorderSide(color: K.line))),
      child: Row(children: [
        Expanded(child: Text(title, style: tDisplay(14), maxLines: 1, overflow: TextOverflow.ellipsis)),
        Material(
          color: K.ink2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Sz.f(7)), side: const BorderSide(color: K.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(Sz.f(7)),
            onTap: () => Navigator.of(context).pop(),
            child: Padding(padding: EdgeInsets.all(Sz.f(8)), child: Icon(Icons.close, size: Sz.f(18), color: K.text)),
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Photos
class PhotoViewer extends StatefulWidget {
  final int start;
  const PhotoViewer({super.key, required this.start});
  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController pc = PageController(initialPage: widget.start);
  late int i = widget.start;

  @override
  void dispose() {
    pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = store.list('photos');
    Widget nav(IconData icon, int d) => Material(
          color: K.ink1,
          shape: const CircleBorder(side: BorderSide(color: K.line)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => pc.animateToPage((i + d) % photos.length, duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
            child: Padding(padding: EdgeInsets.all(Sz.f(10)), child: Icon(icon, size: Sz.f(20), color: K.text)),
          ),
        );
    return Scaffold(
      backgroundColor: K.scrim,
      body: SafeArea(
        child: Column(children: [
          _FullBar(photos.isEmpty ? '' : str(photos[i]['title'])),
          Expanded(
            child: Stack(children: [
              PageView.builder(
                controller: pc,
                itemCount: photos.length,
                onPageChanged: (p) => setState(() => i = p),
                itemBuilder: (_, p) => InteractiveViewer(
                  maxScale: 4,
                  child: Padding(padding: EdgeInsets.all(Sz.f(10)), child: MediaImage(str(photos[p]['src']), fit: BoxFit.contain)),
                ),
              ),
              Positioned(left: Sz.f(10), top: 0, bottom: 0, child: Center(child: nav(Icons.chevron_left, -1))),
              Positioned(right: Sz.f(10), top: 0, bottom: 0, child: Center(child: nav(Icons.chevron_right, 1))),
            ]),
          ),
          Padding(padding: EdgeInsets.all(Sz.f(10)), child: Text('${i + 1} of ${photos.length}', style: tBody(10, color: K.muted))),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Video
class VideoPage extends StatefulWidget {
  final Map<String, dynamic> video;
  const VideoPage({super.key, required this.video});
  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  late final VideoPlayerController ctl;
  String error = '';

  @override
  void initState() {
    super.initState();
    final ref = store.mediaRef(str(widget.video['src']));
    ctl = ref.file != null ? VideoPlayerController.file(File(ref.file!)) : VideoPlayerController.asset(ref.asset!);
    ctl.addListener(_onTick);
    ctl.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      ctl.play();
    }).catchError((Object e) {
      if (mounted) setState(() => error = 'This video could not be played. Check the file is MP4 (H.264) and present in the content folder.');
    });
  }

  void _onTick() {
    store.videoPlaying = ctl.value.isPlaying;
    if (ctl.value.isPlaying) store.activity();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.videoPlaying = false;
    ctl.removeListener(_onTick);
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = ctl.value;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(children: [
          _FullBar(str(widget.video['title'])),
          Expanded(
            child: Center(
              child: error.isNotEmpty
                  ? Padding(padding: EdgeInsets.all(Sz.f(20)), child: Text(error, style: tBody(12, color: K.alert), textAlign: TextAlign.center))
                  : v.isInitialized
                      ? GestureDetector(
                          onTap: () => v.isPlaying ? ctl.pause() : ctl.play(),
                          child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(ctl)),
                        )
                      : const CircularProgressIndicator(color: K.chinar),
            ),
          ),
          if (v.isInitialized)
            Padding(
              padding: EdgeInsets.fromLTRB(Sz.f(12), Sz.f(6), Sz.f(12), Sz.f(14)),
              child: Row(children: [
                IconButton(
                  iconSize: Sz.f(28),
                  color: K.text,
                  onPressed: () => v.isPlaying ? ctl.pause() : ctl.play(),
                  icon: Icon(v.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill),
                ),
                SizedBox(width: Sz.f(6)),
                Expanded(
                  child: VideoProgressIndicator(
                    ctl,
                    allowScrubbing: true,
                    padding: EdgeInsets.symmetric(vertical: Sz.f(10)),
                    colors: const VideoProgressColors(playedColor: K.chinar, bufferedColor: K.line, backgroundColor: K.ink2),
                  ),
                ),
                SizedBox(width: Sz.f(10)),
                Text('${_fmt(v.position)} / ${_fmt(v.duration)}', style: tBody(10, color: K.muted)),
              ]),
            ),
        ]),
      ),
    );
  }

  String _fmt(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------- PDF
class PdfPage extends StatefulWidget {
  final Map<String, dynamic> doc;
  const PdfPage({super.key, required this.doc});
  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  late final PdfControllerPinch ctl;
  int page = 1, pages = 0;
  String error = '';

  @override
  void initState() {
    super.initState();
    final ref = store.mediaRef(str(widget.doc['src']));
    ctl = PdfControllerPinch(document: ref.file != null ? PdfDocument.openFile(ref.file!) : PdfDocument.openAsset(ref.asset!));
  }

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const dur = Duration(milliseconds: 250);
    return Scaffold(
      backgroundColor: K.ink0,
      body: SafeArea(
        child: Column(children: [
          _FullBar(str(widget.doc['title'])),
          Expanded(
            child: error.isNotEmpty
                ? Center(child: Text(error, style: tBody(12, color: K.alert)))
                : PdfViewPinch(
                    controller: ctl,
                    onDocumentLoaded: (d) => setState(() => pages = d.pagesCount),
                    onPageChanged: (p) => setState(() => page = p),
                    onDocumentError: (e) => setState(() => error = 'The document could not be opened ($e).'),
                  ),
          ),
          Padding(
            padding: EdgeInsets.all(Sz.f(10)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Btn('Prev', icon: Icons.chevron_left, onTap: () => ctl.previousPage(duration: dur, curve: Curves.easeOut)),
              Padding(padding: EdgeInsets.symmetric(horizontal: Sz.f(14)), child: Text('Page $page of $pages', style: tBody(11))),
              Btn('Next', icon: Icons.chevron_right, onTap: () => ctl.nextPage(duration: dur, curve: Curves.easeOut)),
            ]),
          ),
          Text('Pinch to zoom', style: tBody(9, color: K.muted)),
          SizedBox(height: Sz.f(8)),
        ]),
      ),
    );
  }
}
