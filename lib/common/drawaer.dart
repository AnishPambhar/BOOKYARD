import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/Sell_book_steps.dart';
import 'package:book_yard/Screens/order.dart';
import 'package:book_yard/Screens/privecy.dart';
import 'package:book_yard/Screens/profile/profile.dart';
import 'package:book_yard/Screens/search_buy.dart';
import 'package:book_yard/Screens/sell_book.dart';
import 'package:book_yard/Screens/sell_status.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import 'bottom_NavigationBar.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String? accountName;
  String? accountEmail;
  String? profilePicUrl;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      // Get current user
      final User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final String uid = user.uid;

        // Fetch user data from Firestore
        DocumentSnapshot userDoc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (userDoc.exists) {
          setState(() {
            // Retrieve the name, email, and profilePic fields
            accountName = userDoc.get('name');
            accountEmail = userDoc.get('email');
            profilePicUrl = userDoc.get(
                'profileImageUrl'); // Assuming you store the profile pic URL in Firestore
          });
        }
      }
    } catch (e) {
      print("Error fetching user data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.9, -0.9),
            radius: 2,
            colors: [
              Color(0xff73673d),
              Color(0xff6d5b3f),
              Color(0xff5c4a3b),
              Color(0xff4b3a2b),
            ],
            stops: [0.25, 0.55, 0.75, 1],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            UserAccountsDrawerHeader(
              accountName: Text(accountName ?? "Loading..."), // Display the name or a loading placeholder
              accountEmail: Text(accountEmail ?? "Loading..."), // Display the email or a loading placeholder
              currentAccountPicture: CircleAvatar(
                backgroundImage: (profilePicUrl != null && profilePicUrl!.isNotEmpty)
                    ? NetworkImage(profilePicUrl!)
                    : AssetImage('assets/book.png')
                as ImageProvider, // Fallback to a local image if no profile pic is found
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
              ),
            ),


            _buildDrawerItem(Icons.home, 'Home', context, () async {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => BottomBar(initialIndex: 0,)),
              );
            }),
            _buildDrawerItem(Icons.shopping_cart, 'Buy Books', context,
                () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchBuy()),
              );
            }),
            _buildDrawerItem(Icons.sell, 'Sell Books', context, () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SellBookStepsPage()),
              );
            }),
            _buildDrawerItem(Icons.history, 'Order History', context, () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MyOrdersPage()),
              );
            }),
            _buildDrawerItem(Icons.assignment, 'Selling Book Status', context,
                () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MySellStatus()),
              );
            }),
            _buildDrawerItem(Icons.account_circle, 'Profile', context,
                () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            }),
            _buildDrawerItem(Icons.privacy_tip, 'Privacy Policy', context,
                () async {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PrivacyPolicyPage()),
                  );
            }),
            Divider(color: Colors.grey),
            _buildDrawerItem(Icons.logout, 'Sign Out', context, _handleSignOut,
                isSignOut: true),
          ],
        ),
      ),
    );
  }

  ListTile _buildDrawerItem(
    IconData icon,
    String text,
    BuildContext context,
    Future<void> Function() onTap, {
    bool isSignOut = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(text,
          style: TextStyle(
              color: Colors.white,
              fontFamily: 'Metropolis',
              fontWeight: FontWeight.w500)),
      onTap: () async {
        if (isSignOut) {
          _showSignOutConfirmation(
              context, onTap); // Show confirmation dialog for sign-out
        } else {
          Navigator.pop(context); // Close the drawer before navigating
          await onTap();
        }
      },
    );
  }

  // Confirmation dialog for sign-out
  void _showSignOutConfirmation(
      BuildContext context, Future<void> Function() onSignOut) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text("Confirmation",
              style:
                  TextStyle(color: Color(0xff73673d))), // Set color for title
          content: Text("Are you sure you want to log out?",
              style:
                  TextStyle(color: Colors.black)), // Set color for content
          actions: [
            CupertinoDialogAction(
              child: Text("Cancel",
                  style: TextStyle(
                      color: Colors.black)), // Use black for cancel button text
              onPressed: () {
                Navigator.of(context)
                    .pop(); // Close the dialog without signing out
              },
            ),
            CupertinoDialogAction(
              child: Text("Log Out",
                  style: TextStyle(
                      color: Color(
                          0xff73673d))), // Set color for log out button text
              onPressed: () async {
                _handleSignOut(); // Close the dialog
                await onSignOut(); // Proceed with the sign-out process
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSignOut() async {
    try {
      // Show loading indicator
      EasyLoading.show(status: 'Logging out...');

      final User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final String uid = user.uid;

        // Get the FCM token for the current device
        String? fcmToken = await FirebaseMessaging.instance.getToken();

        if (fcmToken != null) {
          // Fetch the current user's document
          DocumentSnapshot userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get();
          if (userDoc.exists) {
            // Retrieve the list of FCM tokens
            List<dynamic> tokens = userDoc.get('fcmToken') ?? [];

            // Remove the current FCM token from the list
            tokens.remove(fcmToken);

            // Update the Firestore document with the new list of tokens
            await FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .update({
              'fcmToken': tokens,
            });
          }
        }

        // Sign out of Firebase Authentication
        await FirebaseAuth.instance.signOut();

        // Hide loading indicator
        EasyLoading.dismiss();

        // Navigate to the login page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LoginView(), // Ensure LoginView is correctly set up
          ),
        );
      }
    } catch (e) {
      // Hide loading indicator on error
      EasyLoading.dismiss();

      // Handle error
      print("Logout error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("An error occurred: $e"),
        ),
      );
    }
  }

}
