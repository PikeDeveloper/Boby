import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart'
    show DottedBorder, RoundedRectDottedBorderOptions;

class _PastelBadgeStyle {
  final Color top;
  final Color bottom;
  final Color border;
  final Color foreground;

  const _PastelBadgeStyle({
    required this.top,
    required this.bottom,
    required this.border,
    required this.foreground,
  });
}

class NameContainer extends StatelessWidget {
  final List<String?> cardNames;
  final String name;
  final int index;
  final VoidCallback? onTap;
  final bool isSelected;

  const NameContainer({
    super.key,
    required this.cardNames,
    required this.name,
    required this.index,
    this.onTap,
    this.isSelected = false,
  });

  // Unified soft pastel style for all 4 word badges with clear contrast
  static const _PastelBadgeStyle _pastelStyle = _PastelBadgeStyle(
    top: Color(0xFFE3F4FE),
    bottom: Color(0xFFCBE9FC),
    border: Color(0xFF81C7EC),
    foreground: Color(0xFF21648A),
  );

  @override
  Widget build(BuildContext context) {
    // Don't show the name if it's already on a card
    if (cardNames.contains(name)) {
      return const SizedBox(
        width: 145,
        height: 48,
      );
    }

    const style = _pastelStyle;

    return GestureDetector(
      onTap: onTap,
      child: Draggable<String>(
        data: name,
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: 1.08,
            child: Container(
              width: 150,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: LinearGradient(
                  colors: [style.top, style.bottom],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: style.border, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.drag_indicator_rounded,
                    color: style.foreground.withValues(alpha: 0.7),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: style.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        childWhenDragging: SizedBox(
          width: 145,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              color: Colors.grey.shade400,
              strokeWidth: 2,
              dashPattern: const [6, 4],
              radius: const Radius.circular(25),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.white.withValues(alpha: 0.4),
              ),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 145,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              colors: [style.top, style.bottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(
              color: isSelected ? const Color(0xFFFFCA28) : style.border,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? const Color(0xFFFFD54F).withValues(alpha: 0.5)
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: isSelected ? 10 : 6,
                offset: isSelected ? const Offset(0, 2) : const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.drag_indicator_rounded,
                color: isSelected ? const Color(0xFFF59E0B) : style.foreground.withValues(alpha: 0.75),
                size: isSelected ? 19 : 17,
              ),
              const SizedBox(width: 4),
              Text(
                name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: style.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

