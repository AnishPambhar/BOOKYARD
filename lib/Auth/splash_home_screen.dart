import 'package:flutter/material.dart';
import 'package:simple_animations/animation_builder/play_animation_builder.dart';

class SplashHome extends StatefulWidget {
  const SplashHome({Key? key}) : super(key: key);

  @override
  State<SplashHome> createState() => _SplashHomeState();
}

class _SplashHomeState extends State<SplashHome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffcbbbbb),
      body:Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PlayAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 3),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Column(
                children: [
                  Center(
                    child: ScaleTransition(
                      scale: AlwaysStoppedAnimation(value),
                      child: Image.asset(
                        "assets/BookYard.png",
                        height: MediaQuery.of(context).size.height * 0.45,
                      ),
                    ),
                  ),

                ],
              );
            },
          ),
        ],
      )

    );
  }
}
