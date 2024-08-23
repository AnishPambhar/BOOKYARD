import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/order.dart';
import 'package:book_yard/Screens/sell_status.dart';
import 'package:book_yard/Screens/sell_tracling.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}
