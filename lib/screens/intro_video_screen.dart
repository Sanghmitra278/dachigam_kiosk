import 'package:flutter/material.dart';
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
      'assets/content/media/video/sample-documentry.mp4';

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

    return Scaffold(
      backgroundColor: const Color(0xFF101713),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101713),
        foregroundColor: Colors.white,
        title: const Text('Introduction to Dachigam'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1500),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WELCOME TO DACHIGAM NATIONAL PARK',
                    style: TextStyle(
                      color: Color(0xFFB9D4B7),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Discover the wilderness',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: _controller.value.isInitialized
                            ? _controller.value.aspectRatio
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
                                              Colors.black.withValues(
                                                alpha: 0.30,
                                              ),
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.68,
                                              ),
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
                                            backgroundColor:
                                                Colors.black.withValues(
                                              alpha: 0.55,
                                            ),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.all(20),
                                          ),
                                          iconSize: 48,
                                          icon: Icon(
                                            _controller.value.isPlaying
                                                ? Icons.pause_rounded
                                                : Icons.play_arrow_rounded,
                                          ),
                                        ),
                                      ),
                                    if (_showControls)
                                      Positioned(
                                        left: 20,
                                        right: 20,
                                        bottom: 16,
                                        child: Column(
                                          children: [
                                            VideoProgressIndicator(
                                              _controller,
                                              allowScrubbing: true,
                                              colors:
                                                  const VideoProgressColors(
                                                playedColor:
                                                    Color(0xFFB9D4B7),
                                                bufferedColor:
                                                    Colors.white38,
                                                backgroundColor:
                                                    Colors.white24,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Text(
                                                  _formatDuration(
                                                    _controller
                                                        .value.position,
                                                  ),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const Spacer(),
                                                Text(
                                                  _formatDuration(
                                                    _controller
                                                        .value.duration,
                                                  ),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                IconButton(
                                                  tooltip: _controller
                                                          .value.volume ==
                                                      0
                                                      ? 'Unmute'
                                                      : 'Mute',
                                                  onPressed: () async {
                                                    final muted =
                                                        _controller.value
                                                                .volume ==
                                                            0;
                                                    await _controller
                                                        .setVolume(
                                                      muted ? 1 : 0,
                                                    );
                                                    if (mounted) {
                                                      setState(() {});
                                                    }
                                                  },
                                                  color: Colors.white,
                                                  icon: Icon(
                                                    _controller.value.volume ==
                                                            0
                                                        ? Icons.volume_off
                                                        : Icons.volume_up,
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
                  const SizedBox(height: 16),
                  Text(
                    'Take a moment to learn about the park before exploring '
                    'its wildlife, landscapes, and visitor information.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
