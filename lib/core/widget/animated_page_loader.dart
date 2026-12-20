import 'package:flutter/material.dart';
import 'package:swipe/config/theme/app_theme.dart';

class AnimatedPageLoader extends StatefulWidget {
  final double? height;
  final double? width;
  const AnimatedPageLoader({
    super.key,
    this.width,
    this.height,
  });

  @override
  State<AnimatedPageLoader> createState() => _AnimatedPageLoaderState();
}

class _AnimatedPageLoaderState extends State<AnimatedPageLoader>
    with TickerProviderStateMixin {
  AnimationController? animationController;

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )
      ..forward()
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    animationController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SizedBox(
        height: widget.height,
        width: widget.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: AnimatedBuilder(
                animation: animationController!,
                builder: (context, child) {
                  return Image.asset(
                    'assets/images/app_icon2.png',
                    height: 100 * animationController!.value,
                    width: 100 * animationController!.value,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
