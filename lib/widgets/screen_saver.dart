import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../store.dart';
import '../ui.dart';

class BirdInfo {
  final String name;
  final String scientificName;
  final String image;
  final String audio;

  const BirdInfo({
    required this.name,
    required this.scientificName,
    required this.image,
    required this.audio,
  });
}

class Screensaver extends StatefulWidget {
  final VoidCallback onExit;

  const Screensaver({super.key, required this.onExit});

  @override
  State<Screensaver> createState() => _ScreensaverState();
}

class _ScreensaverState extends State<Screensaver> {
  static const Color _gold = Color(0xFFFFD47C);
  static const Color _green = Color(0xFF9CF2C7);

  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<void>? _audioSubscription;

  Timer? _slideTimer;

  int _index = 0;
  int? _playingIndex;

  bool _audioBusy = false;
  bool _exiting = false;

  final List<String> _slides = const [
    'media/dachigam/dachigam-lake.jpg',
    'media/dachigam/dachigam-forest.jpg',
    'media/dachigam/hangul-deer.jpg',
    'media/dachigam/snowy-mountains.jpg',
  ];

  final List<BirdInfo> _birds = const [
    BirdInfo(
      name: 'Himalayan Monal',
      scientificName: 'Lophophorus impejanus',
      image: 'Vibrant Red-and-Gold Songbird on Branch-4.png',
      audio: 'XC946556 - Himalayan Monal - Lophophorus impejanus.wav',
    ),
    BirdInfo(
      name: 'Koklass Pheasant',
      scientificName: 'Pucrasia macrolopha',
      image: 'Sparrow Perched on a Lichen-Covered Branch-5.png',
      audio: 'XC1143564 - Koklass Pheasant - Pucrasia macrolopha biddulphi.wav',
    ),
    BirdInfo(
      name: 'Yellow-billed Blue Magpie',
      scientificName: 'Urocissa flavirostris',
      image: 'Blue-and-Yellow Macaw on a Mossy Branch-2.png',
      audio: 'XC1143505 - Yellow-billed Blue Magpie - Urocissa flavirostris cucullata.wav',
    ),
    BirdInfo(
      name: 'Himalayan Bulbul',
      scientificName: 'Pycnonotus leucogenys',
      image: 'Rose-Ringed Parakeet on a Branch-3.png',
      audio: 'XC1144629 - Himalayan Bulbul - Pycnonotus leucogenys.wav',
    ),
    BirdInfo(
      name: 'Blue Whistling Thrush',
      scientificName: 'Myophonus caeruleus',
      image: 'Vivid Blue-and-Orange Songbird Calling-1.png',
      audio: 'XC1143186 - Blue Whistling Thrush - Myophonus caeruleus temminckii.wav',
    ),
  ];
  int get _slideSeconds => store.slideSeconds.clamp(3, 60).toInt();

