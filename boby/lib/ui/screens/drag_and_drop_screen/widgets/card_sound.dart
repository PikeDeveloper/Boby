import 'dart:async';
import 'dart:math';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class CardSound extends StatefulWidget {
  final int colorKey; // Add colorKey parameter

  const CardSound({
    required this.sound,
    required this.name,
    required this.image,
    this.isActive = false,
    required this.colorKey, // This will change with each game
    this.onTap,
    super.key,
  });

  // Call this method to reset colors for a new game
  static void resetColors() {
    _CardSoundState.resetColors();
  }

  final String sound;
  final String name;
  final String image;
  final bool isActive;
  final VoidCallback? onTap;

  // Get the correct name for this card from the image path
  String get correctName {
    // Extract the name from the image path (assuming format like 'assets/images/cat.png')
    final fileName = image.split('/').last.split('.').first;
    // Capitalize first letter
    return fileName[0].toUpperCase() + fileName.substring(1);
  }

  @override
  State<CardSound> createState() => _CardSoundState();
}

class _CardSoundState extends State<CardSound>
    with SingleTickerProviderStateMixin {
  bool _isPlaying = false;
  late final AnimationController _jumpCtrl;
  late final Animation<double> _jumpY;
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<PlayerState>? _playerStateSubscription;
  late final Color _borderColor;

  static final List<Color> _borderColors = [
    const Color(0xFFFFE082), // Soft Butter Yellow
    const Color(0xFFCE93D8), // Soft Lavender
    const Color(0xFFF48FB1), // Soft Rose
    const Color(0xFFEF9A9A), // Soft Coral
    const Color(0xFFA5D6A7), // Soft Sage Mint
    const Color(0xFF81D4FA), // Soft Sky Blue
    const Color(0xFFFFCC80), // Soft Peach
    const Color(0xFF9FA8DA), // Soft Periwinkle
    const Color(0xFF80CBC4), // Soft Aqua
    const Color(0xFFB39DDB), // Soft Lilac
    const Color(0xFF90CAF9), // Soft Baby Blue
    const Color(0xFFC5E1A5), // Soft Pastel Green
  ];

  // Use a map to store colors per (name, colorKey) pair
  static final Map<String, Map<int, Color>> _assignedColors = {};

  // Call this method to reset colors for a new game
  static void resetColors() {
    // No need to clear here, we'll use the colorKey to get new colors
  }

  @override
  void initState() {
    super.initState();
    _jumpCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _jumpY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: -16.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: -16.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_jumpCtrl);

    // Get or create color for this card based on image asset and colorKey
    final cardKey = widget.image;
    if (!_assignedColors.containsKey(cardKey)) {
      _assignedColors[cardKey] = {};
    }

    // If we don't have a color for this colorKey yet, assign one
    if (!_assignedColors[cardKey]!.containsKey(widget.colorKey)) {
      // Get all currently assigned colors for this game
      final usedColors = _assignedColors.values
          .map((map) => map[widget.colorKey])
          .whereType<Color>()
          .toSet();

      // Find an available color
      Color availableColor;
      final availableColors = _borderColors
          .where((color) => !usedColors.contains(color))
          .toList();

      if (availableColors.isNotEmpty) {
        availableColor =
            availableColors[Random().nextInt(availableColors.length)];
      } else {
        // If all colors are used, start reusing them
        availableColor = _borderColors[Random().nextInt(_borderColors.length)];
      }

      _assignedColors[cardKey]![widget.colorKey] = availableColor;
    }

    _borderColor = _assignedColors[cardKey]![widget.colorKey]!;
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _audioPlayer.dispose();
    _jumpCtrl.dispose();
    super.dispose();
  }

  // Check if the device is an iPad
  bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.shortestSide >= 600;
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    bool isLandscape = screenSize.width > screenSize.height;
    double minSize = min(screenSize.width, screenSize.height);
    double cardWidth = isTablet(context) ? 170.0 : 150.0;
    double cardHeight = cardWidth * 1.2; // Maintain aspect ratio

    if (((cardWidth * 4) + 20) > minSize && isLandscape) {
      cardWidth = minSize / 4;
      cardHeight = cardWidth * 1.2; // Maintain aspect ratio
    }

    // Animations disabled: static card

    return GestureDetector(
      onTap: () async {
        widget.onTap?.call();
        _jumpCtrl.forward(from: 0);

        try {
          // Stop any currently playing sound
          await _audioPlayer.stop();
          _playerStateSubscription?.cancel();

          // Play the sound
          await _audioPlayer.setAsset(widget.sound);
          await _audioPlayer.play();

          if (mounted) {
            setState(() {
              _isPlaying = true;
            });
          }

          // Listen for audio completion
          _playerStateSubscription = _audioPlayer.playerStateStream.listen((
            state,
          ) {
            if (state.processingState == ProcessingState.completed) {
              if (mounted) {
                setState(() {
                  _isPlaying = false;
                });
              }
            }
          });
        } catch (e) {
          debugPrint('Error playing sound: $e');
          if (mounted) {
            setState(() {
              _isPlaying = false;
            });
          }
        }
      },
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _jumpY,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _jumpY.value),
              child: child,
            ),
            child: AnimatedScale(
              scale: widget.isActive ? 1.06 : 1.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: SizedBox(
                width: cardWidth,
                height: cardHeight,
                child: Card(
                  elevation: widget.isActive ? 8 : 4,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(
                      color: widget.isActive ? const Color(0xFF81C784) : _borderColor,
                      width: widget.isActive ? 4 : 3,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(widget.image, fit: BoxFit.cover),
                        ),

                        // Soft gradient at the bottom so the label always stands out clearly
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          height: 70,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.18),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: 8,
                          left: 8,
                          right: 8,
                          child: !widget.name.isNotEmpty
                              ? SizedBox(
                                  width: double.infinity,
                                  child: DottedBorder(
                                    options: RoundedRectDottedBorderOptions(
                                      color: widget.isActive
                                          ? const Color(0xFF66BB6A)
                                          : const Color(0xFF7EC8E3),
                                      strokeWidth: widget.isActive ? 2.5 : 2,
                                      dashPattern: widget.isActive
                                          ? const [8, 3]
                                          : const [6, 4],
                                      radius: const Radius.circular(20),
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        color: widget.isActive
                                            ? const Color(0xFFEAF7EC)
                                            : Colors.white.withValues(alpha: 0.92),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.06),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.south_rounded,
                                            size: 15,
                                            color: widget.isActive
                                                ? const Color(0xFF388E3C)
                                                : const Color(0xFF4A89AA),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            widget.isActive ? "Drop here!" : "Place here",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: widget.isActive
                                                  ? const Color(0xFF388E3C)
                                                  : const Color(0xFF4A89AA),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                              : Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE3F4FE),
                                        Color(0xFFCBE9FC),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    border: Border.all(
                                      color: const Color(0xFF81C7EC),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.10),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.check_rounded,
                                        color: Color(0xFF21648A),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        widget.name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF21648A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
