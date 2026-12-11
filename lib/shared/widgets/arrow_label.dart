import 'package:flutter/material.dart';

/// Button content "LABEL →". Scales down on very narrow screens
/// instead of overflowing.
class ArrowLabel extends StatelessWidget {
  const ArrowLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 10),
          const Icon(Icons.arrow_forward, size: 22),
        ],
      ),
    );
  }
}
