import 'package:flutter/material.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.9, -0.9), // Center of the gradient
            radius: 2, // Radius of the gradient
            colors: [
              Color(0xff73673d), // Primary brown shade
              Color(0xff6d5b3f), // Slightly darker brown
              Color(0xff5c4a3b), // Even darker brown
              Color(0xff4b3a2b), // Dark brown
            ],
            stops: [0.25, 0.55, 0.75, 1], // Gradient stops
          ),
        ),
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            UserAccountsDrawerHeader(
              accountName: Text("Book Yard"),
              accountEmail: Text("bookyard@gmail.com"),
              currentAccountPicture: CircleAvatar(
                backgroundImage: AssetImage('assets/book.png'), // Replace with actual image
              ),
              decoration: BoxDecoration(
                color: Colors.transparent, // Transparent to show gradient
              ),
            ),
            _buildDrawerItem(Icons.home, 'Home', context),
            // _buildDrawerItem(Icons.search, 'Search Books', context),
            _buildDrawerItem(Icons.shopping_cart, 'Buy Books', context),
            _buildDrawerItem(Icons.sell, 'Sell Books', context),
            _buildDrawerItem(Icons.history, 'Order History', context),
            _buildDrawerItem(Icons.assignment, 'Selling Book Status', context),
            _buildDrawerItem(Icons.privacy_tip, 'Privacy Policy', context),
            _buildDrawerItem(Icons.account_circle, 'Profile', context),
            // _buildDrawerItem(Icons.settings, 'Settings', context),
            _buildDrawerItem(Icons.info, 'About Us', context),
            Divider(color: Colors.grey),
            _buildDrawerItem(Icons.logout, 'Sign Out', context),
          ],
        ),
      ),
    );
  }

  ListTile _buildDrawerItem(IconData icon, String text, BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(text, style: TextStyle(color: Colors.white,fontFamily: 'Metropolis',fontWeight: FontWeight.w500)),
      onTap: () {
        // Handle navigation or actions here
        Navigator.pop(context); // Close the drawer
      },
    );
  }
}