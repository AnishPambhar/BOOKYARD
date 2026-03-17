import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/order.dart';
import 'package:book_yard/Screens/profile/profile.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

import '../Screens/search_buy.dart';
import 'drawaer.dart';

class BottomBar extends StatefulWidget {
  final int initialIndex;
  const BottomBar({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  _BottomBarState createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar> {
  int _selectedIndex = 0;

  // This method returns the corresponding page based on the index
  Widget getPage(int index) {
    switch (index) {
      case 0:
        return HomeScreen();
      case 1:
        return MyOrdersPage();
      case 2:
        return ProfilePage();
      default:
        return HomeScreen();
    }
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) {
                    return SearchBuy();
                  }),
                );
              },
              child: Icon(Icons.search_rounded, color: Colors.white),
            ),
          ),
        ],
        backgroundColor: Color(0xff73673d),
      )
          : null, // AppBar only when _selectedIndex is 0
      body: getPage(_selectedIndex), // Display the selected page
      drawer: CustomDrawer(),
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
          Icon(Icons.home, size: 30,
              color: _selectedIndex == 0 ? Colors.brown : Colors.grey),
          Icon(Icons.shopping_bag_outlined, size: 30,
              color: _selectedIndex == 1 ? Colors.brown : Colors.grey),
          Icon(Icons.person_outline, size: 30,
              color: _selectedIndex == 2 ? Colors.brown : Colors.grey),
        ],
      ),
    );
  }
}
