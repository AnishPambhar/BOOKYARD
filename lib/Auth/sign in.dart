import 'dart:math';

import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Import Firebase Messaging
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_signin_button/button_list.dart';
import 'package:flutter_signin_button/button_view.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/color_extension.dart';
import '../common/round_button.dart';
import '../common/round_textfield.dart';
import 'Signup.dart';
import 'filed.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  TextEditingController fieldController = TextEditingController();
  final GoogleSignIn _googleSignIn = GoogleSignIn();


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
  Future<void> _signUpWithGoogle() async {
    EasyLoading.show(status: 'Signing up with Google...');
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        EasyLoading.dismiss();
        return; // The user canceled the sign-in
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);


      String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) {
        EasyLoading.dismiss();
        _showCustomSnackBar(context, "Failed to retrieve FCM token.", Colors.red);
        return;
      }

      // Update FCM token in Firestore
      await _updateFCMToken(userCredential.user!.uid, fcmToken);
      // Prompt the user to input their field of interest

      String userId = generateUserId(googleUser.displayName.toString(), googleUser.id);
      // Store the user details in Firestore
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).update({
        'userId': userId,
        'email': googleUser.email,
        'name': googleUser.displayName,
        'uid': userCredential.user!.uid,
        'profileImageUrl': googleUser.photoUrl,
        'createdAt': Timestamp.now(),
      });

      EasyLoading.dismiss();
      _showCustomSnackBar(context, "Signed up successfully!", Colors.green);

      // Navigate to the Home page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Field()),
      );
    } on FirebaseAuthException catch (e) {
      EasyLoading.dismiss();
      _showCustomSnackBar(context, "Error during Google Sign-Up: ${e.message}", Colors.red);
    } catch (e) {
      EasyLoading.dismiss();
      _showCustomSnackBar(context, "An unknown error occurred.", Colors.red);
    }
  }



  Future<void> _updateFCMToken(String uid, String fcmToken) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
      final doc = await userDoc.get();

      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          List<dynamic> tokens = data['fcmToken'] ?? [];

          // Check if the token is already in the list
          if (!tokens.contains(fcmToken)) {
            tokens.add(fcmToken);
            await userDoc.update({'fcmToken': tokens});
          }
        }
      } else {
        // If document does not exist, create it with the new token
        await userDoc.set({'fcmToken': [fcmToken]});
      }
    } catch (e) {
      _showCustomSnackBar(context, "Failed to update FCM token: ${e.toString()}", Colors.red);
    }
  }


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
  Future<void> setAdminStatus(bool isAdmin) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAdmin', isAdmin); // Set admin status
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 64,
              ),
              Text(
                "Login",
                style: TextStyle(
                    color: TColor.primaryText,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Metropolis'),
              ),
              Text(
                "Add your details to login",
                style: TextStyle(
                    color: TColor.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Metropolis'),
              ),
              const SizedBox(
                height: 25,
              ),
              RoundTextfield(
                hintText: "Your Email",
                controller: txtEmail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(
                height: 25,
              ),
              RoundTextfield(
                hintText: "Password",
                controller: txtPassword,
                obscureText: true,
              ),
              const SizedBox(
                height: 25,
              ),
              RoundButton(
                title: "Login",
                onPressed: () async {
                  EasyLoading.show(status: 'Signing in...');

                  // Check for admin credentials
                  if (txtEmail.text == "admin@gmail.com" && txtPassword.text == "123456") {
                    EasyLoading.dismiss();
                    await setAdminStatus(true);
                    _showCustomSnackBar(context, "Logged in as Admin!", Colors.green);

                    // Navigate to the AdminBottomBar directly
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminBottomBar(),
                      ),
                    );
                    return;
                  }

                  // Normal login flow for non-admin users
                  try {
                    UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
                      email: txtEmail.text,
                      password: txtPassword.text,
                    );

                    // Retrieve FCM token
                    String? fcmToken = await FirebaseMessaging.instance.getToken();
                    if (fcmToken == null) {
                      EasyLoading.dismiss();
                      _showCustomSnackBar(context, "Failed to retrieve FCM token.", Colors.red);
                      return;
                    }

                    // Update FCM token in Firestore
                    await _updateFCMToken(userCredential.user!.uid, fcmToken);

                    EasyLoading.dismiss();
                    _showCustomSnackBar(context, "Logged in successfully!", Colors.green);

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BottomBar(),
                      ),
                    );
                  } on FirebaseAuthException catch (e) {
                    EasyLoading.dismiss();

                    String errorMsg;
                    switch (e.code) {
                      case 'user-not-found':
                        errorMsg = "No user found for that email.";
                        break;
                      case 'wrong-password':
                        errorMsg = "Wrong password provided.";
                        break;
                      default:
                        errorMsg = "An error occurred: ${e.message}";
                    }

                    _showCustomSnackBar(context, errorMsg, Colors.red);
                  } catch (e) {
                    EasyLoading.dismiss();
                    _showCustomSnackBar(context, "An unknown error occurred.", Colors.red);
                  }
                },
              ),

              const SizedBox(
                height: 4,
              ),
              TextButton(
                onPressed: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => const ResetPasswordView(),
                  //   ),
                  // );
                },
                child: Text(
                  "Forgot your password?",
                  style: TextStyle(
                      color: TColor.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,   fontFamily: 'Metropolis'),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                children: const [
                  Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 30),
                        child: Divider(
                          thickness: 1,
                        ),
                      )),
                  SizedBox(
                    width: 14,
                  ),
                  Text(
                    "or Login With",
                    style: TextStyle(
                        color: Color(0xff7C7D7E),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,   fontFamily: 'Metropolis'),
                  ),
                  SizedBox(
                    width: 14,
                  ),
                  Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 30),
                        child: Divider(
                          thickness: 1,
                        ),
                      )),
                ],
              ),
              const SizedBox(
                height: 30,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.06,
                child: SignInButton(
                  Buttons.Google,
                  text: "Sign up with Google",
                  shape: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none),
                  onPressed: () {
                    _signUpWithGoogle();
                  },
                ),
              ),
              const SizedBox(
                height: 50,
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignUpView(),
                    ),
                  );
                },
                child: RichText(
                  text: TextSpan(
                    text: 'Don’t have an account? ',
                    style: TextStyle(
                      color: TColor.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,fontFamily: 'Metropolis'

                    ),
                    children: const [
                      TextSpan(
                        text: 'Sign up',
                        style: TextStyle(
                          color: Color(0xff73673d),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                            fontFamily: 'Metropolis'
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
