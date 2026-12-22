import 'dart:math';

import 'package:animate_do/animate_do.dart';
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
  static const Color _circleColor = Colors.blue;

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
    'assets/images/leters_game/jiaraf.png',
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

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  List<int> _roundNumbers = [];
  List<int> _roundGroups = [];
  List<String> _roundAnimals = [];
  final Set<int> _matchedNumbers = {};
  int? _wrongNumber;
  bool _showTutorial = true;
  int _tutorialAnimationKey = 0;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    setState(() {
      // One animal group per round; its count is the correct answer
      final count = _random.nextInt(_maxNumber) + 1;
      int distractor;
      do {
        distractor = _random.nextInt(_maxNumber) + 1;
      } while (distractor == count);
      _roundNumbers = [count, distractor]..shuffle(_random);
      _roundGroups = [count];
      _roundAnimals = [_animals[_random.nextInt(_animals.length)]];
      _matchedNumbers.clear();
    });
  }

  void _onBoxAccepted(int number) async {
    setState(() {
      _matchedNumbers.add(number);
      _showTutorial = false; // Hide tutorial after first successful match
    });
    await app.playBubblePop();

    if (_matchedNumbers.isNotEmpty) {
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
                (constraints.maxWidth - 12) / 2,
                constraints.maxHeight * 0.25,
              ).clamp(64.0, 160.0).toDouble();
              final groupSize = min(
                (constraints.maxWidth - 48) / 2,
                constraints.maxHeight * 0.4,
              ).clamp(90.0, 240.0).toDouble();

              return Stack(
                children: [
                  Column(
                    children: [
                      const Spacer(flex: 2),
                      // Top: number boxes (drop targets)
                      _buildBoxesRow(boxSize),
                      const Spacer(flex: 3),
                      // Bottom: dice groups (draggables)
                      _buildGroupsWrap(groupSize),
                      const Spacer(flex: 2),
                    ],
                  ),
                  if (_showTutorial) _buildTutorialHand(constraints, boxSize),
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
        for (int i = 0; i < _roundNumbers.length; i++)
          ElasticIn(
            delay: Duration(milliseconds: i * 120),
            duration: const Duration(milliseconds: 600),
            child: _buildNumberBox(_roundNumbers[i], boxSize),
          ),
      ],
    );
  }

  Widget _buildNumberBox(int number, double size) {
    final isMatched = _matchedNumbers.contains(number);
    final isWrong = _wrongNumber == number;

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        if (details.data == number) {
          _onBoxAccepted(number);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
          setState(() => _wrongNumber = number);
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted && _wrongNumber == number) {
              setState(() => _wrongNumber = null);
            }
          });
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
              color: isWrong ? Colors.red : _circleColor,
              width: isWrong ? 6 : (isHovering || isMatched ? 5 : 3),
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
                ? ZoomIn(
                    duration: const Duration(milliseconds: 400),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  )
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

  // Dice pip layouts on a 3x3 grid (index = row * 3 + col)
  static const Map<int, List<int>> _pipLayouts = {
    1: [4],
    2: [0, 8],
    3: [0, 4, 8],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
    7: [0, 2, 3, 4, 5, 6, 8],
    8: [0, 1, 2, 3, 5, 6, 7, 8],
    9: [0, 1, 2, 3, 4, 5, 6, 7, 8],
  };

  Widget _buildGroupsWrap(double groupSize) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 32,
      runSpacing: 32,
      children: [
        for (int i = 0; i < _roundGroups.length; i++)
          if (!_matchedNumbers.contains(_roundGroups[i]))
            ElasticIn(
              delay: Duration(milliseconds: 300 + i * 150),
              duration: const Duration(milliseconds: 600),
              child: _buildDraggableGroup(
                _roundGroups[i],
                groupSize,
                _roundAnimals[i],
              ),
            ),
      ],
    );
  }

  Widget _buildDraggableGroup(
    int count,
    double groupSize,
    String animal,
  ) {
    return Draggable<int>(
      data: count,
      feedback: _buildGroup(count, groupSize, animal),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildGroup(count, groupSize, animal),
      ),
      child: _buildGroup(count, groupSize, animal),
    );
  }

  Widget _buildGroup(int count, double groupSize, String animal) {
    final cell = groupSize / 3;
    final animalSize = cell * 0.85;
    final pips = _pipLayouts[count] ?? _pipLayouts[9]!;

    return Container(
      padding: EdgeInsets.all(groupSize * 0.08),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(groupSize * 0.18),
        border: Border.all(color: _circleColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox(
        width: groupSize,
        height: groupSize,
        child: Stack(
          children: [
            for (final pos in pips)
              Positioned(
                left: (pos % 3) * cell + (cell - animalSize) / 2,
                top: (pos ~/ 3) * cell + (cell - animalSize) / 2,
                child: Image.asset(
                  animal,
                  width: animalSize,
                  height: animalSize,
                  fit: BoxFit.contain,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutorialHand(BoxConstraints constraints, double boxSize) {
    // The correct number is _roundGroups[0]
    final correctNumber = _roundGroups[0];
    final correctIndex = _roundNumbers.indexOf(correctNumber);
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
        final bottomY = constraints.maxHeight * 0.65; // Bottom groups position
        final topY = constraints.maxHeight * 0.25; // Top boxes position
        final centerX = constraints.maxWidth / 2;

        // Target box position (centered, 2 boxes with spacing)
        final targetX = centerX + ((correctIndex - 0.5) * (boxSize + 12));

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
