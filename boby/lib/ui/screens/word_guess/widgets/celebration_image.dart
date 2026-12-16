import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class CelebrationImage extends StatefulWidget {
  const CelebrationImage({super.key});

  @override
  State<CelebrationImage> createState() => _CelebrationImageState();
}

class _CelebrationImageState extends State<CelebrationImage> {
  late ConfettiController _confettiController;

  static const List<Color> _colors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 1500),
    );
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Confetti from top-left, angled down-right
        Align(
          alignment: Alignment.topLeft,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: 1.1,
            emissionFrequency: 0.08,
            numberOfParticles: 4,
            gravity: 0.3,
            colors: _colors,
          ),
        ),
        // Confetti from top-right, angled down-left
        Align(
          alignment: Alignment.topRight,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: 2.0,
            emissionFrequency: 0.08,
            numberOfParticles: 4,
            gravity: 0.3,
            colors: _colors,
          ),
        ),
      ],
    );
  }
}
