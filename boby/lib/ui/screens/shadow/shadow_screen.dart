import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShadowScreen extends StatefulWidget {
  const ShadowScreen({super.key});

  @override
  State<ShadowScreen> createState() => _ShadowScreenState();
}

class _ShadowScreenState extends State<ShadowScreen> {
  static const List<String> _animals = [
    'assets/images/leters_game/abeja.png',
    'assets/images/leters_game/buho.png',
    'assets/images/leters_game/caballo.png',
    'assets/images/leters_game/delfin.png',
    'assets/images/leters_game/elefante.png',
    'assets/images/leters_game/foca.png',
    'assets/images/leters_game/gato.png',
    'assets/images/leters_game/hormiga.png',
    'assets/images/leters_game/iguana.png',
    'assets/images/leters_game/jirafa.png',
    'assets/images/leters_game/koala.png',
    'assets/images/leters_game/leon.png',
    'assets/images/leters_game/mono.png',
    'assets/images/leters_game/oso.png',
    'assets/images/leters_game/perro.png',
    'assets/images/leters_game/raton.png',
    'assets/images/leters_game/sapo.png',
    'assets/images/leters_game/tortuga.png',
    'assets/images/leters_game/vaca.png',
    'assets/images/leters_game/zebra.png',
  ];

  static const Color _shadowColor = Colors.black;
  static const int _shadowsCount = 3;

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  List<String> _shadowImages = [];
  String _targetImage = '';
  final Set<int> _matchedIndices = {};
  int? _wrongIndex;
  bool _showTutorial = true;
  int _tutorialAnimationKey = 0;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    setState(() {
      // Pick 3 random animals
      final shuffled = List<String>.from(_animals)..shuffle(_random);
      final selected = shuffled.take(_shadowsCount).toList();
      _shadowImages = List.from(selected)..shuffle(_random);
      _targetImage = selected[_random.nextInt(selected.length)];
      _matchedIndices.clear();
      _wrongIndex = null;
    });
  }

  void _onShadowAccepted(int index) async {
    if (_shadowImages[index] == _targetImage) {
      setState(() {
        _matchedIndices.add(index);
        _showTutorial = false; // Hide tutorial after first successful match
      });
      await app.playBubblePop();
      _onRoundComplete();
    } else {
      app.playGameSound("assets/sounds/wrong-answer-fail.wav");
      setState(() => _wrongIndex = index);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted && _wrongIndex == index) {
          setState(() => _wrongIndex = null);
        }
      });
    }
  }

  Future<void> _onRoundComplete() async {
    app.playWinSound();
    app.celebrationVisible.value = true;
    await Future.delayed(const Duration(milliseconds: 1500));
    app.celebrationVisible.value = false;
    _startRound();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Obx(
          () => app.celebrationVisible.value
              ? const CelebrationImage()
              : const SizedBox.shrink(),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final shadowSize = min(
                (constraints.maxWidth - 24) / 3,
                constraints.maxHeight * 0.3,
              ).clamp(80.0, 140.0).toDouble();

              return Stack(
                children: [
                  Column(
                    children: [
                      const Spacer(flex: 2),
                      // Top: shadow drop targets
                      _buildShadowsRow(shadowSize),
                      const Spacer(flex: 3),
                      // Bottom: draggable image (same size as shadows)
                      _buildDraggableTarget(shadowSize),
                      const Spacer(flex: 2),
                    ],
                  ),
                  if (_showTutorial) _buildTutorialHand(constraints, shadowSize),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildShadowsRow(double size) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        for (int i = 0; i < _shadowImages.length; i++)
          ElasticIn(
            delay: Duration(milliseconds: i * 120),
            duration: const Duration(milliseconds: 600),
            child: _buildShadowBox(i, size),
          ),
      ],
    );
  }

  Widget _buildShadowBox(int index, double size) {
    final isMatched = _matchedIndices.contains(index);
    final isWrong = _wrongIndex == index;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        _onShadowAccepted(index);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.contains(_targetImage);
        final animalImage = Center(
          child: Image.asset(
            _shadowImages[index],
            width: size * 0.8,
            height: size * 0.8,
            fit: BoxFit.contain,
          ),
        );
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isMatched ? Colors.white : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isWrong
                  ? Colors.red
                  : isMatched
                  ? Colors.green
                  : Colors.grey.shade400,
              width: isWrong ? 6 : (isHovering || isMatched ? 5 : 2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: isMatched
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    animalImage,
                    Positioned(
                      top: 4,
                      right: 4,
                      child: ZoomIn(
                        duration: const Duration(milliseconds: 300),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: Colors.green,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                )
              : ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.grey,
                    BlendMode.srcIn,
                  ),
                  child: animalImage,
                ),
        );
      },
    );
  }

  Widget _buildDraggableTarget(double size) {
    return Draggable<String>(
      data: _targetImage,
      feedback: _buildTargetImage(size),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildTargetImage(size),
      ),
      child: _buildTargetImage(size),
    );
  }

  Widget _buildTargetImage(double size) {
    return Container(
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(size * 0.15),
        border: Border.all(color: _shadowColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        _targetImage,
        width: size * 0.8,
        height: size * 0.8,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildTutorialHand(BoxConstraints constraints, double shadowSize) {
    // Find the index of the correct shadow
    final correctIndex = _shadowImages.indexOf(_targetImage);
    if (correctIndex == -1) return const SizedBox.shrink();

    return TweenAnimationBuilder<double>(
      key: ValueKey(_tutorialAnimationKey),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000),
      curve: Curves.easeInOut,
      onEnd: () async {
        // Wait 0.5 seconds before repeating
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted && _showTutorial) {
          setState(() {
            _tutorialAnimationKey++; // Change key to force rebuild
          });
        }
      },
      builder: (context, t, child) {
        // Calculate positions
        final bottomY = constraints.maxHeight * 0.65; // Bottom image position
        final topY = constraints.maxHeight * 0.25; // Top shadows position
        final centerX = constraints.maxWidth / 2;

        // Target shadow position (centered)
        final targetX = centerX + ((correctIndex - 1) * (shadowSize + 12));

        // Animate from bottom to top
        final currentY = bottomY - (bottomY - topY) * t;
        final currentX = centerX + (targetX - centerX) * t;

        // Hand rotation
        final rotation = t < 0.5 ? -0.3 * t : -0.3 * (1 - t);

        return Positioned(
          left: currentX - 60,
          top: currentY - 60,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: rotation,
              child: Icon(
                Icons.touch_app,
                color: Color(0xFF4CAF50),
                size: 120,
              ),
            ),
          ),
        );
      },
    );
  }
}
