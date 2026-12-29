import 'dart:async';
import 'dart:math' as math;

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

class BirdCallScreen extends StatefulWidget {
  const BirdCallScreen({super.key});

  @override
  State<BirdCallScreen> createState() => _BirdCallScreenState();
}

class _BirdCallScreenState extends State<BirdCallScreen> {
  static const Color _gold = Color(0xFFFFD47C);
  static const Color _cream = Color(0xFFFFF0D4);

  final AudioPlayer _audioPlayer = AudioPlayer();

  StreamSubscription<void>? _audioSubscription;


  int? _playingIndex;

  bool _audioBusy = false;
  bool _exiting = false;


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
      image: 'himalayan_bulbul.jpg',
      audio: 'XC1144629 - Himalayan Bulbul - Pycnonotus leucogenys.wav',
    ),
    BirdInfo(
      name: 'Blue Whistling Thrush',
      scientificName: 'Myophonus caeruleus',
      image: 'Vivid Blue-and-Orange Songbird Calling-1.png',
      audio: 'XC1143186 - Blue Whistling Thrush - Myophonus caeruleus temminckii.wav',
    ),
  ];

  @override
  void initState() {
    super.initState();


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

  Future<void> _closeBirdCalls() async {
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
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parkTitle = str(store.meta['title']).trim().isEmpty
        ? 'Dachigam National Park'
        : str(store.meta['title']);

    return Material(
      color: const Color(0xFF080F0C),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(
            child: _BirdGalleryBackground(),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final w = viewport.maxWidth;
                final h = viewport.maxHeight;
                // Kiosk-first, using logical viewport width AND height.
                final kiosk = w >= 900;
                final scale = kiosk
                    ? math.min(w / 1280, h / 800).clamp(0.90, 2.4).toDouble()
                    : (w / 430).clamp(0.85, 1.05).toDouble();
                final compact = h < 650 * scale;
                final inset = (w * 0.025).clamp(12.0, 80.0).toDouble();
                final gap = (compact ? 8.0 : 14.0) * scale;
                final minViewportHeight = 550 * scale;
                return SingleChildScrollView(
                  physics: h < minViewportHeight
                      ? const ClampingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: SizedBox(
                    height: math.max(h, minViewportHeight),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: inset,
                        vertical: gap,
                      ),
                      child: Column(
                        children: [
                          _buildHeader(parkTitle, kiosk, scale),
                          SizedBox(height: gap),
                          _buildTitle(kiosk, scale, compact),
                          SizedBox(height: gap),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, area) {
                                final spacing = 12.0 * scale;
                                // Keep each touch card wide enough for its labels.
                                final minTileWidth = kiosk
                                    ? 190.0 * scale
                                    : 140.0 * scale;
                                final capacity = ((area.maxWidth + spacing) /
                                    (minTileWidth + spacing)).floor();
                                final maxColumns = w > h && kiosk
                                    ? _birds.length
                                    : (w >= 720 ? 3 : 2);
                                final columns = capacity.clamp(1, maxColumns).toInt();
                                final cardWidth =
                                    (area.maxWidth - spacing * (columns - 1)) /
                                        columns;
                                final rows = (_birds.length / columns).ceil();
                                final fitHeight =
                                    (area.maxHeight - spacing * (rows - 1)) /
                                        rows;
                                final textScale = MediaQuery.textScalerOf(context)
                                    .scale(1.0);
                                final minHeight = math.max(
                                  230.0 * scale,
                                  cardWidth * 0.72 + 145 * scale *
                                      math.max(1.0, textScale),
                                );
                                final maxHeight = math.max(
                                  minHeight,
                                  cardWidth * 1.45 + 165 * scale,
                                );
                                // Scroll only when the visible height cannot fit
                                // all rows without squeezing controls and labels.
                                final cardHeight =
                                fitHeight.clamp(minHeight, maxHeight).toDouble();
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
                          _buildAudioStatus(scale),
                          SizedBox(height: gap),
                          _buildBackButton(scale),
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

  Widget _buildHeader(String title, bool isWide, double scale) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 10 * scale,
        vertical: 7 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF050806),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(
          color: const Color(0xFFB49B5D).withValues(alpha: 0.28),
          width: 0.8 * scale,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48 * scale,
            height: 48 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xCC174D36),
              border: Border.all(color: _gold),
            ),
            child: Icon(Icons.forest_rounded, color: _gold, size: 30 * scale),
          ),

          SizedBox(width: 12 * scale),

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
                    color: _cream,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'DEPARTMENT OF WILDLIFE PROTECTION, '
                      'JAMMU & KASHMIR',
                  style: TextStyle(
                    fontSize: (isWide ? 11 : 10) * scale,
                    letterSpacing: 0.8,
                    color: _cream,
                  ),
                ),
              ],
            ),
          ),

          // IconButton(
          //   tooltip: 'Back to home',
          //   onPressed: _audioBusy ? null : _closeBirdCalls,
          //   icon: Icon(Icons.arrow_back_rounded, color: _gold, size: 28 * scale),
          //   constraints: BoxConstraints(minWidth: 48 * scale, minHeight: 48 * scale),
          // ),
        ],
      ),
    );
  }

  Widget _buildTitle(bool isWide, double scale, bool compact) {
    return Column(
      children: [
        Text(
          'BIRDS OF DACHIGAM',
          style: TextStyle(
            color: _cream,
            fontSize: 13 * scale,
            letterSpacing: 3 * scale,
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
            color: _cream,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Listen to real bird calls • Demo illustrations are not species-accurate.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: (isWide ? 16 : 14) * scale,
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
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: isPlaying ? _gold : const Color(0xFFC8B16D),
          width: (isPlaying ? 2.5 : 1.15) * scale,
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
        borderRadius: BorderRadius.circular(19 * scale),
        child: Material(
          color: const Color(0xFF103C2B),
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
                        right: 10 * scale,
                        bottom: 10 * scale,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: math.max(48.0, 48 * scale),
                          height: math.max(48.0, 48 * scale),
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
                            size: 28 * scale,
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
                          top: 10 * scale,
                          left: 10 * scale,
                          child: _buildPlayingBadge(scale),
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

                      SizedBox(height: 5 * scale),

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

                      SizedBox(height: 8 * scale),

                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        constraints: BoxConstraints(minHeight: math.max(48.0, 44 * scale)),
                        padding: EdgeInsets.symmetric(
                          vertical: 8 * scale,
                          horizontal: 6 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: isPlaying
                              ? const Color(0x33FFD47C)
                              : const Color(0x553B9967),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isPlaying
                                ? _gold
                                : _gold.withValues(alpha: 0.8),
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
                              size: 18 * scale,
                            ),

                            SizedBox(width: 6 * scale),

                            Flexible(
                              child: Text(
                                isPlaying ? 'Stop sound' : 'Listen to call',
                                style: TextStyle(
                                  color: _cream,
                                  fontSize: 13 * scale,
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
    );
  }

  Widget _buildPlayingBadge(double scale) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 6 * scale),
      decoration: BoxDecoration(
        color: const Color(0xDD123D29),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.graphic_eq, size: 16 * scale, color: _gold),
          SizedBox(width: 6),
          Text(
            'PLAYING',
            style: TextStyle(
              color: _gold,
              fontSize: 10 * scale,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioStatus(double scale) {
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
            size: 23 * scale,
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              activeIndex == null
                  ? 'Touch any bird to hear its natural call'
                  : 'Now playing: ${_birds[activeIndex].name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15 * scale,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(double scale) {
    return ElevatedButton.icon(
      onPressed: _audioBusy || _exiting ? null : _closeBirdCalls,
      icon: Icon(Icons.arrow_back_rounded, size: 24 * scale),
      label: Text(
        'BACK TO HOME',
        style: TextStyle(
          fontSize: 15 * scale,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF103C2B),
        minimumSize: Size(0, math.max(48.0, 48 * scale)),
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

// Dedicated static canopy artwork, separate from the screensaver.
class _BirdGalleryBackground extends StatelessWidget {
  const _BirdGalleryBackground();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final headerHeight = math.min(
          viewport.maxHeight * 0.58,
          math.max(viewport.maxWidth * 0.43, viewport.maxHeight * 0.36),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF080F0C)),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: headerHeight,
              child: Image.asset(
                'assets/images/bird_call_canopy.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1.2,
                      colors: [Color(0xFF454629), Color(0xFF080F0C)],
                    ),
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x33080F0C),
                    Color(0x55080F0C),
                    Color(0xFF080F0C),
                  ],
                  stops: [0.0, 0.24, 0.58],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
