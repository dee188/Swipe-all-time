import 'package:flutter/material.dart';

class FadeAnimator extends StatefulWidget {
  final Widget child;

  const FadeAnimator({super.key, required this.child});

  @override
  State<FadeAnimator> createState() => _FadeAnimatorState();
}

class _FadeAnimatorState extends State<FadeAnimator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: widget.child,
    );
  }
}
