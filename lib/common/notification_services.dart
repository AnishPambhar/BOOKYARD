

import 'dart:convert';
import 'dart:io';
import 'dart:math';


import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';



class NotificationServices {

  //initialising firebase message plugin
  FirebaseMessaging messaging = FirebaseMessaging.instance ;

  //initialising firebase message plugin
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin  = FlutterLocalNotificationsPlugin();



  //function to initialise flutter local notification plugin to show notifications for android when app is active
  void initLocalNotifications(BuildContext context, RemoteMessage message)async{
    var androidInitializationSettings = const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInitializationSettings = const DarwinInitializationSettings();

    var initializationSetting = InitializationSettings(
        android: androidInitializationSettings ,
        iOS: iosInitializationSettings
    );

    await _flutterLocalNotificationsPlugin.initialize(
        initializationSetting,
      onDidReceiveNotificationResponse: (payload){
          // handle interaction when app is active for android
          handleMessage(context, message);
      }
    );
  }

  void firebaseInit(BuildContext context){




    FirebaseMessaging.onMessage.listen((message) {

      RemoteNotification? notification = message.notification ;
      AndroidNotification? android = message.notification!.android ;

      if (kDebugMode) {
        print("notifications title:${notification!.title}");
        print("notifications body:${notification.body}");
        print('count:${android!.count}');
        print('data:${message.data.toString()}');
      }

      if(Platform.isIOS){
        forgroundMessage();
      }

      if(Platform.isAndroid){
        initLocalNotifications(context, message);
        showNotification(message);
      }
    });
  }


