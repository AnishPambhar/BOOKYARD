import 'dart:math';
import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:book_yard/common/color_extension.dart';
import 'package:book_yard/common/round_button.dart';
import 'package:book_yard/common/round_textfield.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  TextEditingController txtName = TextEditingController();
  TextEditingController txtMobile = TextEditingController();
  TextEditingController txtAddress = TextEditingController();
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtFiled = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  TextEditingController txtConfirmPassword = TextEditingController();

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

  String generateUserId(String name, String mobile) {
    // Get the first two letters of the name
    String namePart = name.substring(0, 2).toUpperCase();

    // Get the first four digits of the mobile number
    String mobilePart = mobile.substring(0, 6);

    // Generate a random alphabet
    String alphabetPart =
        String.fromCharCode((65 + Random().nextInt(26)) as int);

    // Combine them to create the user ID
    return namePart + "-" + mobilePart + alphabetPart;
  }
  Future<void> _registerUser() async {
    // Check if password is less than 6 characters
    if (txtPassword.text.length < 6) {
      _showCustomSnackBar(context, "Password must be at least 6 characters!", Colors.red);
      return;
    }

    // Check if passwords match
    if (txtPassword.text != txtConfirmPassword.text) {
      _showCustomSnackBar(context, "Passwords do not match!", Colors.red);
      return;
    }

    EasyLoading.show(status: 'Signing up...');

    try {
      // Register the user with Firebase Authentication
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: txtEmail.text,
        password: txtPassword.text,
      );

      // Generate the unique user ID
      String userId = generateUserId(txtName.text, txtMobile.text);
      String userUid = userCredential.user!.uid;

      // Get the FCM token
      String? fcmToken = await FirebaseMessaging.instance.getToken();

      // Fetch existing user data to check for existing FCM tokens
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userUid)
          .get();

      List<String> fcmTokens = [];
      if (userDoc.exists) {
        Map<String, dynamic>? data = userDoc.data() as Map<String, dynamic>?;
        fcmTokens = List<String>.from(data?['fcmToken'] ?? []);

        // Add the new token if it's not already in the list
        if (fcmToken != null && !fcmTokens.contains(fcmToken)) {
          fcmTokens.add(fcmToken);
        }
      } else {
        // If the user document doesn't exist, initialize the FCM tokens list
        if (fcmToken != null) {
          fcmTokens = [fcmToken];
        }
      }

      // Add user details to Firestore
      await FirebaseFirestore.instance.collection('users').doc(userUid).set({
        'userId': userId, // Store the generated user ID
        'uid': userUid,
        'name': txtName.text,
        'email': txtEmail.text,
        'mobile': txtMobile.text,
        'profileImageUrl': '',
        'field': txtFiled.text,
        'fcmToken': fcmTokens, // Store the list of FCM tokens
        'createdAt': Timestamp.now(),
      });

      EasyLoading.dismiss();
      _showCustomSnackBar(
          context, "User registered successfully!", Colors.green);

      // Navigate to the Home page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BottomBar(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      EasyLoading.dismiss();
      String errorMsg = "An error occurred";
      if (e.code == 'weak-password') {
        errorMsg = "The password provided is too weak.";
      } else if (e.code == 'email-already-in-use') {
        errorMsg = "The account already exists for that email.";
      }
      _showCustomSnackBar(context, errorMsg, Colors.red);
    } catch (e) {
      EasyLoading.dismiss();
      _showCustomSnackBar(context, "An unknown error occurred.", Colors.red);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 64),
              Text(
                "Sign Up",
                style: TextStyle(
                  color: TColor.primaryText,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Add your details to sign up",
                style: TextStyle(
                  color: TColor.secondaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Metropolis',
                ),
              ),
              const SizedBox(height: 25),
              RoundTextfield(hintText: "Name", controller: txtName),
              const SizedBox(height: 25),
              RoundTextfield(
                hintText: "Email",
                controller: txtEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 25),
              RoundTextfield(
                hintText: "Mobile No",
                controller: txtMobile,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 25),
              RoundTextfield(
                hintText: "Enter Your Fiel (computer  eng etc..)",
                controller: txtFiled,
                keyboardType: TextInputType.text,
              ),
              const SizedBox(height: 25),
              RoundTextfield(
                hintText: "Password (Password must be at least 6 characters!)",
                controller: txtPassword,
                obscureText: true,
              ),
              const SizedBox(height: 25),
              RoundTextfield(
                hintText: "Confirm Password",
                controller: txtConfirmPassword,
                obscureText: true,
              ),
              const SizedBox(height: 25),
              RoundButton(
                title: "Sign Up",
                onPressed: _registerUser,
              ),
              const SizedBox(height: 30),
              TextButton(
                onPressed: () {
                  // Navigate to login screen (uncomment and replace with actual code)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginView(),
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Already have an Account? ",
                      style: TextStyle(
                        color: TColor.secondaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Metropolis',
                      ),
                    ),
                    Text(
                      "Login",
                      style: TextStyle(
                        color: TColor.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Metropolis',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
