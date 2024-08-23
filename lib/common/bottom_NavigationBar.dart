import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

class BottomBar extends StatefulWidget {
  const BottomBar({Key? key}) : super(key: key);

  @override
  _BottomBarState createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return CurvedNavigationBar(
      backgroundColor: Color(0xff73673d), // Background color of the main content area
      color: Colors.black, // Color of the navigation bar
      buttonBackgroundColor: Colors.white, // Color of the selected item
      height: 60,
      animationDuration: Duration(milliseconds: 300),
      index: _selectedIndex,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      items: <Widget>[
        Icon(Icons.home, size: 30, color: _selectedIndex == 0 ? Colors.brown : Colors.grey),
        Icon(Icons.shopping_bag_outlined, size: 30, color: _selectedIndex == 1 ? Colors.brown : Colors.grey),
        Icon(Icons.person_outline, size: 30, color: _selectedIndex == 2 ? Colors.brown : Colors.grey),
      ],
    );
  }
}
