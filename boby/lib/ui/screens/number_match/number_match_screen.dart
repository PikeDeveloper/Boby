import 'dart:math';

import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NumberMatchScreen extends StatefulWidget {
  const NumberMatchScreen({super.key});

  @override
  State<NumberMatchScreen> createState() => _NumberMatchScreenState();
}

class _NumberMatchScreenState extends State<NumberMatchScreen> {
  static const int _maxNumber = 9;
  static const int _optionsPerRound = 2;
  static const Color _circleColor = Colors.blue;

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<int> _bag = [];
  List<int> _roundNumbers = [];
  List<int> _roundGroups = [];
  final Set<int> _matchedNumbers = {};

  @override
  void initState() {
    super.initState();
    _bag.addAll(List.generate(_maxNumber, (i) => i + 1));
    _bag.shuffle(_random);
    _startRound();
  }

  void _startRound() {
    if (_bag.length < _optionsPerRound) {
      _bag
        ..clear()
        ..addAll(List.generate(_maxNumber, (i) => i + 1))
        ..shuffle(_random);
    }
    setState(() {
      _roundNumbers = List.generate(
        _optionsPerRound,
        (_) => _bag.removeLast(),
      )..sort();
      _roundGroups = List<int>.from(_roundNumbers)..shuffle(_random);
      _matchedNumbers.clear();
    });
  }

  void _onBoxAccepted(int number) async {
    setState(() {
      _matchedNumbers.add(number);
    });
    await app.playBubblePop();

    if (_matchedNumbers.length == _optionsPerRound) {
      _onRoundComplete();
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
                (constraints.maxWidth - 12) / 2,
                constraints.maxHeight * 0.25,
              ).clamp(64.0, 160.0).toDouble();
              final maxCount = _roundNumbers.isEmpty
                  ? 1
                  : _roundNumbers.reduce(max);
              final circleSize = min(
                min(
                  boxSize * 0.6,
                  constraints.maxWidth / (maxCount * 1.25),
                ),
                constraints.maxHeight * 0.1,
              ).clamp(20.0, 60.0).toDouble();

              return Column(
                children: [
                  const Spacer(flex: 2),
                  // Top: number boxes (drop targets)
                  _buildBoxesRow(boxSize),
                  const Spacer(flex: 3),
                  // Bottom: groups of circles (draggables)
                  _buildGroupsWrap(circleSize),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBoxesRow(double boxSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final number in _roundNumbers)
          _buildNumberBox(number, boxSize),
      ],
    );
  }

  Widget _buildNumberBox(int number, double size) {
    final isMatched = _matchedNumbers.contains(number);

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        if (details.data == number) {
          _onBoxAccepted(number);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.contains(number);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isMatched ? _circleColor : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _circleColor,
              width: isHovering || isMatched ? 5 : 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: isMatched
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 48)
                : Text(
                    '$number',
                    style: TextStyle(
                      fontSize: size * 0.5,
                      fontWeight: FontWeight.bold,
                      color: _circleColor,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildGroupsWrap(double circleSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 24,
      runSpacing: 24,
      children: [
        for (final count in _roundGroups)
          if (!_matchedNumbers.contains(count))
            _buildDraggableGroup(count, circleSize),
      ],
    );
  }

  Widget _buildDraggableGroup(int count, double circleSize) {
    final spacing = circleSize * 0.18;
    return Draggable<int>(
      data: count,
      feedback: _buildGroup(count, circleSize, spacing),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildGroup(count, circleSize, spacing),
      ),
      child: _buildGroup(count, circleSize, spacing),
    );
  }

  Widget _buildGroup(int count, double circleSize, double spacing) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing,
        vertical: spacing,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(circleSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < count; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            _buildCircle(circleSize),
          ],
        ],
      ),
    );
  }

  Widget _buildCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _circleColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