  void requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        announcement: true,
        badge: true,
        carPlay: true,
        criticalAlert: true,
        provisional: true,
        sound: true ,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) {
        print('user granted permission');
      }
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      if (kDebugMode) {
        print('user granted provisional permission');
      }
    } else {
      //appsetting.AppSettings.openNotificationSettings();
      if (kDebugMode) {
        print('user denied permission');
      }
    }
  }

  // function to show visible notification when app is active
  Future<void> showNotification(RemoteMessage message)async{

    AndroidNotificationChannel channel = AndroidNotificationChannel(
        message.notification!.android!.channelId.toString(),
      message.notification!.android!.channelId.toString() ,
      importance: Importance.max  ,
      showBadge: true ,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('jetsons_doorbell')
    );

     AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
      channel.id.toString(),
      channel.name.toString() ,
      channelDescription: 'your channel description',
      importance: Importance.high,
      priority: Priority.high ,
      playSound: true,
         icon: '@mipmap/ic_launcher',
      ticker: 'ticker' ,
         sound: channel.sound
    //     sound: RawResourceAndroidNotificationSound('jetsons_doorbell')
    //  icon: largeIconPath
    );

    const DarwinNotificationDetails darwinNotificationDetails = DarwinNotificationDetails(
      presentAlert: true ,
      presentBadge: true ,
      presentSound: true
    ) ;

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails
    );

    Future.delayed(Duration.zero , (){
      _flutterLocalNotificationsPlugin.show(
          0,
          message.notification!.title.toString(),
          message.notification!.body.toString(),
          notificationDetails ,
      );
    });

  }

  //function to get device token on which we will send the notifications
  Future<String> getDeviceToken() async {
    String? token = await messaging.getToken();
    return token!;
  }

  void isTokenRefresh()async{
    messaging.onTokenRefresh.listen((event) {
      event.toString();
      if (kDebugMode) {
        print('refresh');
      }
    });
  }

  //handle tap on notification when app is in background or terminated
  Future<void> setupInteractMessage(BuildContext context)async{

    // when app is terminated
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    if(initialMessage != null){
      handleMessage(context, initialMessage);
    }


    //when app ins background
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      handleMessage(context, event);
    });

  }

  void handleMessage(BuildContext context, RemoteMessage message) {

    // if(message.data['type'] =='msj'){
    //   Navigator.push(context,
    //       MaterialPageRoute(builder: (context) => MessageScreen(
    //         id: message.data['id'] ,
    //       )));
    // }
  }


  Future forgroundMessage() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }


}

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  NotificationServices notificationServices = NotificationServices();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    notificationServices.requestNotificationPermission();
    notificationServices.forgroundMessage();
    notificationServices.firebaseInit(context);
    notificationServices.setupInteractMessage(context);
    notificationServices.isTokenRefresh();

    notificationServices.getDeviceToken().then((value){
      if (kDebugMode) {
        print('device token');
        print(value);
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Notifications'),
      ),
      body: Center(
        child: TextButton(
          onPressed: () async {
            notificationServices.getDeviceToken().then((value) async {
              var data = {
                'message': {
                  'token': 'f37u_c0mSLSDDTPQC2gCvP:APA91bHspnSZt6hQjq0vxsLgNwCIY_XxT-b9-8inyyCcvnvQfTkGiE2MMaW-hqjnKyimhRgHDT1QD3IyhtPdl4iDZbBIlR5sOJ9yl8xc0SRVU7S0IIsVYG_7loNm43SEgNhwuJmNHxp0',
                  'notification': {
                    'title': 'Anish Pambhar',
                    'body': 'Subscribe to my channel',
                  },
                  'android': {
                    'notification': {
                      'sound': 'jetsons_doorbell', // Remove .mp3 extension
                      'notification_count': 23,
                    },
                  },
                  'data': {
                    'type': 'msj',
                    'id': 'Asif Taj'
                  }
                }
              };


              // Send the notification using HTTP v1
              await http.post(
                Uri.parse('https://fcm.googleapis.com/v1/projects/weather-50915/messages:send'),
                body: jsonEncode(data),
                headers: {
                  'Content-Type': 'application/json; charset=UTF-8',
                  'Authorization': 'Bearer ya29.c.c0ASRK0Ga40O9rOJxfI0UTnBYxPJdl_1-fHWMi28-cbyxby-lc1LjH8aMU7u2EzEHp77qvReBn4SrPM5xiYGwR-0nQrd01WK0bOCTs6g6l1AmGdniTbDBIsD0GQbmakNO6r1amYotg4W5QrhWvok3ziD0R9ODawjrEd_tzUrq9FxwE8qAFNemmE-fFKQRTvxIojcZk0m-ysieYWCfpJiEzWzTNtUxo7USoPLO3rBFAyeo8eYsYDHLMkX6lUkgcFarMz8nyRraCC8yNxQY37IwWy5K47LecZ6UmEnS9id5KtCYSAYupV26PbajKKRHUxnrcbMSipB30tZVmvRB7IeaqdAhSW-sj5rVTROusflJJUQdJ6IG10aAejQWyuwE387AY-8jcXblSzg9Q0nh7nh66luguv2B_6dM67lOy3cdu5zy5n5wbk_sQc63QSiIgfSfY8p2nIq0rmSZY-x9Qa496b6sgSt4zbcMJetZ-xfOXBSB99YI1BOUVlWI1kaRWJjB5k5v5uUfQzQoUikBB7mest92r2hs7cdk6UwcxamrY6nBdIxyOY8SXO9vzZkt8zWobSon28cMr47d8YO3OxygZ-8iqiu8WZ7mi8McgahdkU2tkfcll21nMs-bnM9ZqcF0Xqc2lbs7Obg7a3h1oY25WJWzUjZx6d9Sdr4boUYaqp9BhgXVrcFwny6gt3UasiuZISnoe0xeB3ZrV6X_oxWfaoXFaavdnvVwloanFz2mywgQq3iRgkp8S5F9Ur7Fb-UOloIU4zOFFMtqOjsg1_ZMpMkwnWY-WZ2qwl4qhkwRbnmQUxx_chc3BQcz_kF6-g6lntRRnF746oto6km3sOqR7pwUw7ooU_z_cZqv-WcoFeyakY5oYvYZqBfQ3de8-YXxgfYBh1kRtBcMUgutBe3F-MxVfqF3wyyYybOaImg7o4RM6X3ZYiuqvVnhIzwmm35Miuk_eSy-5WwBot4ctivUOgitaBs3-3WZ9i6OFZ_gWl6-RqaZ8jFIg4On',
                },
              ).then((response) {
                if (kDebugMode) {
                  print('Response: ${response.body}');
                }
              }).catchError((error) {
                if (kDebugMode) {
                  print('Error: $error');
                }
              });
            });
          },
          child: Text('Send Notifications'),
        ),

      ),
    );
  }
}
