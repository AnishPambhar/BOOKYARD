import 'package:flutter/material.dart';
import 'package:flutter_signin_button/button_list.dart';
import 'package:flutter_signin_button/button_view.dart';
import '../common/color_extension.dart';
import '../common/round_button.dart';
import '../common/round_icon_button.dart';
import '../common/round_textfield.dart';
import 'Signup.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();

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
                    fontWeight: FontWeight.w800,fontFamily: 'Metropolis'),
              ),
              Text(
                "Add your details to login",
                style: TextStyle(
                    color: TColor.secondaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,fontFamily: 'Metropolis'),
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
                  onPressed: () {


                  }),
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
                      fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              // Row(
              //   children: [
              //     Divider(color: TColor.secondaryText,thickness: 50,height: 50,),
              //     Text(
              //       "or Login With",
              //       style: TextStyle(
              //           color: TColor.secondaryText,
              //           fontSize: 14,
              //           fontWeight: FontWeight.w500),
              //     ),
              //     Divider(color: TColor.secondaryText,),
              //   ],
              // ),
              Row(
                // mainAxisAlignment: MainAxisAlignment.center,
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
                        fontWeight: FontWeight.w500),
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
              Container(width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.06,
                child: SignInButton(
                  Buttons.Google,
                  text: "Sign up with Google",
                  shape: OutlineInputBorder(borderRadius: BorderRadius.circular(20),borderSide: BorderSide.none),

                  onPressed: () {},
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Don't have an Account? ",
                      style: TextStyle(
                          color: TColor.secondaryText,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,fontFamily: 'Metropolis'),
                    ),
                    Text(
                      "Sign Up",
                      style: TextStyle(
                          color: TColor.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,fontFamily: 'Metropolis'),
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
