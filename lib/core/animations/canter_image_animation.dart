import 'package:flutter/material.dart';

import '../../modules/authentication/views/widgets/themed_image_render.dart';
import '../utils/app_colors.dart';

class ImagePopupAnimation extends StatefulWidget {
  final String imagePath;
  final VoidCallback onComplete;

  const ImagePopupAnimation({
    super.key,
    required this.imagePath,
    required this.onComplete,
  });

  @override
  State<ImagePopupAnimation> createState() => _ImagePopupAnimationState();
}

class _ImagePopupAnimationState extends State<ImagePopupAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _positionAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _positionAnimation = Tween<Offset>(
      begin: Offset(0, 1),
      end: Offset(0, 0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward().whenComplete(() => widget.onComplete());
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
      child: SlideTransition(
        position: _positionAnimation,
        child: IconBuilder(
          iconPath: widget.imagePath,
          size: 70,
          color: ThemeColors.redColor,
        ),
      ),
    );
  }
}
