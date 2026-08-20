import 'package:flutter/material.dart';

/// Displays the calculator result with a 3D flip-card transition
/// whenever the text changes (like a mechanical flip clock digit).
class FlipResult extends StatelessWidget {
  final String text;
  final TextStyle style;

  const FlipResult({super.key, required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      transitionBuilder: (child, animation) {
        final rotate = Tween(begin: 1.55, end: 0.0).animate(animation);
        return AnimatedBuilder(
          animation: rotate,
          child: child,
          builder: (context, child) {
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015) // perspective
                ..rotateX(rotate.value),
              alignment: Alignment.center,
              child: child,
            );
          },
        );
      },
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
