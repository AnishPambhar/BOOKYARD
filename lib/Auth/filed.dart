import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart'; // Import Flutter Easy Loading
import 'dart:ui'; // For backdrop filter

class Field extends StatefulWidget {
  @override
  _FieldState createState() => _FieldState();
}

class _FieldState extends State<Field> with SingleTickerProviderStateMixin {
  final TextEditingController _fieldController = TextEditingController();
  TextEditingController txtMobile = TextEditingController();

  // Animation controller for fade-in effect
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize the animation controller
    _controller = AnimationController(
      duration: Duration(seconds: 2), // Set duration for the animation
      vsync: this,
    );

    // Define a fade animation from 0 to 1 (invisible to visible)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);

    // Start the animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Function to show custom SnackBar
  void _showCustomSnackBar(BuildContext context, String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      duration: Duration(seconds: 3),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  // Function to save field to Firebase Firestore
  Future<void> _saveFieldToFirestore(BuildContext context) async {
    User? user = FirebaseAuth.instance.currentUser; // Ensure user is logged in
    if (user != null) {
      try {
        // Show Easy Loader
        EasyLoading.show(status: 'Submitting...');

        String uid = user.uid; // Get the UID of the logged-in user
        String field = _fieldController.text.trim();

        // Save data to Firestore
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'field': field,
          'mobile': txtMobile.text,
        });

        // Dismiss the loader after success
        EasyLoading.dismiss();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => BottomBar()),
        );
        // Show success SnackBar
        _showCustomSnackBar(context, "Field saved successfully!", Colors.green);
      } catch (e) {
        // Dismiss the loader in case of error
        EasyLoading.dismiss();

        // Show error SnackBar
        _showCustomSnackBar(context, "Failed to save field!", Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Glass effect background
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/book.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.2), BlendMode.dstATop),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              color: Colors.black.withOpacity(0.1),
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Circular logo
                  ClipOval(
                    child: Image.asset(
                      'assets/book.png',
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 30),
                  // Input box for the user's field of study
                  // Input box for the user's field of study
                  Container(
                      width: 300,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _fieldController,
                            cursorColor:
                                Color(0xFF857C2E), // Custom cursor color
                            decoration: InputDecoration(
                              hintText:
                                  'Enter your field (e.g., Computer Engineering)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(
                                      0xFF857C2E), // Custom focused border color
                                  width: 2.0,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors
                                      .grey, // Default border color when not focused
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          SizedBox(height: 10,),
                          TextField(
                            controller: txtMobile,
                            keyboardType: TextInputType.number,
                            cursorColor:
                                Color(0xFF857C2E), // Custom cursor color
                            decoration: InputDecoration(
                              hintText: 'Enter your Phone Number',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Color(
                                      0xFF857C2E), // Custom focused border color
                                  width: 2.0,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors
                                      .grey, // Default border color when not focused
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      )),

                  SizedBox(height: 20),
                  // Submit Button with custom color (857c2e)
                  ElevatedButton(
                    onPressed: () {
                      if (txtMobile.text.isNotEmpty &&
                          _fieldController.text.isNotEmpty) {
                        _saveFieldToFirestore(context);
                      }else{
                        _showCustomSnackBar(context, "Fill The Details", Colors.red);

                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding:
                          EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      backgroundColor: Color(0xFF857C2E), // Custom button color
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30), // Rounded corners
                      ),
                      elevation: 8, // Elevation for shadow effect
                    ),
                    child: Text(
                      "Submit",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // Text color
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
