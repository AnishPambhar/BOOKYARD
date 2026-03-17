import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Admin/admin_pending_order_details.dart';
import 'package:book_yard/Auth/sign%20in.dart';
import 'package:book_yard/Auth/splash_home_screen.dart';
import 'package:book_yard/Auth/welcome_view.dart';
import 'package:book_yard/Provider/newbookprovider.dart';
import 'package:book_yard/Provider/orderdetailsprovider.dart';
import 'package:book_yard/Provider/orderprovider.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/sell_book.dart';
import 'package:book_yard/Screens/sell_tracling.dart';
import 'package:book_yard/common/notification_services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

import 'Provider/bookprovider.dart';
import 'Screens/profile/profile.dart';
import 'common/bottom_NavigationBar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => BookProvider()), // Provide the BookProvider
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => OrderDetailsProvider()),
        ChangeNotifierProvider(create: (_) => NewBookProvider()),
      ],
      child: MyApp(),
    ),
  );
  configLoading();
}

void configLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.circle
    ..loadingStyle = EasyLoadingStyle.custom
    ..backgroundColor = Colors.black87
    ..indicatorColor = Colors.white
    ..textColor = Colors.white
    ..maskColor = Colors.black.withOpacity(0.5)
    ..userInteractions = false;
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home:SplashHome(),
      builder: EasyLoading.init(),
    );
  }
}
