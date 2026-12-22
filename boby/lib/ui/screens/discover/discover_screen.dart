import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _DiscoverAnimal {
  final String imagePath;
  final String name;

  const _DiscoverAnimal(this.imagePath, this.name);
}

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const List<_DiscoverAnimal> _animals = [
    _DiscoverAnimal('assets/images/leters_game/abeja.jpeg', 'Bee'),
    _DiscoverAnimal('assets/images/leters_game/buho.jpeg', 'Owl'),
    _DiscoverAnimal('assets/images/leters_game/caballo.jpeg', 'Horse'),
    _DiscoverAnimal('assets/images/leters_game/delfin.jpeg', 'Dolphin'),
    _DiscoverAnimal('assets/images/leters_game/elefante.jpeg', 'Elephant'),
    _DiscoverAnimal('assets/images/leters_game/foca.jpeg', 'Seal'),
    _DiscoverAnimal('assets/images/leters_game/gato.jpeg', 'Cat'),
    _DiscoverAnimal('assets/images/leters_game/hormiga.jpeg', 'Ant'),
    _DiscoverAnimal('assets/images/leters_game/iguana.jpeg', 'Iguana'),
    _DiscoverAnimal('assets/images/leters_game/jirafa.jpeg', 'Giraffe'),
    _DiscoverAnimal('assets/images/leters_game/koala.jpeg', 'Koala'),
    _DiscoverAnimal('assets/images/leters_game/leon.jpeg', 'Lion'),
    _DiscoverAnimal('assets/images/leters_game/mono.jpeg', 'Monkey'),
    _DiscoverAnimal('assets/images/leters_game/oso.jpeg', 'Bear'),
    _DiscoverAnimal('assets/images/leters_game/perro.jpeg', 'Dog'),
    _DiscoverAnimal('assets/images/leters_game/raton.jpeg', 'Mouse'),
    _DiscoverAnimal('assets/images/leters_game/sapo.jpeg', 'Frog'),
    _DiscoverAnimal('assets/images/leters_game/tortuga.jpeg', 'Turtle'),
    _DiscoverAnimal('assets/images/leters_game/vaca.jpeg', 'Cow'),
    _DiscoverAnimal('assets/images/leters_game/zebra.jpeg', 'Zebra'),
  ];

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<_DiscoverAnimal> _bag = [];
  late _DiscoverAnimal _currentAnimal;
  List<String> _options = [];
  final List<List<Offset>> _strokes = [];
  int _wipeVersion = 0;
  int _roundNumber = 0;
  bool _won = false;
  String? _wrongOption;
  String? _correctOption;

  @override
  void initState() {
    super.initState();
    _refillBag();
    _startRound();
  }

  void _refillBag() {
    _bag
      ..clear()
      ..addAll(_animals)
      ..shuffle(_random);
  }

  void _startRound() {
    if (_bag.isEmpty) {
      _refillBag();
    }
    final nextAnimal = _bag.removeLast();
    final distractors = _animals
        .where((a) => a.name != nextAnimal.name)
        .toList();
    final distractor = distractors[_random.nextInt(distractors.length)];
    final opts = [nextAnimal.name, distractor.name]..shuffle(_random);

    setState(() {
      _roundNumber++;
      _currentAnimal = nextAnimal;
      _options = opts;
      _strokes.clear();
      _wipeVersion = 0;
      _won = false;
      _wrongOption = null;
      _correctOption = null;
    });
  }

  void _startStroke(Offset localPosition, Size areaSize) {
    if (_won) return;
    final clamped = _clampOffset(localPosition, areaSize);
    setState(() {
      _strokes.add([clamped]);
      _wipeVersion++;
    });
  }

  void _extendStroke(Offset localPosition, Size areaSize) {
    if (_won || _strokes.isEmpty) return;
    final clamped = _clampOffset(localPosition, areaSize);
    final current = _strokes.last;
    if (current.isEmpty || (current.last - clamped).distance >= 4.0) {
      setState(() {
        current.add(clamped);
        _wipeVersion++;
      });
    }
  }

  Offset _clampOffset(Offset pos, Size size) {
    return Offset(
      pos.dx.clamp(0.0, size.width),
      pos.dy.clamp(0.0, size.height),
    );
  }

  Future<void> _onOptionTap(String chosenName) async {
    if (_won) return;
    if (chosenName == _currentAnimal.name) {
      setState(() {
        _won = true;
        _correctOption = chosenName;
        _wrongOption = null;
      });
      final completedRound = _roundNumber;
      await app.playBubblePop();
      app.playWinSound();
      app.celebrationVisible.value = true;
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted && _roundNumber == completedRound) {
        app.celebrationVisible.value = false;
        _startRound();
      }
    } else {
      app.playGameSound("assets/sounds/wrong-answer-fail.wav");
      setState(() => _wrongOption = chosenName);
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted && _wrongOption == chosenName) {
          setState(() => _wrongOption = null);
        }
      });
    }
  }

  void _goToNextAnimal() {
    app.playMenuSound("assets/sounds/bubble-pop.wav");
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
              final maxW = constraints.maxWidth;
              final maxH = constraints.maxHeight;
              final cardSize = min(maxW * 0.86, maxH * 0.50).clamp(170.0, 360.0);
              final brushRadius = (cardSize * 0.055).clamp(12.0, 20.0);
              final buttonWidth = ((maxW - 48) / 2).clamp(120.0, 210.0);

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  // Soft pastel prompt pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F4FE),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFF81C7EC),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFF21648A),
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Wipe to Discover!',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF21648A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Misty window card
                  ElasticIn(
                    key: ValueKey('discover_card_$_roundNumber'),
                    duration: const Duration(milliseconds: 450),
                    child: Container(
                      width: cardSize,
                      height: cardSize,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: _won
                              ? const Color(0xFF81C784)
                              : const Color(0xFF9ED5EA),
                          width: 5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.14),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Image.asset(
                                _currentAnimal.imagePath,
                                fit: BoxFit.contain,
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: _won ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 350),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapDown: (details) => _startStroke(
                                  details.localPosition,
                                  Size.square(cardSize),
                                ),
                                onPanStart: (details) => _startStroke(
                                  details.localPosition,
                                  Size.square(cardSize),
                                ),
                                onPanUpdate: (details) => _extendStroke(
                                  details.localPosition,
                                  Size.square(cardSize),
                                ),
                                child: CustomPaint(
                                  size: Size.square(cardSize),
                                  painter: _MistPainter(
                                    strokes: _strokes,
                                    brushRadius: brushRadius,
                                    repaintVersion: _wipeVersion,
                                  ),
                                ),
                              ),
                            ),
                            if (_strokes.isEmpty && !_won)
                              Positioned(
                                bottom: 14,
                                left: 0,
                                right: 0,
                                child: IgnorePointer(
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.92,
                                        ),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.12,
                                            ),
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.swipe_rounded,
                                        color: Color(0xFF21648A),
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Next arrow button below the animal card
                  GestureDetector(
                    onTap: _goToNextAnimal,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE3F4FE), Color(0xFFCBE9FC)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF81C7EC),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF21648A),
                        size: 28,
                      ),
                    ),
                  ),
                  const Spacer(flex: 1),
                  // Two pastel answer buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < _options.length; i++) ...[
                        if (i > 0) const SizedBox(width: 16),
                        _buildOptionButton(_options[i], buttonWidth),
                      ],
                    ],
                  ),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOptionButton(String label, double width) {
    final isCorrect = _correctOption == label;
    final isWrong = _wrongOption == label;

    final Color topColor;
    final Color bottomColor;
    final Color borderColor;
    final Color textColor;

    if (isCorrect) {
      topColor = const Color(0xFFE5F7E8);
      bottomColor = const Color(0xFFCDEFD3);
      borderColor = const Color(0xFF66BB6A);
      textColor = const Color(0xFF2E7D32);
    } else if (isWrong) {
      topColor = const Color(0xFFFFE5E5);
      bottomColor = const Color(0xFFFFD0D0);
      borderColor = const Color(0xFFEF9A9A);
      textColor = const Color(0xFFB71C1C);
    } else {
      topColor = const Color(0xFFE3F4FE);
      bottomColor = const Color(0xFFCBE9FC);
      borderColor = const Color(0xFF81C7EC);
      textColor = const Color(0xFF21648A);
    }

    return GestureDetector(
      onTap: () => _onOptionTap(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            colors: [topColor, bottomColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border.all(color: borderColor, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCorrect) ...[
              Icon(Icons.check_circle_rounded, color: textColor, size: 22),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MistPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final double brushRadius;
  final int repaintVersion;

  _MistPainter({
    required this.strokes,
    required this.brushRadius,
    required this.repaintVersion,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());

    // Fully opaque frosted misty glass background so the animal is hidden until wiped
    final mistPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFD4EAF2),
          Color(0xFFAECFD9),
          Color(0xFF8CB4C4),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    canvas.drawRect(rect, mistPaint);

    // Subtle glass shine streaks
    final streakPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height * 0.45),
      Offset(size.width, size.height * 0.12),
      streakPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.54),
      Offset(size.width, size.height * 0.21),
      streakPaint,
    );

    // Deterministic condensation droplets
    final rng = Random(42);
    final dropPaint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (int i = 0; i < 42; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height;
      final r = 1.2 + rng.nextDouble() * 2.2;
      canvas.drawCircle(Offset(dx, dy), r, dropPaint);
    }

    // Soft feathered eraser mask composited via dstOut on its own layer.
    // Using BlendMode.clear directly with MaskFilter.blur produces hard square
    // bounding-box artifacts on Impeller (and clear ignores blur alpha).
    canvas.saveLayer(rect, Paint()..blendMode = BlendMode.dstOut);

    final softMaskPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = brushRadius * 2.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final coreMaskPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = brushRadius * 1.6;

    final dotSoftMaskPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final dotCoreMaskPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, brushRadius, dotSoftMaskPaint);
        canvas.drawCircle(stroke.first, brushRadius * 0.8, dotCoreMaskPaint);
      } else {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, softMaskPaint);
        canvas.drawPath(path, coreMaskPaint);
      }
    }

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MistPainter oldDelegate) =>
      oldDelegate.repaintVersion != repaintVersion ||
      oldDelegate.brushRadius != brushRadius;
}
