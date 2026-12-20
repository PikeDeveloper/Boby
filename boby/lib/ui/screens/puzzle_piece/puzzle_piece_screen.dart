import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PuzzlePieceScreen extends StatefulWidget {
  const PuzzlePieceScreen({super.key});

  @override
  State<PuzzlePieceScreen> createState() => _PuzzlePieceScreenState();
}

class _PuzzlePieceScreenState extends State<PuzzlePieceScreen> {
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

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<String> _bag = [];
  String? _currentImage;
  final Set<int> _placedPieces = {};
  final List<int> _shuffledPieceIndices = [0, 1, 2, 3];

  @override
  void initState() {
    super.initState();
    _bag.addAll(_imagePaths);
    _bag.shuffle(_random);
    _startRound();
  }

  void _startRound() {
    if (_bag.isEmpty) {
      _bag.addAll(_imagePaths);
      _bag.shuffle(_random);
    }
    setState(() {
      _currentImage = _bag.removeLast();
      _placedPieces.clear();
      _shuffledPieceIndices.shuffle(_random);
    });
  }

  void _onPieceAccepted(int pieceIndex, int slotIndex) async {
    if (_placedPieces.contains(slotIndex)) return;

    if (pieceIndex == slotIndex) {
      setState(() {
        _placedPieces.add(slotIndex);
      });
      await app.playBubblePop();

      if (_placedPieces.length == 4) {
        _onRoundComplete();
      }
    } else {
      app.playGameSound("assets/sounds/wrong-answer-fail.wav");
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
              final gridSize = isWide
                  ? (constraints.maxWidth * 0.6).clamp(200.0, 400.0)
                  : (constraints.maxWidth * 0.72).clamp(155.0, 300.0);
              final pieceSize = gridSize / 2;
              final bottomPieceSize = isWide
                  ? (constraints.maxWidth * 0.12).clamp(60.0, 100.0)
                  : (constraints.maxWidth * 0.18).clamp(55.0, 90.0);

              return Column(
                children: [
                  const Spacer(flex: 2),
                  const Text(
                    'Piece by piece. Drag a piece to its place.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildPuzzleGrid(gridSize, pieceSize),
                  const Spacer(flex: 3),
                  _buildPiecesRow(bottomPieceSize),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPuzzleGrid(double gridSize, double pieceSize) {
    return Container(
      width: gridSize,
      height: gridSize,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildGridSlot(0, pieceSize),
              _buildGridSlot(1, pieceSize),
            ],
          ),
          Row(
            children: [
              _buildGridSlot(2, pieceSize),
              _buildGridSlot(3, pieceSize),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridSlot(int slotIndex, double size) {
    final isPlaced = _placedPieces.contains(slotIndex);

    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !isPlaced,
      onAcceptWithDetails: (details) {
        _onPieceAccepted(details.data, slotIndex);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.contains(slotIndex);
        return Container(
          width: size,
          height: size,
          margin: EdgeInsets.zero,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isHovering
                  ? Colors.yellow
                  : Colors.white.withValues(alpha: 0.3),
              width: isHovering ? 3 : 1,
            ),
          ),
          child: isPlaced
              ? _buildImagePiece(slotIndex, size)
              : Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      fontSize: size * 0.4,
                      color: Colors.white.withValues(alpha: 0.3),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildImagePiece(int pieceIndex, double size) {
    if (_currentImage == null) return const SizedBox.shrink();

    final row = pieceIndex ~/ 2;
    final col = pieceIndex % 2;

    return ClipRect(
      child: SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: size * 2,
          maxHeight: size * 2,
          child: Transform.translate(
            offset: Offset(-size * col, -size * row),
            child: Image.asset(
              _currentImage!,
              width: size * 2,
              height: size * 2,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPiecesRow(double pieceSize) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          _buildPieceButton(i, pieceSize),
        ],
      ],
    );
  }

  Widget _buildPieceButton(int originalIndex, double size) {
    final shuffledIndex = _shuffledPieceIndices.indexOf(originalIndex);
    final isPlaced = _placedPieces.contains(originalIndex);

    return ElasticIn(
      delay: Duration(milliseconds: shuffledIndex * 100),
      duration: const Duration(milliseconds: 500),
      child: isPlaced
          ? Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.green,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  color: Colors.green.withValues(alpha: 0.3),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            )
          : Draggable<int>(
              data: originalIndex,
              feedback: Container(
                width: size * 1.15,
                height: size * 1.15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.yellow,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPiecePreview(originalIndex, size),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _buildPiecePreview(originalIndex, size),
                  ),
                ),
              ),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _buildPiecePreview(originalIndex, size),
                ),
              ),
            ),
    );
  }

  Widget _buildPiecePreview(int pieceIndex, double size) {
    if (_currentImage == null) return const SizedBox.shrink();

    final row = pieceIndex ~/ 2;
    final col = pieceIndex % 2;

    return ClipRect(
      child: SizedBox(
        width: size,
        height: size,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: size * 2,
          maxHeight: size * 2,
          child: Transform.translate(
            offset: Offset(-size * col, -size * row),
            child: Image.asset(
              _currentImage!,
              width: size * 2,
              height: size * 2,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
