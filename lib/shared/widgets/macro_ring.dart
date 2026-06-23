import 'package:flutter/material.dart';

class MacroRing extends StatelessWidget {
  final String label;
  final double value;
  final double goal;

  const MacroRing({
    super.key,
    required this.label,
    required this.value,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(value: progress, strokeWidth: 6),
              Text('${value.round()}'),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(label),
        Text('из ${goal.round()}',
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
