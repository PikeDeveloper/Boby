import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _ColorItem {
  final String name;
  final Color color;

  const _ColorItem(this.name, this.color);
}

class ColorMatchScreen extends StatefulWidget {
  const ColorMatchScreen({super.key});

  @override
  State<ColorMatchScreen> createState() => _ColorMatchScreenState();
}

class _ColorMatchScreenState extends State<ColorMatchScreen> {
  static const List<_ColorItem> _allColors = [
    _ColorItem('Red', Colors.red),
    _ColorItem('Blue', Colors.blue),
    _ColorItem('Yellow', Colors.yellow),
    _ColorItem('Green', Colors.green),
    _ColorItem('Orange', Colors.orange),
    _ColorItem('Purple', Colors.purple),
    _ColorItem('Pink', Color(0xFFFF80AB)),
    _ColorItem('Brown', Color(0xFF795548)),
    _ColorItem('Light Blue', Color(0xFF4FC3F7)),
  ];

  static const int _boxesPerRound = 3;

  final AppController app = Get.find<AppController>();

  final Random _random = Random();
  late List<_ColorItem> _roundColors;
  late List<_ColorItem> _circleColors;
  final Set<String> _matchedColors = {};
  int? _wrongBoxIndex;
  bool _won = false;
  bool _showTutorial = true;
  int _tutorialAnimationKey = 0;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    setState(() {
      final pool = List<_ColorItem>.from(_allColors)..shuffle(_random);
      _roundColors = pool.take(_boxesPerRound).toList();
      _circleColors = List<_ColorItem>.from(_roundColors)..shuffle(_random);
      _matchedColors.clear();
      _wrongBoxIndex = null;
      _won = false;
    });
  }

  bool _isBoxComplete(int index) =>
      _matchedColors.contains(_roundColors[index].name);

  void _onBoxAccepted(int boxIndex, _ColorItem item) async {
    if (_isBoxComplete(boxIndex)) return;
    setState(() {
      _matchedColors.add(item.name);
      _wrongBoxIndex = null;
      _showTutorial = false; // Hide tutorial after first successful match
    });
    await app.playBubblePop();

    if (_matchedColors.length == _roundColors.length) {
      _onWin();
    }
  }

  Future<void> _onWin() async {
    setState(() {
      _won = true;
    });
    app.playWinSound();
    app.celebrationVisible.value = true;
    await Future.delayed(const Duration(seconds: 3));
    app.celebrationVisible.value = false;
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
              final boxSize = min(
                (constraints.maxWidth - 40) / 3,
                (constraints.maxHeight * 0.5 - 20) / 2,
              ).clamp(70.0, 170.0).toDouble();
              final circleSize = min(
                boxSize * 0.65,
                (constraints.maxHeight * 0.35 - 20) / 3,
              ).clamp(48.0, 96.0).toDouble();

              return Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        flex: 58,
                        child: Center(child: _buildBoxesRow(boxSize)),
                      ),
                      Expanded(
                        flex: 42,
                        child: Center(child: _buildCirclesRow(circleSize)),
                      ),
                    ],
                  ),
                  if (_showTutorial) _buildTutorialHand(constraints, boxSize, circleSize),
                ],
              );
            },
          ),
        ),
        if (_won) _buildWinOverlay(),
      ],
    );
  }

  Widget _buildBoxesRow(double boxSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 20,
      children: [
        for (int i = 0; i < _roundColors.length; i++)
          _buildBoxTarget(i, boxSize),
      ],
    );
  }

  Widget _buildBoxTarget(int index, double size) {
    final item = _roundColors[index];
    final complete = _isBoxComplete(index);
    final isWrong = _wrongBoxIndex == index;

    return DragTarget<_ColorItem>(
      onWillAcceptWithDetails: (_) => !complete,
      onAcceptWithDetails: (details) {
        if (details.data.name == item.name) {
          _onBoxAccepted(index, details.data);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
          setState(() => _wrongBoxIndex = index);
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted && _wrongBoxIndex == index) {
              setState(() => _wrongBoxIndex = null);
            }
          });
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering =
            !complete && candidateData.any((c) => c?.name == item.name);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: item.color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isWrong ? Colors.red.shade900 : Colors.white,
              width: isWrong || isHovering || complete ? 6 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: size * 0.17,
                    fontWeight: FontWeight.bold,
                    color: item.color.computeLuminance() > 0.5
                        ? Colors.black87
                        : Colors.white,
                    shadows: const [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ),
              if (complete)
                Positioned(
                  top: 4,
                  right: 4,
                  child: ZoomIn(
                    duration: const Duration(milliseconds: 400),
                    child: Container(
                      width: size * 0.3,
                      height: size * 0.3,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.green,
                        size: 28,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCirclesRow(double circleSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 30,
      runSpacing: 20,
      children: [
        for (final circle in _circleColors)
          _matchedColors.contains(circle.name)
              ? SizedBox(width: circleSize, height: circleSize)
              : _buildDraggableCircle(circle, circleSize),
      ],
    );
  }

  Widget _buildDraggableCircle(_ColorItem item, double size) {
    return Draggable<_ColorItem>(
      data: item,
      feedback: _buildCircle(item, size * 1.15),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildCircle(item, size),
      ),
      child: _buildCircle(item, size),
    );
  }

  Widget _buildCircle(_ColorItem item, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: item.color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildWinOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.green, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'You did it!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _resetGame,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Play again', style: TextStyle(fontSize: 20)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialHand(BoxConstraints constraints, double boxSize, double circleSize) {
    // Find the first unmatched circle
    final targetCircle = _circleColors.firstWhere(
      (c) => !_matchedColors.contains(c.name),
      orElse: () => _circleColors[0],
    );
    final targetBoxIndex = _roundColors.indexWhere((c) => c.name == targetCircle.name);
    final targetCircleIndex = _circleColors.indexWhere((c) => c.name == targetCircle.name);
    if (targetBoxIndex == -1 || targetCircleIndex == -1) return const SizedBox.shrink();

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
        final bottomY = constraints.maxHeight * 0.75; // Bottom circles position
        final topY = constraints.maxHeight * 0.25; // Top boxes position
        final centerX = constraints.maxWidth / 2;

        // Target box position (3 boxes with spacing)
        final targetX = centerX + ((targetBoxIndex - 1) * (boxSize + 20));

        // Circle position (with spacing 30)
        final circleSpacing = 30;
        // Approximate circle position based on index
        final circleX = centerX + ((targetCircleIndex - 1) * (circleSize + circleSpacing));

        // Animate from circle position to target box
        final currentY = bottomY - (bottomY - topY) * t;
        final currentX = circleX + (targetX - circleX) * t;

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
