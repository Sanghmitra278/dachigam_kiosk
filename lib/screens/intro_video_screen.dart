import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Introductory film screen for the Dachigam kiosk.
///
/// Expected bundled asset:
/// assets/content/media/video/introduction.mp4
///
/// If your file has a different name or location, update [videoAsset].
class IntroVideoScreen extends StatefulWidget {
  const IntroVideoScreen({super.key});

  static const String videoAsset =
      'assets/content/media/video/sample-documentary.mp4';

  @override
  State<IntroVideoScreen> createState() => _IntroVideoScreenState();
}

class _IntroVideoScreenState extends State<IntroVideoScreen> {
  late final VideoPlayerController _controller;
  late final Future<void> _initialization;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      IntroVideoScreen.videoAsset,
    );
    _initialization = _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    await _controller.initialize();
    await _controller.setLooping(false);
    await _controller.setVolume(1);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String two(int value) => value.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${two(minutes)}:${two(seconds)}';
    }
    return '${two(minutes)}:${two(seconds)}';
  }

  Future<void> _togglePlayback() async {
    if (!_controller.value.isInitialized) return;
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      final position = _controller.value.position;
      final duration = _controller.value.duration;
      if (duration > Duration.zero && position >= duration) {
        await _controller.seekTo(Duration.zero);
      }
      await _controller.play();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final kiosk = width >= 900;
    final horizontalPadding = kiosk ? 32.0 : 20.0;
    final titleSize = kiosk ? 34.0 : 27.0;

    Widget highlight(IconData icon, String title, String subtitle) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: kiosk ? 16 : 10,
          vertical: kiosk ? 16 : 12,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF17241C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2A4033)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFB9D4B7), size: kiosk ? 28 : 22),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: kiosk ? 16 : 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white60,
                fontSize: kiosk ? 13 : 9,
                height: 1.25,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF101713),
      // appBar: AppBar(
      //   backgroundColor: const Color(0xFF101713),
      //   foregroundColor: Colors.white,
      //   title: const Text('Introduction to Dachigam'),
      //   centerTitle: false,
      // ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                kiosk ? 24 : 18,
                horizontalPadding,
                kiosk ? 32 : 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: width >= 1200 ? 1200 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: kiosk ? 42 : 34,
                            height: kiosk ? 42 : 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B3023),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.forest_outlined,
                              color: Color(0xFFB9D4B7),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'WELCOME TO DACHIGAM NATIONAL PARK',
                                  style: TextStyle(
                                    color: Color(0xFFB9D4B7),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'A glimpse into the wild',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (kiosk)
                            const Icon(
                              Icons.landscape_outlined,
                              color: Color(0xFF58735F),
                              size: 32,
                            ),
                        ],
                      ),
                      SizedBox(height: kiosk ? 18 : 14),
                      Text(
                        'Discover the wilderness',
                        softWrap: true,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: kiosk ? titleSize : (width < 340 ? 24 : titleSize),
                          height: 1.12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Meet the landscapes, wildlife, and natural heritage '
                            'of Kashmir’s remarkable national park.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: kiosk ? 16 : 12,
                          height: 1.45,
                        ),
                      ),
                      SizedBox(height: kiosk ? 22 : 16),

                      // Video player remains the visual focus.
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1000),
                          child: AspectRatio(
                            // Keep the player in a predictable landscape frame.
                            // Some encodings report portrait or unusual aspect ratios.
                            aspectRatio: _controller.value.isInitialized
                                ? _controller.value.aspectRatio.clamp(1.30, 1.90)
                                : 16 / 9,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: FutureBuilder<void>(
                                future: _initialization,
                                builder: (context, snapshot) {
                                  if (snapshot.hasError) {
                                    return _VideoMessage(
                                      title: 'Unable to load the video',
                                      message:
                                      'Check that the video exists at '
                                          '${IntroVideoScreen.videoAsset} '
                                          'and is declared in pubspec.yaml.',
                                      icon: Icons.error_outline,
                                    );
                                  }

                                  if (snapshot.connectionState !=
                                      ConnectionState.done) {
                                    return const _VideoMessage(
                                      title: 'Loading introduction…',
                                      message: 'Please wait.',
                                      icon: Icons.movie_outlined,
                                      loading: true,
                                    );
                                  }

                                  return GestureDetector(
                                    onTap: () => setState(
                                          () => _showControls = !_showControls,
                                    ),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      alignment: Alignment.center,
                                      children: [
                                        VideoPlayer(_controller),
                                        if (_showControls)
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.black.withValues(alpha: 0.30),
                                                  Colors.transparent,
                                                  Colors.black.withValues(alpha: 0.68),
                                                ],
                                                stops: const [0, 0.45, 1],
                                              ),
                                            ),
                                          ),
                                        if (_showControls)
                                          Center(
                                            child: IconButton(
                                              onPressed: _togglePlayback,
                                              style: IconButton.styleFrom(
                                                backgroundColor: Colors.black.withValues(alpha: 0.55),
                                                foregroundColor: Colors.white,
                                                padding: EdgeInsets.all(kiosk ? 22 : 16),
                                              ),
                                              iconSize: kiosk ? 48 : 38,
                                              icon: Icon(
                                                _controller.value.isPlaying
                                                    ? Icons.pause_rounded
                                                    : Icons.play_arrow_rounded,
                                              ),
                                            ),
                                          ),
                                        if (_showControls)
                                          Positioned(
                                            left: kiosk ? 22 : 16,
                                            right: kiosk ? 22 : 16,
                                            bottom: kiosk ? 16 : 10,
                                            child: Column(
                                              children: [
                                                VideoProgressIndicator(
                                                  _controller,
                                                  allowScrubbing: true,
                                                  colors: const VideoProgressColors(
                                                    playedColor: Color(0xFFB9D4B7),
                                                    bufferedColor: Colors.white38,
                                                    backgroundColor: Colors.white24,
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Row(
                                                  children: [
                                                    Text(
                                                      _formatDuration(_controller.value.position),
                                                      style: const TextStyle(color: Colors.white, fontSize: 11),
                                                    ),
                                                    const Spacer(),
                                                    Text(
                                                      _formatDuration(_controller.value.duration),
                                                      style: const TextStyle(color: Colors.white, fontSize: 11),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    IconButton(
                                                      visualDensity: VisualDensity.compact,
                                                      tooltip: _controller.value.volume == 0 ? 'Unmute' : 'Mute',
                                                      onPressed: () async {
                                                        final muted = _controller.value.volume == 0;
                                                        await _controller.setVolume(muted ? 1 : 0);
                                                        if (mounted) setState(() {});
                                                      },
                                                      color: Colors.white,
                                                      icon: Icon(
                                                        _controller.value.volume == 0
                                                            ? Icons.volume_off
                                                            : Icons.volume_up,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: kiosk ? 24 : 16),

                      Text(
                        'A glimpse into the park',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: kiosk ? 20 : 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (context, highlightConstraints) {
                          final availableWidth = highlightConstraints.maxWidth;
                          final columns = availableWidth >= 760
                              ? 3
                              : availableWidth >= 430
                              ? 2
                              : 1;
                          const spacing = 8.0;
                          final cardWidth = columns == 1
                              ? availableWidth
                              : (availableWidth - spacing * (columns - 1)) /
                              columns;

                          Widget card(IconData icon, String title, String subtitle) {
                            return SizedBox(
                              width: cardWidth,
                              child: highlight(icon, title, subtitle),
                            );
                          }

                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              card(
                                Icons.forest_outlined,
                                'Lush forests',
                                'A green home for wildlife',
                              ),
                              card(
                                Icons.pets_outlined,
                                'Rare wildlife',
                                'Including the Hangul stag',
                              ),
                              card(
                                Icons.landscape_outlined,
                                'Mountain habitat',
                                'Valleys, streams and peaks',
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: kiosk ? 20 : 14),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(kiosk ? 18 : 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF142019),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF26392D)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Color(0xFFB9D4B7),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Take a moment to learn about the park before '
                                    'exploring its wildlife, landscapes, and visitor information.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white70,
                                  height: 1.45,
                                  fontSize: kiosk ? 15 : 11.5,
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}

class _VideoMessage extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final bool loading;

  const _VideoMessage({
    required this.title,
    required this.message,
    required this.icon,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF202B24),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const CircularProgressIndicator(
              color: Color(0xFFB9D4B7),
            )
          else
            Icon(icon, color: const Color(0xFFB9D4B7), size: 48),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
