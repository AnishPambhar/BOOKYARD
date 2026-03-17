import 'package:book_yard/Admin/admin_order_tabbar.dart';
import 'package:book_yard/Admin/deshbord.dart';
import 'package:book_yard/Admin/history.dart';
import 'package:book_yard/Admin/new_book.dart';
import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/order.dart';
import 'package:book_yard/Screens/profile/profile.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Screens/search_buy.dart';
class AdminBottomBar extends StatefulWidget {
  final int initialIndex; // Add a parameter for initial index

  const AdminBottomBar({Key? key, this.initialIndex = 0}) : super(key: key); // Default index to 0

  @override
  _AdminBottomBarState createState() => _AdminBottomBarState();
}

class _AdminBottomBarState extends State<AdminBottomBar> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex; // Set the initial index
  }

  // Method to return the correct page
  Widget getPage(int index) {
    switch (index) {
      case 0:
        return Dashboard();
      case 1:
        return NewBook();
      case 2:
        return OrderManagement();
      case 3:
        return History();
      default:
        return HomeScreen();
    }
  }
  Future<void> setAdminStatus(bool isAdmin) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAdmin', isAdmin); // Set admin status
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
        leading: Builder(
          builder: (BuildContext context) {
            return InkWell(
              onTap: () {
                Scaffold.of(context).openDrawer();
              },
              child: Image.asset("assets/menu.png", color: Colors.white),
            );
          },
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'assets/bookyard_text.png',
              color: Colors.white,
              height: 24.0,
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: InkWell(
              onTap: () async {
                // Show confirmation dialog
                bool? shouldLogout = await showCupertinoDialog<bool>(
                  context: context,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      // Customize the background color using a Container
                      content: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF73673D), // Set background color
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Confirm Logout",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Are you sure you want to log out?",
                              style: TextStyle(color: Colors.white), // Set text color to white
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        CupertinoDialogAction(
                          child: Text("Cancel", style: TextStyle(color: Colors.white)),
                          onPressed: () {
                            Navigator.of(context).pop(false); // Dismiss the dialog and return false
                          },
                        ),
                        CupertinoDialogAction(
                          child: Text("Logout", style: TextStyle(color: Colors.white)),
                          onPressed: () {
                            Navigator.of(context).pop(true); // Dismiss the dialog and return true
                          },
                        ),
                      ],
                    );
                  },
                );

                // If user confirms logout, navigate to LoginView
                if (shouldLogout == true) {
                  await setAdminStatus(false);

                  // Navigate to the login screen
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => LoginView()),
                        (Route<dynamic> route) => false, // Remove all previous routes
                  );
                }
              },
              child: Icon(Icons.logout_outlined, color: Colors.white),
            ),
          )
        ],
        backgroundColor: Color(0xff73673d),
      )
          : null, // AppBar only when _selectedIndex is 0
      body: getPage(_selectedIndex), // Display the selected page
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Color(0xff73673d),
        color: Colors.black,
        buttonBackgroundColor: Colors.white,
        height: 60,
        animationDuration: Duration(milliseconds: 300),
        index: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: <Widget>[
          Icon(Icons.dashboard_outlined,
              size: 30,
              color: _selectedIndex == 0 ? Colors.brown : Colors.grey),
          Icon(Icons.book_outlined,
              size: 30,
              color: _selectedIndex == 1 ? Colors.brown : Colors.grey),
          Icon(Icons.shopping_bag_outlined,
              size: 30,
              color: _selectedIndex == 2 ? Colors.brown : Colors.grey),
          Icon(Icons.history_outlined,
              size: 30,
              color: _selectedIndex == 3 ? Colors.brown : Colors.grey),
        ],
      ),
    );
  }
}
