import 'dart:async';
import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';

class _LetterCard {
  final String imagePath;
  final String letter;
  final String word;
  final String? soundPath;

  const _LetterCard(this.imagePath, this.letter, this.word, {this.soundPath});
}

// English word mappings for Spanish animal images
const Map<String, String> _englishWords = {
  'abeja': 'BEE',
  'buho': 'OWL',
  'caballo': 'HORSE',
  'delfin': 'DOLPHIN',
  'elefante': 'ELEPHANT',
  'foca': 'SEAL',
  'gato': 'CAT',
  'hormiga': 'ANT',
  'iguana': 'IGUANA',
  'jirafa': 'GIRAFFE',
  'koala': 'KOALA',
  'leon': 'LION',
  'mono': 'MONKEY',
  'oso': 'BEAR',
  'perro': 'DOG',
  'raton': 'MOUSE',
  'sapo': 'TOAD',
  'tortuga': 'TURTLE',
  'vaca': 'COW',
  'zebra': 'ZEBRA',
};

class LetterMatchScreen extends StatefulWidget {
  const LetterMatchScreen({super.key});

  @override
  State<LetterMatchScreen> createState() => _LetterMatchScreenState();
}

class _LetterMatchScreenState extends State<LetterMatchScreen> {
  static const List<String> _imagePaths = [
    'assets/images/leters_game/abeja.jpeg',
    'assets/images/leters_game/buho.jpeg',
    'assets/images/leters_game/caballo.jpeg',
    'assets/images/leters_game/delfin.jpeg',
    'assets/images/leters_game/elefante.jpeg',
    'assets/images/leters_game/foca.jpeg',
    'assets/images/leters_game/gato.jpeg',
    'assets/images/leters_game/hormiga.jpeg',
    'assets/images/leters_game/iguana.jpeg',
    'assets/images/leters_game/jirafa.jpeg',
    'assets/images/leters_game/koala.jpeg',
    'assets/images/leters_game/leon.jpeg',
    'assets/images/leters_game/mono.jpeg',
    'assets/images/leters_game/oso.jpeg',
    'assets/images/leters_game/perro.jpeg',
    'assets/images/leters_game/raton.jpeg',
    'assets/images/leters_game/sapo.jpeg',
    'assets/images/leters_game/tortuga.jpeg',
    'assets/images/leters_game/vaca.jpeg',
    'assets/images/leters_game/zebra.jpeg',
  ];

  int? _playingCardIndex;
  StreamSubscription<PlayerState>? _currentSoundSubscription;
  bool _showTutorial = true;
  int _tutorialAnimationKey = 0;

  static const Map<String, String> _animalSounds = {
    'abeja': 'assets/sounds/animals_and_objets/abeja.wav',
    'buho': 'assets/sounds/animals_and_objets/buho.wav',
    'caballo': 'assets/sounds/animals_and_objets/caballo.wav',
    'delfin': 'assets/sounds/animals_and_objets/delfin.mp3',
    'elefante': 'assets/sounds/animals_and_objets/elefante.wav',
    'foca': 'assets/sounds/animals_and_objets/foca.wav',
    'gato': 'assets/sounds/animals_and_objets/gato.mp3',
    'hormiga': 'assets/sounds/animals_and_objets/hormiga.wav',
    'iguana': 'assets/sounds/animals_and_objets/iguana.wav',
    'jirafa': 'assets/sounds/animals_and_objets/jirafa.wav',
    'koala': 'assets/sounds/animals_and_objets/koala.wav',
    'leon': 'assets/sounds/animals_and_objets/leon.wav',
    'mono': 'assets/sounds/animals_and_objets/mono.wav',
    'oso': 'assets/sounds/animals_and_objets/oso.wav',
    'perro': 'assets/sounds/animals_and_objets/perro.wav',
    'raton': 'assets/sounds/animals_and_objets/raton.wav',
    'sapo': 'assets/sounds/animals_and_objets/sapo.mp3',
    'tortuga': 'assets/sounds/animals_and_objets/tortuga.wav',
    'vaca': 'assets/sounds/animals_and_objets/vaca.wav',
    'zebra': 'assets/sounds/animals_and_objets/zebra.wav',
  };

