import 'dart:async';
import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Screens/Home.dart';

import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:simple_animations/animation_builder/play_animation_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashHome extends StatefulWidget {
  const SplashHome({Key? key}) : super(key: key);

  @override
  State<SplashHome> createState() => _SplashHomeState();
}

class _SplashHomeState extends State<SplashHome> {
  @override
  void initState() {
    super.initState();
    // Initialize Firebase and check login status
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    await Firebase.initializeApp();
    _isLogging();
  }

  void _isLogging() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    bool isAdmin = await _getAdminStatus();
    // Check if the user is logged in
    if (user != null) {
      // Get the admin status from SharedPreferences

      // Navigate based on user role
      Timer(
        Duration(seconds: 3),
        () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                BottomBar(), // Navigate to Admin Home or Bottom Bar
          ),
          (route) => false,
        ),
      );
    } else if (isAdmin == true) {
      Timer(
        Duration(seconds: 3),
        () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AdminBottomBar(), // Navigate to Admin Home or Bottom Bar
          ),
          (route) => false,
        ),
      );
    } else {
      // If not logged in, navigate to LoginView
      Timer(
        Duration(seconds: 3),
        () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LoginView()),
          (route) => false,
        ),
      );
    }
  }

  Future<bool> _getAdminStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isAdmin') ?? false; // Return false if not set
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffcbbbbb),
      body: Column(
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
      ),
    );
  }
}
