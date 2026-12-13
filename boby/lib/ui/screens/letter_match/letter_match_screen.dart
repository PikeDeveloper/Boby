import 'dart:math';

import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _LetterCard {
  final String imagePath;
  final String letter;

  const _LetterCard(this.imagePath, this.letter);
}

class LetterMatchScreen extends StatefulWidget {
  const LetterMatchScreen({super.key});

  @override
  State<LetterMatchScreen> createState() => _LetterMatchScreenState();
}

class _LetterMatchScreenState extends State<LetterMatchScreen> {
  static const List<String> _imagePaths = [
    'assets/images/leters_game/avion.jpeg',
    'assets/images/leters_game/casa.jpeg',
    'assets/images/leters_game/dado.jpeg',
    'assets/images/leters_game/elefante.jpeg',
    'assets/images/leters_game/foca.jpeg',
    'assets/images/leters_game/hipopotamo.jpeg',
    'assets/images/leters_game/iguana.jpeg',
    'assets/images/leters_game/jiaraf.jpeg',
    'assets/images/leters_game/koala.jpeg',
    'assets/images/leters_game/leon.jpeg',
    'assets/images/leters_game/mono.jpeg',
  ];

  static const int _cardsPerRound = 4;

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<_LetterCard> _bag = [];
  List<_LetterCard> _roundCards = [];
  final Set<int> _matchedCards = {};
  String? _currentLetter;

  @override
  void initState() {
    super.initState();
    _bag.addAll(
      _imagePaths.map((path) {
        final name = path.split('/').last.split('.').first;
        return _LetterCard(path, name[0].toUpperCase());
      }),
    );
    _bag.shuffle(_random);
    _startRound();
  }

  void _startRound() {
    if (_bag.length < _cardsPerRound) {
      _bag
        ..clear()
        ..addAll(
          _imagePaths.map((path) {
            final name = path.split('/').last.split('.').first;
            return _LetterCard(path, name[0].toUpperCase());
          }),
        )
        ..shuffle(_random);
    }
    setState(() {
      _roundCards = List.generate(
        _cardsPerRound,
        (_) => _bag.removeLast(),
      );
      _matchedCards.clear();
      _pickNextLetter();
    });
  }

  void _pickNextLetter() {
    final pending = [
      for (int i = 0; i < _roundCards.length; i++)
        if (!_matchedCards.contains(i)) _roundCards[i].letter,
    ]..shuffle(_random);
    _currentLetter = pending.isEmpty ? null : pending.first;
  }

  void _onCardAccepted(int cardIndex) async {
    setState(() {
      _matchedCards.add(cardIndex);
      _pickNextLetter();
    });
    await app.playBubblePop();

    if (_matchedCards.length == _roundCards.length) {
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
              final isWide = constraints.maxWidth > 600;
              final cardSpacing = 12.0;
              final cardWidth = isWide
                  ? (constraints.maxWidth - cardSpacing * 3) / 4
                  : (constraints.maxWidth - cardSpacing) / 2;
              final cardHeight = isWide
                  ? (constraints.maxHeight * 0.5).clamp(140.0, 280.0)
                  : ((constraints.maxHeight * 0.5 - cardSpacing) / 2)
                        .clamp(110.0, 240.0);
              final letterSize =
                  (constraints.maxHeight * 0.22).clamp(90.0, 180.0);

              return Column(
                children: [
                  const Spacer(flex: 2),
                  // Top: photo cards (drop targets)
                  _buildCardsRow(cardWidth, cardHeight, cardSpacing, isWide),
                  const Spacer(flex: 3),
                  // Bottom: letter to drag
                  _buildLetterArea(letterSize),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCardsRow(
    double cardWidth,
    double cardHeight,
    double spacing,
    bool isWide,
  ) {
    if (isWide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < _roundCards.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            _buildCardTarget(i, cardWidth, cardHeight),
          ],
        ],
      );
    }
    // 2x2 grid on narrow screens
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 2; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              _buildCardTarget(i, cardWidth, cardHeight),
            ],
          ],
        ),
        SizedBox(height: spacing),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 2; i < 4; i++) ...[
              if (i > 2) SizedBox(width: spacing),
              _buildCardTarget(i, cardWidth, cardHeight),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCardTarget(int index, double width, double height) {
    final card = _roundCards[index];
    final isMatched = _matchedCards.contains(index);

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => true,
      onAcceptWithDetails: (details) {
        if (details.data == card.letter) {
          _onCardAccepted(index);
        } else {
          app.playGameSound("assets/sounds/wrong-answer-fail.wav");
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.contains(card.letter);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isMatched ? Colors.green : Colors.white,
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(card.imagePath, fit: BoxFit.cover),
                if (isMatched)
                  Container(
                    color: Colors.green.withValues(alpha: 0.35),
                    child: const Center(
                      child: Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLetterArea(double letterSize) {
    if (_currentLetter == null) return const SizedBox.shrink();
    return Center(
      child: Draggable<String>(
        data: _currentLetter!,
        feedback: Image.asset(
          'assets/letters/${_currentLetter!}.png',
          width: letterSize * 1.15,
          height: letterSize * 1.15,
        ),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _buildLetterImage(letterSize),
        ),
        child: _buildLetterImage(letterSize),
      ),
    );
  }

  Widget _buildLetterImage(double size) {
    return Image.asset(
      'assets/letters/${_currentLetter!}.png',
      width: size,
      height: size,
    );
  }
}
