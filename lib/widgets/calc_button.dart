import 'package:flutter/material.dart';

/// A calculator button that "presses" into the screen with a real
/// 3D perspective tilt + scale + shadow-drop animation on tap.
class CalcButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;
  final IconData? icon;

  const CalcButton({
    super.key,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 26,
    this.icon,
  });

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _pressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _pressed = false);
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _pressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.backgroundColor ?? const Color(0xFF2A2D3E);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final rotationX = _controller.value * 0.18;
          final scale = 1 - (_controller.value * 0.08);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0025) // perspective
              ..rotateX(rotationX)
              ..scale(scale),
            child: child,
          );
        },
        child: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseColor.withOpacity(_pressed ? 0.8 : 1),
                baseColor.withOpacity(_pressed ? 0.6 : 0.85),
              ],
            ),
            boxShadow: _pressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: baseColor.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(-2, -2),
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: widget.icon != null
              ? Icon(widget.icon,
                  color: widget.textColor ?? Colors.white,
                  size: widget.fontSize)
              : Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w600,
                    color: widget.textColor ?? Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
