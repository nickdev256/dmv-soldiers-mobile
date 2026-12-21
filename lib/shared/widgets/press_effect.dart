import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Makes [child] feel like a real button: it sinks in while pressed and
/// springs back, with a little bounce, when let go.
///
/// It only watches the finger, so the child's own tap still works as usual.
/// Set [enabled] to false to keep it still (for example while saving).
class PressEffect extends StatefulWidget {
  const PressEffect({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.92,
  });

  final Widget child;
  final bool enabled;

  /// How small the child gets while pressed (1 = no change).
  final double pressedScale;

  @override
  State<PressEffect> createState() => _PressEffectState();
}

class _PressEffectState extends State<PressEffect>
    with SingleTickerProviderStateMixin {
  // 0 = resting, 1 = fully pressed. Unbounded so the spring can overshoot.
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );

  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 14,
  );

  void _down(PointerDownEvent _) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) return;
    _press.animateTo(
      1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
    );
  }

  void _up([PointerEvent? _]) {
    // Spring back to rest, overshooting a touch for the bounce.
    _press.animateWith(SpringSimulation(_spring, _press.value, 0, -6));
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) => Transform.scale(
          scale: 1 - (1 - widget.pressedScale) * _press.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
