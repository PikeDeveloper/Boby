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

class _SecondaryColor {
  final String name;
  final Color color;
  final List<String> primaries;

  const _SecondaryColor(this.name, this.color, this.primaries);
}

class ColorMatchScreen extends StatefulWidget {
  const ColorMatchScreen({super.key});

  @override
  State<ColorMatchScreen> createState() => _ColorMatchScreenState();
}

class _ColorMatchScreenState extends State<ColorMatchScreen> {
  static const List<_ColorItem> _primaries = [
    _ColorItem('Yellow', Colors.yellow),
    _ColorItem('Blue', Colors.blue),
    _ColorItem('Red', Colors.red),
  ];

  static const List<_SecondaryColor> _allRecipes = [
    _SecondaryColor('Orange', Colors.orange, ['Yellow', 'Red']),
    _SecondaryColor('Green', Colors.green, ['Blue', 'Yellow']),
    _SecondaryColor('Purple', Colors.purple, ['Blue', 'Red']),
    _SecondaryColor('Lime', Color(0xFFAFD54F), ['Yellow', 'Yellow', 'Blue']),
    _SecondaryColor('Brown', Color(0xFF795548), ['Red', 'Blue', 'Yellow']),
    _SecondaryColor(
      'Light Blue',
      Color(0xFF4FC3F7),
      ['Blue', 'Blue', 'Yellow'],
    ),
  ];

  static const int _boxesPerRound = 3;

  final AppController app = Get.find<AppController>();

  final Random _random = Random();
  late List<_SecondaryColor> _recipes;
  late List<List<String>> _added;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    setState(() {
      _recipes = List<_SecondaryColor>.from(_allRecipes)
        ..shuffle(_random);
      _recipes = _recipes.take(_boxesPerRound).toList();
      _added = List.generate(_boxesPerRound, (_) => <String>[]);
      _won = false;
    });
  }

  bool _isBoxComplete(int index) =>
      _added[index].length == _recipes[index].primaries.length;

  int _countOf(int index, String name) =>
      _added[index].where((p) => p == name).length;

  int _neededCount(int index, String name) =>
      _recipes[index].primaries.where((p) => p == name).length;

  void _onBoxAccepted(int boxIndex, _ColorItem item) async {
    final wasComplete = _isBoxComplete(boxIndex);
    setState(() {
      _added[boxIndex].add(item.name);
    });
    await app.playBubblePop();

    if (!wasComplete && _isBoxComplete(boxIndex)) {
      var allDone = true;
      for (var i = 0; i < _recipes.length; i++) {
        if (!_isBoxComplete(i)) {
          allDone = false;
          break;
        }
      }
      if (allDone) _onWin();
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
              ).clamp(44.0, 90.0).toDouble();

              return Column(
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
        for (int i = 0; i < _recipes.length; i++)
          _buildBoxTarget(i, boxSize),
      ],
    );
  }

  Widget _buildBoxTarget(int index, double size) {
    final color = _recipes[index];
    final complete = _isBoxComplete(index);
    final needed = color.primaries;
    final added = _added[index];

    return DragTarget<_ColorItem>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        final name = details.data.name;
        if (_countOf(index, name) < _neededCount(index, name)) {
          _onBoxAccepted(index, details.data);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.any(
          (item) =>
              item != null &&
              _countOf(index, item.name) < _neededCount(index, item.name),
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
              width: isHovering || complete ? 6 : 3,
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      color.name,
                      style: TextStyle(
                        fontSize: size * 0.15,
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
                    SizedBox(height: size * 0.05),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < needed.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _buildPrimaryDot(
                              i < added.length ? added[i] : null,
                              size * 0.15,
                            ),
                          ),
                      ],
                    ),
                  ],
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

  Widget _buildPrimaryDot(String? name, double size) {
    final primary = name == null
        ? null
        : _primaries.firstWhere((p) => p.name == name);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: primary?.color ?? Colors.white.withValues(alpha: 0.35),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
    );
  }

  Widget _buildCirclesRow(double circleSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 30,
      runSpacing: 20,
      children: [
        for (final circle in _primaries)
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
