import 'dart:math';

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
  static final List<_ColorItem> _allColors = [
    _ColorItem('Red', Colors.red),
    _ColorItem('Orange', Colors.orange),
    _ColorItem('Yellow', Colors.yellow),
    _ColorItem('Green', Colors.green),
    _ColorItem('Blue', Colors.blue),
    _ColorItem('Purple', Colors.purple),
  ];

  final AppController app = Get.find<AppController>();

  late List<_ColorItem> _circles;
  final Set<int> _matchedBoxes = {};
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    setState(() {
      _circles = List<_ColorItem>.from(_allColors)..shuffle(Random());
      _matchedBoxes.clear();
      _won = false;
    });
  }

  void _onBoxAccepted(int boxIndex) async {
    setState(() {
      _matchedBoxes.add(boxIndex);
    });
    await app.playBubblePop();

    if (_matchedBoxes.length == _allColors.length) {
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
                (constraints.maxHeight * 0.45 - 20) / 2,
              ).clamp(48.0, 160.0).toDouble();
              final circleSize = min(
                boxSize * 0.7,
                (constraints.maxHeight * 0.38 - 20) / 2,
              ).clamp(36.0, 90.0).toDouble();

              return Column(
                children: [
                  Expanded(
                    flex: 55,
                    child: Center(child: _buildBoxesRow(boxSize)),
                  ),
                  Expanded(
                    flex: 45,
                    child: Center(child: _buildCirclesRow(circleSize)),
                  ),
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
        for (int i = 0; i < _allColors.length; i++)
          _buildBoxTarget(i, boxSize),
      ],
    );
  }

  Widget _buildBoxTarget(int index, double size) {
    final color = _allColors[index];
    final isMatched = _matchedBoxes.contains(index);

    return DragTarget<_ColorItem>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        if (details.data.name == color.name) {
          _onBoxAccepted(index);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.any(
          (item) => item?.name == color.name,
        );
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color.color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white,
              width: isHovering || isMatched ? 6 : 3,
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
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 48)
              : Center(
                  child: Text(
                    color.name,
                    style: TextStyle(
                      fontSize: size * 0.18,
                      fontWeight: FontWeight.bold,
                      color: color.color.computeLuminance() > 0.5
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
        );
      },
    );
  }

  Widget _buildCirclesRow(double circleSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 20,
      children: [
        for (final circle in _circles)
          if (!_matchedBoxes.any((i) => _allColors[i].name == circle.name))
            _buildDraggableCircle(circle, circleSize),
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
}