  static const int _cardsPerRound = 4;

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<_LetterCard> _bag = [];
  List<_LetterCard> _roundCards = [];
  final Set<int> _matchedCards = {};
  int? _wrongCardIndex;
  String? _currentLetter;

  _LetterCard _buildCard(String path) {
    final name = path.split('/').last.split('.').first;
    final soundPath = _animalSounds[name];
    final englishWord = _englishWords[name] ?? name.toUpperCase();
    return _LetterCard(path, englishWord[0], englishWord, soundPath: soundPath);
  }

  @override
  void initState() {
    super.initState();
    _bag.addAll(_imagePaths.map(_buildCard));
    _bag.shuffle(_random);
    _startRound();
    // Preload animal sounds in background
    _preloadAnimalSounds();
  }

  @override
  void dispose() {
    _currentSoundSubscription?.cancel();
    super.dispose();
  }

  void _preloadAnimalSounds() {
    final soundPaths = _animalSounds.values.toList();
    app.preloadAnimalSounds(soundPaths);
  }

  void _resetSoundIcon() {
    if (mounted) {
      setState(() {
        _playingCardIndex = null;
      });
    }
  }

  void _startRound() {
    if (_bag.length < _cardsPerRound) {
      _bag
        ..clear()
        ..addAll(_imagePaths.map(_buildCard))
        ..shuffle(_random);
    }
    setState(() {
      _roundCards = List.generate(
        _cardsPerRound,
        (_) => _bag.removeLast(),
      );
      _matchedCards.clear();
      _wrongCardIndex = null;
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
      _showTutorial = false; // Hide tutorial after first successful match
    });
    _resetSoundIcon();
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

              return Stack(
                children: [
                  Column(
                    children: [
                      const Spacer(flex: 2),
                      // Top: photo cards (drop targets)
                      _buildCardsRow(cardWidth, cardHeight, cardSpacing, isWide),
                      const Spacer(flex: 3),
                      // Bottom: letter to drag
                      _buildLetterArea(letterSize),
                      const Spacer(flex: 2),
                    ],
                  ),
                  if (_showTutorial)
                    _buildTutorialHand(
                      constraints,
                      cardWidth,
                      cardHeight,
                      cardSpacing,
                      letterSize,
                      isWide,
                    ),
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
    final isWrong = _wrongCardIndex == index;

    return ElasticIn(
      delay: Duration(milliseconds: index * 120),
      duration: const Duration(milliseconds: 600),
      child: GestureDetector(
        onTap: () async {
          if (card.soundPath != null) {
            // Cancel previous sound subscription
            await _currentSoundSubscription?.cancel();

            setState(() {
              _playingCardIndex = index;
            });

            // Get the audio player for this specific sound
            final player = app.getAudioPlayer(card.soundPath!);
            if (player != null) {
              // Listen for completion on the specific player
              _currentSoundSubscription = player.playerStateStream.listen((state) {
                if (state.processingState == ProcessingState.completed) {
                  if (mounted) {
                    setState(() {
                      _playingCardIndex = null;
                    });
                  }
                }
              });
            }

            // Play the sound
            await app.playGameSound(card.soundPath!);
          }
        },
        child: DragTarget<String>(
        onWillAcceptWithDetails: (_) => true,
        onAcceptWithDetails: (details) {
          if (details.data == card.letter) {
            _onCardAccepted(index);
          } else {
            app.playGameSound("assets/sounds/wrong-answer-fail.wav");
            setState(() => _wrongCardIndex = index);
            Future.delayed(const Duration(milliseconds: 400), () {
              if (mounted && _wrongCardIndex == index) {
                setState(() => _wrongCardIndex = null);
              }
            });
          }
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.contains(card.letter);
          return _MatchHop(
            animate: isMatched,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: width,
              height: height,
              padding: EdgeInsets.all(
                isWrong ? 6 : (isHovering || isMatched ? 5 : 4),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isWrong
                    ? Colors.red
                    : isMatched
                    ? Colors.green
                    : null,
                gradient: (isWrong || isMatched)
                    ? null
                    : const LinearGradient(
                        colors: [
                          Color(0xFF2196F3),
                          Color(0xFFF44336),
                          Color(0xFF2196F3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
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
                    if (_playingCardIndex == index)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.volume_up_rounded,
                            color: Color(0xFF4CAF50),
                            size: 20,
                          ),
                        ),
                      ),
                    if (isMatched) ...[
                      Center(
                        child: ZoomIn(
                          duration: const Duration(milliseconds: 400),
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: _buildWordStrip(card.word, width, height),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
        ),
      ),
    );
  }

  Widget _buildWordStrip(String word, double cardWidth, double cardHeight) {
    final letters = word.split('');
    // Letter PNGs are ~0.92 wide per unit of height. Size them so that
    // 7 letters always fit within the card width, for every word.
    final letterHeight = ((cardWidth - 24) / (7 * 0.95))
        .clamp(12.0, cardHeight * 0.4)
        .toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final ch in letters)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Image.asset(
                  'assets/letters_2/$ch.png',
                  height: letterHeight,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLetterArea(double letterSize) {
    if (_currentLetter == null) return const SizedBox.shrink();
    return Center(
      child: ElasticIn(
        key: ValueKey(_currentLetter),
        duration: const Duration(milliseconds: 500),
        child: Draggable<String>(
        data: _currentLetter!,
        feedback: Image.asset(
          'assets/letters_2/${_currentLetter!}.png',
          width: letterSize * 1.15,
          height: letterSize * 1.15,
        ),
        childWhenDragging: Opacity(
          opacity: 0.3,
          child: _buildLetterImage(letterSize),
        ),
        child: _buildLetterImage(letterSize),
        ),
      ),
    );
  }

  Widget _buildLetterImage(double size) {
    return Image.asset(
      'assets/letters_2/${_currentLetter!}.png',
      width: size,
      height: size,
    );
  }

  Widget _buildTutorialHand(
    BoxConstraints constraints,
    double cardWidth,
    double cardHeight,
    double cardSpacing,
    double letterSize,
    bool isWide,
  ) {
    // Find the index of the card that matches the current letter
    final correctIndex = _roundCards.indexWhere((card) => card.letter == _currentLetter);
    if (correctIndex == -1 || _currentLetter == null) return const SizedBox.shrink();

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
        // Compute exact layout positions matching the Column + Spacer(2, 3, 2)
        final cardsAreaHeight =
            isWide ? cardHeight : (cardHeight * 2 + cardSpacing);
        final freeSpace =
            (constraints.maxHeight - cardsAreaHeight - letterSize)
                .clamp(0.0, double.infinity);
        final cardsTop = freeSpace * (2 / 7);
        final letterTop = cardsTop + cardsAreaHeight + freeSpace * (3 / 7);

        final bottomY = letterTop + letterSize / 2;
        final centerX = constraints.maxWidth / 2;

        // Target card center position
        final double targetX;
        final double targetY;
        if (isWide) {
          targetX = centerX + ((correctIndex - 1.5) * (cardWidth + cardSpacing));
          targetY = cardsTop + cardHeight / 2;
        } else {
          // 2x2 grid: account for both column and row
          final col = correctIndex % 2;
          final row = correctIndex ~/ 2;
          targetX = centerX + ((col - 0.5) * (cardWidth + cardSpacing));
          targetY = cardsTop + row * (cardHeight + cardSpacing) + cardHeight / 2;
        }

        // Animate from letter center to target card center
        final currentY = bottomY - (bottomY - targetY) * t;
        final currentX = centerX + (targetX - centerX) * t;

        // Hand rotation
        final rotation = t < 0.5 ? -0.3 * t : -0.3 * (1 - t);

        return Positioned(
          left: currentX - 50,
          top: currentY - 17,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: rotation,
              child: const Icon(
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

class _MatchHop extends StatelessWidget {
  final bool animate;
  final Widget child;

  const _MatchHop({required this.animate, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 460),
      curve: Curves.linear,
      builder: (context, t, child) {
        final double dy;
        final double scale;
        if (t <= 0.65) {
          final arc = sin((t / 0.65) * pi);
          dy = -14.0 * arc;
          scale = 1.0 + 0.05 * arc;
        } else {
          final settle = sin(((t - 0.65) / 0.35) * pi);
          dy = -4.0 * settle;
          scale = 1.0 + 0.015 * settle;
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
