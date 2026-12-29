import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../app.dart';

class PressableShadow extends StatefulWidget {
  const PressableShadow({
    required this.child,
    required this.shadowColor,
    required double this.borderRadius,
    this.isEnabled = true,
    super.key,
  });

  const PressableShadow.circle({
    required this.child,
    required this.shadowColor,
    this.isEnabled = true,
    super.key,
  }) : borderRadius = null;

  final Widget child;
  final Color shadowColor;
  final bool isEnabled;
  final double? borderRadius;

  @override
  State<PressableShadow> createState() => _PressableShadowState();
}

class _PressableShadowState extends State<PressableShadow> {
  static const _pressDuration = Duration(milliseconds: 100);

  Offset? _downPosition;

  void _release() {
    if (_downPosition != null) {
      setState(() => _downPosition = null);
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    final downPosition = _downPosition;
    // The finger is scrolling and not pressing the button.
    if (downPosition != null && (event.position - downPosition).distance > kTouchSlop) {
      _release();
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius;
    final shadowY = radius == null ? Dimens.d2.responsive() : Dimens.d4.responsive();
    final isPressed = widget.isEnabled && _downPosition != null;

    return Listener(
      onPointerDown: (event) => setState(() => _downPosition = event.position),
      onPointerMove: _onPointerMove,
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedContainer(
        duration: _pressDuration,
        transform: Matrix4.translationValues(0, isPressed ? shadowY : 0, 0),
        decoration: BoxDecoration(
          shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: radius == null ? null : BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: widget.shadowColor,
              offset: Offset(0, isPressed ? 0 : shadowY),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
