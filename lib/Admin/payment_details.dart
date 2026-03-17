import 'dart:convert';

import 'package:book_yard/Auth/getkey.dart';
import 'package:book_yard/Provider/orderdetailsprovider.dart';
import 'package:book_yard/common/notification_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;

class PaymentOrderDetails extends StatefulWidget {
  final String orderId;

  PaymentOrderDetails({required this.orderId});

  @override
  _PaymentOrderDetailsState createState() => _PaymentOrderDetailsState();
}

class _PaymentOrderDetailsState extends State<PaymentOrderDetails> {
  final Color themeColor = Color(0xFF73673D);
  NotificationServices notificationServices = NotificationServices();
  @override
  void initState() {
    super.initState();
    final orderProvider =
        Provider.of<OrderDetailsProvider>(context, listen: false);
    orderProvider.fetchOrderDetails(widget.orderId);
    EasyLoading.show(status: 'Loading...');
    notificationServices.requestNotificationPermission();
    notificationServices.forgroundMessage();
    notificationServices.firebaseInit(context);
    notificationServices.setupInteractMessage(context);
    notificationServices.isTokenRefresh();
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

  Future<void> _markAsDone(BuildContext context) async {
    final orderProvider =
        Provider.of<OrderDetailsProvider>(context, listen: false);
    String userId = orderProvider.bookDetails!.get('bookId').toString();
    // Calculate the commission based on the order price
    double price =
        double.tryParse(orderProvider.bookDetails!.get('price').toString()) ??
            0.0;
    double commission = price * 0.1; // 10% commission

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(
          "Confirmation",
          style: TextStyle(
            color: Color(0xFF73673D), // Custom color
            fontFamily: 'Metropolis', // Custom font family
          ),
        ),
        content: Text(
          "Are you sure you want to mark this order as paid?",
          style: TextStyle(
            fontFamily: 'Metropolis', // Custom font family
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: Text(
              "Cancel",
              style: TextStyle(
                color: Color(0xFF73673D), // Custom color
                fontFamily: 'Metropolis', // Custom font family
              ),
            ),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Navigator.of(context).pop(); // Close the dialog

              try {
                DateTime now = DateTime.now();

                // Format the date and time as 'dd/MM/yyyy - hh:mm a'
                String formattedDate =
                    DateFormat('dd/MM/yyyy - h:mm a').format(now);

                // Updating payment status, history, and commission in Firestore
                await FirebaseFirestore.instance
                    .collection('orders') // Your collection name
                    .doc(widget.orderId)
                    .update({
                  'PaymentDone': true,
                  'History': true,
                  'commission': commission, // Store the commission
                  'paymentTime':
                      formattedDate, // Store the formatted date and time as a string
                });

                Provider.of<OrderDetailsProvider>(context, listen: false)
                    .setPaymnet(true);

                // Fetch FCM tokens and send notifications
                final fcmTokens = await getFCMTokensFromBook(userId);
                print(fcmTokens);

                if (fcmTokens != null && fcmTokens.isNotEmpty) {
                  for (String token in fcmTokens) {
                    // Send notification for each token
                    await sendNotification(token);
                    print(token);
                  }
                }

                // Check if the widget is still mounted before showing SnackBar
                if (mounted) {
                  _showCustomSnackBar(
                      context, "Payment marked as done!", Colors.green);
                }
              } catch (e) {
                // Display error message using Snackbar
                if (mounted) {
                  _showCustomSnackBar(
                      context, "Error marking payment: $e", Colors.red);
                }
              }
            },
            child: Text(
              "Confirm",
              style: TextStyle(
                color: Color(0xFF73673D), // Custom color
                fontFamily: 'Metropolis', // Custom font family
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<List<String>?> getFCMTokensFromBook(String bookId) async {
    // Step 1: Get the book document based on the bookId
    final bookDoc =
        await FirebaseFirestore.instance.collection('books').doc(bookId).get();

    if (bookDoc.exists) {
      // Step 2: Retrieve the user ID (uid) from the book document
      final uid = bookDoc.data()?['uid'];

      if (uid != null) {
        // Step 3: Get the user document based on the uid
        final userDoc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();

        if (userDoc.exists) {
          // Step 4: Return the list of FCM tokens from the user document
          return List<String>.from(userDoc.data()?['fcmToken'] ??
              []); // Adjust according to your structure
        }
      }
    }

    // Return null if no FCM tokens are found
    return null;
  }

  Future<void> sendNotification(String token) async {
    GetServiceKey getServerKey = GetServiceKey();
    String key = await getServerKey.getSericeKeyToken();
    print(key);
    var data = {
      'message': {
        'token': token,
        'notification': {
          'title': 'Anish Pambhar',
          'body': ' your payment is done ',
        },
        'android': {
          'notification': {
            'sound': 'jetsons_doorbell', // Remove .mp3 extension
            'notification_count': 23,
          },
        },
        'data': {'type': 'msj', 'id': 'Asif Taj'}
      }
    };

    // Send the notification using HTTP v1
    await http.post(
      Uri.parse(
          'https://fcm.googleapis.com/v1/projects/weather-50915/messages:send'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Metropolis',
              color: Colors.white,
              fontSize: 24),
        ),
        backgroundColor: themeColor,
        elevation: 0,
        leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back, color: Colors.white)),
      ),
      body: Padding(
          padding: const EdgeInsets.only(left: 15, top: 16),
          child: Consumer<OrderDetailsProvider>(
            builder: (context, orderProvider, child) {
              final priceString =
                  orderProvider.bookDetails?.get('price')?.toString();
              final price =
                  (priceString != null && double.tryParse(priceString) != null)
                      ? double.parse(priceString)
                      : 0.0; // Default to 0.0 if invalid
              if (orderProvider.bookDetails == null) {
                return Center(); // Loading indicator
              } else {
                EasyLoading.dismiss();
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product details
                      Row(
                        children: [
                          Container(
                            height: 100,
                            width: 100,
                            color: Colors.black87,
                            child: Image.network(orderProvider.imageUrl ??
                                'https://via.placeholder.com/150'), // Default image
                          ),
                          SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '#${widget.orderId}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                ),
                              ),
                              SizedBox(
                                height: 4,
                              ),
                              Text(
                                orderProvider.bookDetails!.get('title') ??
                                    'Unknown Title',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              RichText(
                                text: TextSpan(
                                  text: 'Completed on  ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Metropolis',
                                    color: Colors.grey[700],
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: orderProvider.orderDetaiils
                                              ?.get('sellerHandoverTime') ??
                                          'Unknown time', // Correct conversion
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      // Price and offers
                      Text(
                        '₹${orderProvider.bookDetails!.get('price') ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                        ),
                      ),
                      Divider(
                        color: Colors.grey,
                        endIndent: 15,
                      ),
                      Center(
                        child: Text(
                          "Seller Payment",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Metropolis',
                              color: Color(0xff73673d)),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Seller Name: Anish Pambhar",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis'),
                      ),
                      Text(
                        "Buyer Name: John Adam",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis'),
                      ),
                      SizedBox(height: 10),
                      (orderProvider.Paymnet == true)
                          ? Center(
                              child: Text(
                                'Successfully Handover',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Text(
                                    "Amount Left to Pay",
                                    style: TextStyle(
                                        fontSize: 19,
                                        color: Color(0xff73673d),
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Metropolis'),
                                  ),
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                RichText(
                                  text: TextSpan(
                                    text: 'Seller owes :',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Metropolis',
                                      color: Colors.black,
                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            ' ₹${(price * 0.9).toInt()}', // Use price safely here
                                        style: TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    text: 'commission : ',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Metropolis',
                                      color: Colors.black,
                                    ),
                                    children: <TextSpan>[
                                      TextSpan(
                                        text:
                                            ' ₹${(price * 0.1).toInt()}', // And here as well
                                        style: TextStyle(
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 30, right: 30, top: 50),
                                  child: ElevatedButton(
                                    onPressed: () => _markAsDone(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      padding:
                                          EdgeInsets.symmetric(vertical: 15),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.check_circle_outline,
                                            size: 20, color: Colors.white),
                                        SizedBox(width: 8),
                                        Text(
                                          'Mark as Done',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ],
                  ),
                );
              }
            },
          )),
    );
  }
}
