import 'dart:convert';

import 'package:book_yard/Auth/getkey.dart';
import 'package:book_yard/Screens/Home.dart';
import 'package:book_yard/Screens/successful.dart';
import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:book_yard/common/notification_services.dart';
import 'package:book_yard/common/round_textfield.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../common/round_button.dart';
import 'package:http/http.dart' as http;

class Confirmation extends StatefulWidget {
  final String bookid;
  const Confirmation({Key? key, required this.bookid}) : super(key: key);

  @override
  State<Confirmation> createState() => _ConfirmationState();
}

class _ConfirmationState extends State<Confirmation> {
  NotificationServices notificationServices = NotificationServices();
  final FirestoreService _firestoreService = FirestoreService();
  TextEditingController txtName = TextEditingController();
  TextEditingController txtMobile = TextEditingController();
  TextEditingController txtDateTime = TextEditingController();
  DateTime? selectedDate;
  TextEditingController txtPlace = TextEditingController(); // Controller for place selection
  List<String> places = ['Dr s & ss Ghandhiy', 'Sect', 'AthavaGate',]; // List of available places
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    notificationServices.requestNotificationPermission();
    notificationServices.forgroundMessage();
    notificationServices.firebaseInit(context);
    notificationServices.setupInteractMessage(context);
    notificationServices.isTokenRefresh();

  }
  @override
  void dispose() {
    txtName.dispose();
    txtMobile.dispose();
    txtDateTime.dispose();
    txtPlace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Image.asset(
                  "assets/confirmation.png",
                  height: MediaQuery.of(context).size.height * 0.17,
                ),
              ),
            ),
            Text(
              "Are You Sure\nBuy This Book ??",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Metropolis',
                color: Color(0xff73673d),
                fontWeight: FontWeight.bold,
                fontSize: 40,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
              child: RoundTextfield(
                hintText: "Name",
                controller: txtName,
              ),
            ),
            const SizedBox(height: 25),
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20),
              child: RoundTextfield(
                hintText: "WhatsApp No",
                controller: txtMobile,
                keyboardType: TextInputType.phone,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: TextField(
                controller: txtDateTime,
                readOnly: true,
                onTap: () {
                  _selectDateTime(context);
                },
                decoration: InputDecoration(
                  hintText: "Select Date & Time",
                  suffixIcon:
                  Icon(Icons.calendar_today, color: Color(0xff73673d)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xff73673d)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xff73673d)),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: TextField(
                controller: txtPlace,
                readOnly: true,
                onTap: () {
                  _showCupertinoPlaceDialog(context); // Open the dialog box when tapped
                },
                decoration: InputDecoration(
                  hintText: "Choose Place",
                  suffixIcon: Icon(Icons.place, color: Color(0xff73673d)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xff73673d)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Color(0xff73673d)),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 20, left: 10, right: 10),
              child: Text(
                'Please Fill This Detail And confirm your booking. You will receive a confirmation message on WhatsApp in a few hours.',
                style: TextStyle(
                    fontSize: 17,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 50, left: 25, right: 25),
              child: RoundButton(
                title: "Confirm",
                  onPressed: () async {
                    EasyLoading.show(status: 'Processing...');
                    try {
                      final userId = FirebaseAuth.instance.currentUser?.uid;
                      print("Firebase User ID: $userId");

                      final bookId = widget.bookid;

                      if (userId != null && bookId.isNotEmpty) {
                        if (txtName.text.isNotEmpty &&
                            txtMobile.text.isNotEmpty &&
                            txtDateTime.text.isNotEmpty &&
                            txtPlace.text.isNotEmpty) {

                          final actualUserId = await _firestoreService.getUserId(userId);

                          if (actualUserId != null) {
                            print(actualUserId);
                            await _firestoreService.addOrder(
                              userId: userId,
                              bookId: bookId,
                              name: txtName.text,
                              whatsappNumber: txtMobile.text,
                              time: txtDateTime.text,
                              place: txtPlace.text,
                              context: context,
                            );
                            // await FirebaseFirestore.instance.collection('books').doc(bookId).update({
                            //   'selled': true,
                            // });
                            // Step 2: Retrieve FCM tokens
                            final fcmTokens = await getFCMTokensFromBook(bookId);
                            print(fcmTokens);
                            if (fcmTokens != null && fcmTokens.isNotEmpty) {
                              for (String token in fcmTokens) {
                                // Step 3: Send notification for each token
                                await sendNotification(token); // Implement this function to send notifications
                                print(token);
                              }
                              if (mounted) _showCustomSnackBar(context, 'Order Confirmed!', Colors.green);
                            } else {
                              if (mounted) _showCustomSnackBar(context, 'FMC Empty', Colors.red);
                            }
                          } else {
                            if (mounted) _showCustomSnackBar(context, 'Failed to retrieve user ID', Colors.red);
                          }
                        } else {
                          if (mounted) _showCustomSnackBar(context, 'Please fill all the fields', Colors.red);
                        }
                      } else {
                        if (mounted) _showCustomSnackBar(context, 'Failed to confirm order', Colors.red);
                      }
                    } catch (e) {
                      print(e.toString());
                      if (mounted) _showCustomSnackBar(context, 'Error: ${e.toString()}', Colors.red);
                    } finally {
                      EasyLoading.dismiss();
                    }
                  }




              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCupertinoPlaceDialog(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        return CupertinoActionSheet(
          title: Text(
            'Choose Place',
            style: TextStyle(
              color: Color(0xff73673d), // Custom color
              fontFamily: 'Metropolis', // Custom font
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          actions: places.map((place) {
            return CupertinoActionSheetAction(
              onPressed: () {
                txtPlace.text = place; // Set the selected place in the text field
                Navigator.pop(context); // Close the dialog after selection
              },
              child: Text(
                place,
                style: TextStyle(
                  color: Color(0xff73673d), // Custom color
                  fontFamily: 'Metropolis', // Custom font
                  fontSize: 18,
                ),
              ),
            );
          }).toList(),
          cancelButton: CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context); // Close the dialog without selection
            },
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xff73673d), // Custom color for cancel button
                fontFamily: 'Metropolis', // Custom font
                fontSize: 18,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<List<String>?> getFCMTokensFromBook(String bookId) async {
    // Step 1: Get the book document based on the bookId
    final bookDoc = await FirebaseFirestore.instance.collection('books').doc(bookId).get();

    if (bookDoc.exists) {
      // Step 2: Retrieve the user ID (uid) from the book document
      final uid = bookDoc.data()?['uid'];

      if (uid != null) {
        // Step 3: Get the user document based on the uid
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (userDoc.exists) {
          // Step 4: Return the list of FCM tokens from the user document
          return List<String>.from(userDoc.data()?['fcmToken'] ?? []); // Adjust according to your structure
        }
      }
    }

    // Return null if no FCM tokens are found
    return null;
  }
  Future<void> sendNotification(String token) async {
      GetServiceKey getServerKey =GetServiceKey();
      String key = await getServerKey.getSericeKeyToken();
      print(key);
    var data = {
      'message': {
        'token': token,
        'notification': {
          'title': 'Selled',
          'body': 'Your Book is selled',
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
        'Authorization': 'Bearer $key',
      },
    ).then((response) {
      if (kDebugMode) {
        print('Response: ${response.body}');
      }
    }).catchError((error) {
      if (kDebugMode) {
        print('Error sending notification: $error');
      }
    });
  }

  Future<void> _selectDateTime(BuildContext context) async {
    // Define your custom color
    final Color themeColor = Color(0xFF73673D);

    // Show DatePicker with customized color
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: themeColor, // Header background color (selected date)
              onPrimary: Colors.white, // Header text color
              onSurface: themeColor, // Body text color (date cells)
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: themeColor, // Button text color (OK/Cancel)
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // Show TimePicker with customized color
      TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (BuildContext context, Widget? child) {
          return Theme(
            data: ThemeData.light().copyWith(
              colorScheme: ColorScheme.light(
                primary: themeColor, // Header background color (selected time)
                onPrimary: Colors.white, // Header text color
                onSurface: themeColor, // Body text color (time cells)
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: themeColor, // Button text color (OK/Cancel)
                ),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          selectedDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );

          // Format the selected date and time into a 12-hour format
          String formattedDateTime =
          DateFormat('dd/MM/yyyy - hh:mm a').format(selectedDate!);
          txtDateTime.text =
              formattedDateTime; // Set formatted date and time in the TextField
        });
        _showCupertinoConfirmationDialog(
            context); // Show Cupertino confirmation dialog
      }
    }
  }

  void _showCupertinoConfirmationDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Date & Time Selected',
            style: TextStyle(
                color: Color(0xff73673d), fontWeight: FontWeight.bold),
          ),
          content: Text(
            'You have selected: ${txtDateTime.text}',
            style: TextStyle(color: Colors.black54),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK', style: TextStyle(color: Color(0xff73673d))),
            ),
          ],
        );
      },
    );
  }

  void _showCustomSnackBar(BuildContext context, String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      duration: Duration(seconds: 3),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String?> getUserId(String uid) async {
    try {
      final userDoc = await _db.collection('users').doc(uid).get();
      if (userDoc.exists) {
        return userDoc.data()?[
        'userId']; // Adjust according to the field name in your Firestore
      }
    } catch (e) {
      print('Error getting user ID: $e');
    }
    return null;
  }

  Future<void> addOrder({
    required String userId,
    required String bookId,
    required String name,
    required String whatsappNumber,
    required String time,
    required String place,
    required BuildContext context,
  }) async {
    final orderId = _db.collection('orders').doc().id; // Generate a unique order ID

    // Format the current date and time
    String formattedDate = DateFormat('dd/MM/yyyy - hh:mm a').format(DateTime.now());

    try {
      await _db.collection('orders').doc(orderId).set({
        'userId': userId,
        'bookId': bookId,
        'name': name,
        'whatsappNumber': whatsappNumber,
        'time': time,
        'place': place,
        'sellerHandoverTime': "",
        'orderId': orderId,
        'orderconfirmed': false,
        'pickup': false,
        'SellerHandover': false,
        'BuyerHandover': false,
        'SellerConfirmed': false,
        'SellerConfirmedTime': false,
        'BuyerConfirmedTime': false,
        'HandOverDone': false,
        'History': false,
        'CancelDate':'',
        'position':'',
        'CancelOrder': false,
        'Delivered': false,
        'PaymentDone': false,
        'createdAt': formattedDate, // Store the formatted date here
      });

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => Successful()),
            (route) => false,
      );
    } catch (error) {
      _showCustomSnackBar(context, 'Error: ${error.toString()}', Colors.red);
    }
  }

  void _showCustomSnackBar(BuildContext context, String message, Color color) {
    final snackBar = SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      duration: Duration(seconds: 3),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
