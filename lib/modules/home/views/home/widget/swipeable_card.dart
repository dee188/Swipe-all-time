import 'package:flutter/material.dart';

class SwipeableCard extends StatelessWidget {
  final Widget child;
  final Function(bool) onSwipeComplete;
  final double threshold;

  const SwipeableCard({
    super.key,
    required this.child,
    required this.onSwipeComplete,
    this.threshold = 0.4,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: child,
    );
  }
}
