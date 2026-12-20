import 'dart:math';

import 'package:animate_do/animate_do.dart';
import 'package:boby/controllers/app_controller.dart';
import 'package:boby/ui/screens/word_guess/widgets/celebration_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class _PieceShape {
  final int top;
  final int right;
  final int bottom;
  final int left;

  const _PieceShape({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });
}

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

  // 2x2 interlocking shapes: 0 = flat, +1 = tab (ear), -1 = slot (hole)
  static const List<_PieceShape> _pieceShapes = [
    _PieceShape(top: 0, right: 1, bottom: -1, left: 0), // 0: top-left
    _PieceShape(top: 0, right: 0, bottom: 1, left: -1), // 1: top-right
    _PieceShape(top: 1, right: -1, bottom: 0, left: 0), // 2: bottom-left
    _PieceShape(top: -1, right: 0, bottom: 0, left: 1), // 3: bottom-right
  ];

  final AppController app = Get.find<AppController>();
  final Random _random = Random();

  final List<String> _bag = [];
  String? _currentImage;
  final Set<int> _placedPieces = {};
  final List<int> _shuffledPieceIndices = [0, 1, 2, 3];
  int? _hoveredSlot;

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
      _hoveredSlot = null;
      _shuffledPieceIndices.shuffle(_random);
    });
  }

  void _onPieceAccepted(int pieceIndex, int slotIndex) async {
    if (_placedPieces.contains(slotIndex)) return;

    if (pieceIndex == slotIndex) {
      setState(() {
        _placedPieces.add(slotIndex);
        _hoveredSlot = null;
      });
      await app.playBubblePop();

      if (_placedPieces.length == 4) {
        _onRoundComplete();
      }
    } else {
      setState(() => _hoveredSlot = null);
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
                  ? min(constraints.maxWidth * 0.55, constraints.maxHeight * 0.52)
                        .clamp(190.0, 360.0)
                  : min(constraints.maxWidth * 0.72, constraints.maxHeight * 0.44)
                        .clamp(155.0, 290.0);
              final cellSize = gridSize / 2;

              return Column(
                children: [
                  const Spacer(flex: 2),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Piece by piece. Drag a piece to its place.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildPuzzleGrid(gridSize, cellSize),
                  const Spacer(flex: 3),
                  _buildPiecesRow(cellSize),
                  const Spacer(flex: 2),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPuzzleGrid(double gridSize, double cellSize) {
    final tabSize = cellSize * 0.22;
    final pieceWidgetSize = cellSize + tabSize * 2;

    return Container(
      width: gridSize,
      height: gridSize,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Unplaced slots first
          for (int i = 0; i < 4; i++)
            if (!_placedPieces.contains(i))
              _positionedBoardPiece(
                index: i,
                cellSize: cellSize,
                tabSize: tabSize,
                widgetSize: pieceWidgetSize,
                isPlaced: false,
                imagePath: _currentImage,
              ),
          // Placed pieces on top so interlocking ears overlap cleanly
          for (int i = 0; i < 4; i++)
            if (_placedPieces.contains(i))
              _positionedBoardPiece(
                index: i,
                cellSize: cellSize,
                tabSize: tabSize,
                widgetSize: pieceWidgetSize,
                isPlaced: true,
                imagePath: _currentImage,
              ),
          // Drop targets aligned to each 2x2 quadrant
          for (int i = 0; i < 4; i++)
            Positioned(
              left: (i % 2) * cellSize,
              top: (i ~/ 2) * cellSize,
              width: cellSize,
              height: cellSize,
              child: DragTarget<int>(
                onWillAcceptWithDetails: (details) {
                  final canAccept = !_placedPieces.contains(i);
                  if (canAccept && _hoveredSlot != i) {
                    setState(() => _hoveredSlot = i);
                  }
                  return canAccept;
                },
                onLeave: (_) {
                  if (_hoveredSlot == i) {
                    setState(() => _hoveredSlot = null);
                  }
                },
                onAcceptWithDetails: (details) {
                  _onPieceAccepted(details.data, i);
                },
                builder: (context, candidateData, rejectedData) =>
                    const SizedBox.expand(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _positionedBoardPiece({
    required int index,
    required double cellSize,
    required double tabSize,
    required double widgetSize,
    required bool isPlaced,
    required String? imagePath,
  }) {
    final row = index ~/ 2;
    final col = index % 2;
    final isHovering = !isPlaced && _hoveredSlot == index;

    return Positioned(
      left: col * cellSize - tabSize,
      top: row * cellSize - tabSize,
      width: widgetSize,
      height: widgetSize,
      child: IgnorePointer(
        child: isPlaced
            ? _JigsawPieceWidget(
                imagePath: imagePath,
                pieceIndex: index,
                shape: _pieceShapes[index],
                cellSize: cellSize,
                tabSize: tabSize,
                borderColor: Colors.white.withValues(alpha: 0.9),
                borderWidth: 2.0,
              )
            : _JigsawSlotWidget(
                shape: _pieceShapes[index],
                cellSize: cellSize,
                tabSize: tabSize,
                isHovering: isHovering,
                imagePath: imagePath,
                pieceIndex: index,
              ),
      ),
    );
  }

  Widget _buildPiecesRow(double cellSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              _buildPieceButton(_shuffledPieceIndices[i], cellSize, i),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPieceButton(int originalIndex, double cellSize, int displayIndex) {
    final isPlaced = _placedPieces.contains(originalIndex);
    final shape = _pieceShapes[originalIndex];
    final tabSize = cellSize * 0.22;
    final widgetSize = cellSize + tabSize * 2;

    final pieceWidget = _JigsawPieceWidget(
      imagePath: _currentImage,
      pieceIndex: originalIndex,
      shape: shape,
      cellSize: cellSize,
      tabSize: tabSize,
      borderColor: Colors.white,
      borderWidth: 2.2,
      shadowColor: Colors.black.withValues(alpha: 0.25),
    );

    return ElasticIn(
      delay: Duration(milliseconds: displayIndex * 100),
      duration: const Duration(milliseconds: 500),
      child: isPlaced
          ? SizedBox(
              width: widgetSize,
              height: widgetSize,
              child: CustomPaint(
                painter: _JigsawShapePainter(
                  shape: shape,
                  cellSize: cellSize,
                  tabSize: tabSize,
                  fillColor: Colors.green.withValues(alpha: 0.35),
                  borderColor: Colors.green,
                  borderWidth: 2.2,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            )
          : Draggable<int>(
              data: originalIndex,
              feedback: Material(
                color: Colors.transparent,
                child: _JigsawPieceWidget(
                  imagePath: _currentImage,
                  pieceIndex: originalIndex,
                  shape: shape,
                  cellSize: cellSize * 0.95,
                  tabSize: tabSize * 0.95,
                  borderColor: Colors.yellow,
                  borderWidth: 3.0,
                  shadowColor: Colors.black.withValues(alpha: 0.35),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.25,
                child: pieceWidget,
              ),
              child: pieceWidget,
            ),
    );
  }
}

class _JigsawPieceWidget extends StatelessWidget {
  final String? imagePath;
  final int pieceIndex;
  final _PieceShape shape;
  final double cellSize;
  final double tabSize;
  final Color borderColor;
  final double borderWidth;
  final Color? shadowColor;

  const _JigsawPieceWidget({
    required this.imagePath,
    required this.pieceIndex,
    required this.shape,
    required this.cellSize,
    required this.tabSize,
    required this.borderColor,
    required this.borderWidth,
    this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null) return const SizedBox.shrink();

    final widgetSize = cellSize + tabSize * 2;
    final row = pieceIndex ~/ 2;
    final col = pieceIndex % 2;

    return SizedBox(
      width: widgetSize,
      height: widgetSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (shadowColor != null)
            CustomPaint(
              size: Size.square(widgetSize),
              painter: _JigsawShadowPainter(
                shape: shape,
                cellSize: cellSize,
                tabSize: tabSize,
                shadowColor: shadowColor!,
              ),
            ),
          ClipPath(
            clipper: _JigsawClipper(
              shape: shape,
              cellSize: cellSize,
              tabSize: tabSize,
            ),
            child: SizedBox(
              width: widgetSize,
              height: widgetSize,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: tabSize - col * cellSize,
                    top: tabSize - row * cellSize,
                    width: cellSize * 2,
                    height: cellSize * 2,
                    child: Image.asset(
                      imagePath!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
            ),
          ),
          CustomPaint(
            size: Size.square(widgetSize),
            painter: _JigsawShapePainter(
              shape: shape,
              cellSize: cellSize,
              tabSize: tabSize,
              borderColor: borderColor,
              borderWidth: borderWidth,
            ),
          ),
        ],
      ),
    );
  }
}

class _JigsawSlotWidget extends StatelessWidget {
  final _PieceShape shape;
  final double cellSize;
  final double tabSize;
  final bool isHovering;
  final String? imagePath;
  final int pieceIndex;

  const _JigsawSlotWidget({
    required this.shape,
    required this.cellSize,
    required this.tabSize,
    required this.isHovering,
    required this.imagePath,
    required this.pieceIndex,
  });

  @override
  Widget build(BuildContext context) {
    final widgetSize = cellSize + tabSize * 2;
    final row = pieceIndex ~/ 2;
    final col = pieceIndex % 2;

    return SizedBox(
      width: widgetSize,
      height: widgetSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipPath(
            clipper: _JigsawClipper(
              shape: shape,
              cellSize: cellSize,
              tabSize: tabSize,
            ),
            child: Opacity(
              opacity: 0.5,
              child: SizedBox(
                width: widgetSize,
                height: widgetSize,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: tabSize - col * cellSize,
                      top: tabSize - row * cellSize,
                      width: cellSize * 2,
                      height: cellSize * 2,
                      child: Image.asset(
                        imagePath!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CustomPaint(
            painter: _JigsawShapePainter(
              shape: shape,
              cellSize: cellSize,
              tabSize: tabSize,
              fillColor: isHovering
                  ? Colors.yellow.withValues(alpha: 0.22)
                  : Colors.transparent,
              borderColor: isHovering
                  ? Colors.yellow
                  : Colors.white.withValues(alpha: 0.55),
              borderWidth: isHovering ? 3.0 : 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _JigsawClipper extends CustomClipper<Path> {
  final _PieceShape shape;
  final double cellSize;
  final double tabSize;

  const _JigsawClipper({
    required this.shape,
    required this.cellSize,
    required this.tabSize,
  });

  @override
  Path getClip(Size size) => _buildJigsawPath(shape, cellSize, tabSize);

  @override
  bool shouldReclip(covariant _JigsawClipper oldClipper) =>
      oldClipper.cellSize != cellSize ||
      oldClipper.tabSize != tabSize ||
      oldClipper.shape != shape;
}

class _JigsawShapePainter extends CustomPainter {
  final _PieceShape shape;
  final double cellSize;
  final double tabSize;
  final Color? fillColor;
  final Color borderColor;
  final double borderWidth;

  const _JigsawShapePainter({
    required this.shape,
    required this.cellSize,
    required this.tabSize,
    this.fillColor,
    required this.borderColor,
    required this.borderWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildJigsawPath(shape, cellSize, tabSize);
    if (fillColor != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = fillColor!
          ..style = PaintingStyle.fill,
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _JigsawShapePainter oldDelegate) =>
      oldDelegate.cellSize != cellSize ||
      oldDelegate.tabSize != tabSize ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.shape != shape;
}

class _JigsawShadowPainter extends CustomPainter {
  final _PieceShape shape;
  final double cellSize;
  final double tabSize;
  final Color shadowColor;

  const _JigsawShadowPainter({
    required this.shape,
    required this.cellSize,
    required this.tabSize,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildJigsawPath(shape, cellSize, tabSize)
        .shift(const Offset(0, 3));
    canvas.drawPath(
      path,
      Paint()
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _JigsawShadowPainter oldDelegate) =>
      oldDelegate.cellSize != cellSize ||
      oldDelegate.tabSize != tabSize ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.shape != shape;
}

/// Builds a jigsaw puzzle piece path centered inside a `(cellSize + 2 * tabSize)` square.
/// The base tile sits from `(tabSize, tabSize)` to `(tabSize + cellSize, tabSize + cellSize)`.
/// Each edge takes `+1` (outward ear/tab), `-1` (inward hole/slot), or `0` (flat).
Path _buildJigsawPath(
  _PieceShape shape,
  double cellSize,
  double tabSize,
) {
  final x0 = tabSize;
  final y0 = tabSize;
  final x1 = tabSize + cellSize;
  final y1 = tabSize + cellSize;

  final path = Path()..moveTo(x0, y0);

  // Top edge: left -> right (outward normal is -Y)
  _addJigsawEdge(
    path: path,
    start: Offset(x0, y0),
    end: Offset(x1, y0),
    dir: shape.top,
    tabSize: tabSize,
  );

  // Right edge: top -> bottom (outward normal is +X)
  _addJigsawEdge(
    path: path,
    start: Offset(x1, y0),
    end: Offset(x1, y1),
    dir: shape.right,
    tabSize: tabSize,
  );

  // Bottom edge: right -> left (outward normal is +Y)
  _addJigsawEdge(
    path: path,
    start: Offset(x1, y1),
    end: Offset(x0, y1),
    dir: shape.bottom,
    tabSize: tabSize,
  );

  // Left edge: bottom -> top (outward normal is -X)
  _addJigsawEdge(
    path: path,
    start: Offset(x0, y1),
    end: Offset(x0, y0),
    dir: shape.left,
    tabSize: tabSize,
  );

  path.close();
  return path;
}

void _addJigsawEdge({
  required Path path,
  required Offset start,
  required Offset end,
  required int dir,
  required double tabSize,
}) {
  if (dir == 0) {
    path.lineTo(end.dx, end.dy);
    return;
  }

  final delta = end - start;
  final length = delta.distance;
  final u = delta / length; // unit tangent along edge
  // Outward normal for clockwise perimeter (left-hand normal of u in screen coords)
  final outward = Offset(u.dy, -u.dx) * dir.toDouble();

  Offset pt(double alongRatio, double normalFactor) {
    return start + u * (length * alongRatio) + outward * (tabSize * normalFactor);
  }

  // Classic jigsaw tab/slot profile using 4 smooth cubic segments
  path.lineTo(pt(0.36, 0.0).dx, pt(0.36, 0.0).dy);
  path.cubicTo(
    pt(0.41, 0.0).dx, pt(0.41, 0.0).dy,
    pt(0.35, 0.38).dx, pt(0.35, 0.38).dy,
    pt(0.36, 0.62).dx, pt(0.36, 0.62).dy,
  );
  path.cubicTo(
    pt(0.37, 0.98).dx, pt(0.37, 0.98).dy,
    pt(0.46, 1.0).dx, pt(0.46, 1.0).dy,
    pt(0.50, 1.0).dx, pt(0.50, 1.0).dy,
  );
  path.cubicTo(
    pt(0.54, 1.0).dx, pt(0.54, 1.0).dy,
    pt(0.63, 0.98).dx, pt(0.63, 0.98).dy,
    pt(0.64, 0.62).dx, pt(0.64, 0.62).dy,
  );
  path.cubicTo(
    pt(0.65, 0.38).dx, pt(0.65, 0.38).dy,
    pt(0.59, 0.0).dx, pt(0.59, 0.0).dy,
    pt(0.64, 0.0).dx, pt(0.64, 0.0).dy,
  );
  path.lineTo(end.dx, end.dy);
}
