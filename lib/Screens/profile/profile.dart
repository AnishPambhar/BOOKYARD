

import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Screens/order.dart';
import 'package:book_yard/Screens/privecy.dart';
import 'package:book_yard/Screens/profile/profile.edit.dart';
import 'package:book_yard/Screens/sell_status.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import Firestore
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Get the current user
    User? user = FirebaseAuth.instance.currentUser;

    // Display the loading indicator while fetching the data
    EasyLoading.show(status: 'Loading...');

    // Fetch user data from Firestore
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(); // Empty container while EasyLoading is displayed
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          EasyLoading.dismiss(); // Dismiss the loader
          return Center(child: Text('User data not found.'));
        }

        // Dismiss the loader when data is fetched
        EasyLoading.dismiss();

        // Extract user data from the snapshot
        var userData = snapshot.data!.data() as Map<String, dynamic>;
        String profileImageUrl = userData['profileImageUrl'] ?? 'https://via.placeholder.com/150';
        String displayName = userData['name'] ?? 'User';
        String email = userData['email'] ?? 'Email not provided';

        return Scaffold(
          body: Container(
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
            child: Column(
              children: [
                // AppBar Section
                AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0, // No shadow for the app bar
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  title: Text(
                    "Account",
                    style: TextStyle(color: Colors.white),
                  ),
                  centerTitle: true,
                ),

                // Profile section
                GestureDetector(
                  onTap: () {
                    // Navigate to the profile edit page when tapped
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileEditPage()),
                    );
                  },
                  child: Container(
                    color: Colors.transparent,
                    padding: EdgeInsets.symmetric(vertical: 20, horizontal: 15),
                    child: Row(
                      children: [
                        // Profile Image
                        CircleAvatar(
                          radius: 35,
                          backgroundImage: (profileImageUrl.isNotEmpty && profileImageUrl != 'https://via.placeholder.com/150')
                              ? NetworkImage(profileImageUrl)
                              : null, // Set backgroundImage to null if using the default icon
                          child: (profileImageUrl.isEmpty || profileImageUrl == 'https://via.placeholder.com/150')
                              ? Icon(Icons.person, size: 35, color: Colors.white) // Default icon if no valid image
                              : null,
                        ),

                        SizedBox(width: 15),
                        // User Info
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Hi, $displayName",
                              style: TextStyle(
                                fontSize: 20,
                                fontFamily: "Metropolis",
                                fontWeight: FontWeight.bold,
                                color: Colors.white, // White text
                              ),
                            ),
                            SizedBox(height: 5),
                            Row(
                              children: [
                                // Pro Badge
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.purple[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    "Pro",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  email,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontFamily: "Metropolis",
                                    color: Colors.white.withOpacity(0.7), // Slightly transparent white text
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Menu List
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      accountMenuItem(Icons.shopping_bag, "Orders", context),
                      Divider(color: Colors.white.withOpacity(0.5)),
                      accountMenuItem(Icons.sell, "Sell", context),
                      Divider(color: Colors.white.withOpacity(0.5)),
                      accountMenuItem(Icons.privacy_tip, "Privacy Policy", context),
                      Divider(color: Colors.white.withOpacity(0.5)),
                      accountMenuItem(Icons.logout_outlined, "Logout", context),
                    ],
                  ),
                ),

              ],
            ),
          ),
        );
      },
    );
  }

  // Widget for menu item
  // Widget for menu item with navigation
  Widget accountMenuItem(IconData icon, String title, BuildContext context) {
    return Container(
      color: Colors.transparent,
      margin: EdgeInsets.only(bottom: 1), // Adds the divider-like effect between items
      child: ListTile(
        leading: Icon(icon, color: Colors.white),
        title: Text(
          title,
          style: TextStyle(color: Colors.white, fontFamily: "Metropolis"), // White text for menu items
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.white),
        onTap: () {
          // Navigation logic for each menu item
          if (title == "Orders") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyOrdersPage()), // Replace with your OrdersPage
            );
          } else if (title == "Sell") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MySellStatus()), // Replace with your SellPage
            );
          } else if (title == "Privacy Policy") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PrivacyPolicyPage()), // Replace with your AboutUsPage
            );
          } else if (title == "Logout") {
            _showSignOutConfirmation(context);
          }
        },
      ),
    );
  }
  void _showSignOutConfirmation(
      BuildContext context,) {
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
                _handleSignOut(context); // Close the dialog

              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSignOut(BuildContext context) async {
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