  @override
  void initState() {
    super.initState();

    _slideTimer = Timer.periodic(Duration(seconds: _slideSeconds), (_) {
      if (mounted && _slides.length > 1) {
        setState(() {
          _index = (_index + 1) % _slides.length;
        });
      }
    });

    _audioSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playingIndex = null;
        });
      }
    });
  }

  // Play or stop a bird call.
  Future<void> _playBird(int index) async {
    if (_audioBusy || _exiting) return;

    final wasPlaying = _playingIndex == index;

    setState(() {
      _audioBusy = true;
    });

    try {
      // Stop the previous bird call.
      await _audioPlayer.stop();

      if (!mounted || _exiting) return;

      setState(() {
        _playingIndex = null;
      });

      // Clicking the same bird again stops playback.
      if (wasPlaying) return;

      await _audioPlayer.setReleaseMode(ReleaseMode.stop);

      if (!mounted || _exiting) return;

      setState(() {
        _playingIndex = index;
      });

      await _audioPlayer.play(
        AssetSource(
          'content/birds/sounds/'
          '${_birds[index].audio}',
        ),
      );
    } catch (e) {
      debugPrint('Bird audio error: $e');

      if (mounted && !_exiting) {
        setState(() {
          _playingIndex = null;
        });

        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Bird recording is unavailable.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _audioBusy = false;
        });
      }
    }
  }

  Future<void> _exitScreensaver() async {
    if (_exiting || _audioBusy) return;

    setState(() {
      _exiting = true;
    });

    try {
      await _audioPlayer.stop();
    } catch (e) {
      debugPrint('Audio stop error: $e');
    } finally {
      if (mounted) {
        widget.onExit();
      }
    }
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _audioSubscription?.cancel();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final isWide = screen.width >= 900;

    final parkTitle = str(store.meta['title']).trim().isEmpty
        ? 'Dachigam National Park'
        : str(store.meta['title']);

    return Material(
      color: const Color(0xFF071D16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackground(),

          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xD9071D16),
                  Color(0x80071D16),
                  Color(0xE6071D16),
                ],
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final w = viewport.maxWidth;
                final h = viewport.maxHeight;
                // Scale from logical pixels, not physical screen inches.
                final scale = (w / 1280).clamp(0.85, 1.65).toDouble();
                final compact = h < 650;
                final inset = (w * 0.025).clamp(12.0, 64.0).toDouble();
                final gap = (compact ? 8.0 : 14.0) * scale;
                return SingleChildScrollView(
                  physics: h < 550
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: SizedBox(
                    height: h < 550 ? 550 : h,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: inset,
                        vertical: gap,
                      ),
                      child: Column(
                        children: [
                          _buildHeader(parkTitle, isWide, scale),
                          SizedBox(height: gap),
                          _buildTitle(isWide, scale, compact),
                          SizedBox(height: gap),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, area) {
                                final columns = area.maxWidth >= 1100 && w > h
                                    ? _birds.length
                                    : area.maxWidth >= 720
                                    ? 3
                                    : area.maxWidth >= 360
                                    ? 2
                                    : 1;
                                final spacing = 12.0 * scale;
                                final cardWidth =
                                    (area.maxWidth - spacing * (columns - 1)) /
                                    columns;
                                final rows = (_birds.length / columns).ceil();
                                final fitHeight =
                                    (area.maxHeight - spacing * (rows - 1)) /
                                    rows;
                                final minHeight =
                                    (cardWidth * 0.78 + 135 * scale)
                                        .clamp(235.0 * scale, 430.0 * scale)
                                        .toDouble();
                                final cardHeight = fitHeight
                                    .clamp(minHeight, (minHeight * 1.55))
                                    .toDouble();
                                return GridView.builder(
                                  padding: EdgeInsets.zero,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: _birds.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: spacing,
                                        mainAxisSpacing: spacing,
                                        mainAxisExtent: cardHeight,
                                      ),
                                  itemBuilder: (context, index) =>
                                      _buildBirdCard(
                                        _birds[index],
                                        index,
                                        scale,
                                      ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: gap),
                          _buildAudioStatus(),
                          SizedBox(height: gap),
                          _buildExploreButton(scale),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Animated background from the old screensaver.
  Widget _buildBackground() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 1300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_slides[_index]),
        tween: Tween<double>(begin: 1.02, end: 1.10),
        duration: Duration(seconds: _slideSeconds),
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: SizedBox.expand(child: MediaImage(_slides[_index])),
      ),
    );
  }

  Widget _buildHeader(String title, bool isWide, double scale) {
    return Row(
      children: [
        Container(
          width: 48 * scale,
          height: 48 * scale,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xCC174D36),
            border: Border.all(color: _gold),
          ),
          child: const Icon(Icons.forest_rounded, color: _gold, size: 32),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: (isWide ? 27 : 19) * scale,
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'DEPARTMENT OF WILDLIFE PROTECTION, '
                'JAMMU & KASHMIR',
                style: TextStyle(
                  fontSize: (isWide ? 11 : 10) * scale,
                  letterSpacing: 1,
                  color: _gold,
                ),
              ),
            ],
          ),
        ),

        IconButton(
          tooltip: 'Explore the park',
          onPressed: _audioBusy ? null : _exitScreensaver,
          icon: const Icon(Icons.home_rounded, color: _gold, size: 30),
        ),
      ],
    );
  }

  Widget _buildTitle(bool isWide, double scale, bool compact) {
    return Column(
      children: [
        const Text(
          'BIRDS OF DACHIGAM',
          style: TextStyle(
            color: _green,
            fontSize: 13,
            letterSpacing: 4,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Voices of the Wild',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize:
                (compact
                    ? 28
                    : isWide
                    ? 44
                    : 30) *
                scale,
            fontFamily: 'serif',
            fontWeight: FontWeight.w600,
            color: _gold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Listen to real bird calls • Demo illustrations are not species-accurate.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBirdCard(BirdInfo bird, int index, double scale) {
    final isPlaying = _playingIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isPlaying ? _gold : Colors.white.withValues(alpha: 0.30),
          width: isPlaying ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isPlaying ? _gold.withValues(alpha: 0.35) : Colors.black38,
            blurRadius: isPlaying ? 24 : 12,
            spreadRadius: isPlaying ? 2 : 0,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: const Color(0x991A4935),
            child: InkWell(
              onTap: _audioBusy ? null : () => _playBird(index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/content/birds/${bird.image}',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return const ColoredBox(
                              color: Color(0xFF214936),
                              child: Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 48,
                                  color: Colors.white38,
                                ),
                              ),
                            );
                          },
                        ),

                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0x55000000)],
                            ),
                          ),
                        ),

                        Positioned(
                          right: 12,
                          bottom: 12,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isPlaying
                                  ? _gold
                                  : const Color(0xCC123D29),
                              border: Border.all(color: _gold),
                            ),
                            child: Icon(
                              isPlaying
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                              size: 30,
                              color: isPlaying
                                  ? const Color(0xFF173B27)
                                  : Colors.white,
                            ),
                          ),
                        ),

                        // const Positioned(
                        //   top: 8,
                        //   right: 8,
                        //   child: Chip(
                        //     label: Text(
                        //       'Demo image',
                        //       style: TextStyle(fontSize: 10),
                        //     ),
                        //   ),
                        // ),
                        if (isPlaying)
                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: _buildPlayingBadge(),
                          ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.all(10 * scale),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bird.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18 * scale,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          bird.scientificName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12 * scale,
                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        const SizedBox(height: 12),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isPlaying
                                ? const Color(0x33FFD47C)
                                : const Color(0x553B9967),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isPlaying
                                  ? _gold
                                  : _green.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isPlaying
                                    ? Icons.graphic_eq
                                    : Icons.volume_up_rounded,
                                color: _gold,
                                size: 18,
                              ),

                              const SizedBox(width: 7),

                              Flexible(
                                child: Text(
                                  isPlaying ? 'Stop sound' : 'Listen to call',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildPlayingBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xDD123D29),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.graphic_eq, size: 16, color: _gold),
          SizedBox(width: 6),
          Text(
            'PLAYING',
            style: TextStyle(
              color: _gold,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioStatus() {
    final activeIndex = _playingIndex;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Row(
        key: ValueKey(activeIndex),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            activeIndex != null ? Icons.graphic_eq : Icons.touch_app_outlined,
            color: _gold,
            size: 23,
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              activeIndex == null
                  ? 'Touch any bird to hear its natural call'
                  : 'Now playing: ${_birds[activeIndex].name}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreButton(double scale) {
    return ElevatedButton.icon(
      onPressed: _audioBusy || _exiting ? null : _exitScreensaver,
      icon: const Icon(Icons.explore_outlined, size: 24),
      label: Text(
        'EXPLORE THE PARK',
        style: TextStyle(
          fontSize: 15 * scale,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF246344),
        foregroundColor: const Color(0xFFFFE4AA),
        padding: EdgeInsets.symmetric(
          horizontal: 30 * scale,
          vertical: 12 * scale,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(40),
          side: const BorderSide(color: _gold, width: 1.2),
        ),
        elevation: 8,
        shadowColor: Colors.black54,
      ),
    );
  }
}
