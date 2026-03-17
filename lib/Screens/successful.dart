import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Successful extends StatefulWidget {
  const Successful({Key? key}) : super(key: key);

  @override
  State<Successful> createState() => _SuccessfulState();
}

class _SuccessfulState extends State<Successful> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward().then((_) {
      // Wait for an additional 2 seconds after the animation completes
      Future.delayed(const Duration(seconds: 2), () {
        // Navigate to Bottom Navigation Bar screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => BottomBar(initialIndex: 0,)),
        );
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: FadeTransition(
              opacity: _animation,
              child: Image.asset(
                "assets/successful.png",
                height: MediaQuery.of(context).size.height * 0.22,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: FadeTransition(
              opacity: _animation,
              child: Text(
                "Order Successfully Reached!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Metropolis',
                  color: Color(0xff73673d),
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: FadeTransition(
              opacity: _animation,
              child: Text(
                'Thank you for your order! Our team will confirm your order within a few hours.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
