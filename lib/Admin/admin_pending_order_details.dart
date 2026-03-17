import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Auth/getkey.dart';
import 'package:book_yard/Provider/orderdetailsprovider.dart';
import 'package:book_yard/common/notification_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:flutter_easyloading/flutter_easyloading.dart';

class PendingOrderDetails extends StatefulWidget {
  final String orderId;

  PendingOrderDetails({required this.orderId});

  @override
  _PendingOrderDetailsState createState() => _PendingOrderDetailsState();
}

class _PendingOrderDetailsState extends State<PendingOrderDetails> {
  final Color themeColor = Color(0xFF73673D);
  String? imageUrl;
  DateTime? selectedDateTime;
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

  Future<void> _selectDateTime(BuildContext context,
      {bool isseller = false}) async {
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
              primary: themeColor,
              onPrimary: Colors.white,
              onSurface: themeColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: themeColor,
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
                primary: themeColor,
                onPrimary: Colors.white,
                onSurface: themeColor,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(
                  foregroundColor: themeColor,
                ),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
        _showCupertinoConfirmationDialog(
            context, isseller); // Pass isseller to confirmation dialog
      }
    }
  }

// Cupertino Confirmation Dialog Box
  Future<void> _showCupertinoConfirmationDialog(
      BuildContext context, bool isseller) async {
    final formattedDate =
        DateFormat('dd/MM/yyyy hh:mm a').format(selectedDateTime!);

    return showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Date and Time'),
          content: Text('You selected $formattedDate. Confirm?'),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              textStyle: TextStyle(color: Color(0xFF73673D)),
            ),
            CupertinoDialogAction(
              child: Text('Confirm'),
              onPressed: () async {
                await _storeHandoverTime(
                    isseller: isseller); // Store based on seller/buyer
                Navigator.of(context).pop(); // Close the dialog
              },
              textStyle: TextStyle(color: Color(0xFF73673D)),
            ),
          ],
        );
      },
    );
  }


// Store the selected date and time to Firestore
  Future<void> _storeHandoverTime({required bool isseller}) async {
    String fieldName = isseller ? 'sellerHandoverTime' : 'time';

    // Format the selected date and time as a string in 12-hour format
    String formattedDateTime =
    DateFormat('dd/MM/yyyy - hh:mm a').format(selectedDateTime!);

    try {
      // Build the map of fields to update
      Map<String, dynamic> updateData = {
        fieldName: formattedDateTime, // Store handover time as a string
      };

      // If seller, also update the SellerConfirmedTime field
      if (isseller) {
        updateData['SellerConfirmedTime'] = true;
        updateData['BuyerConfirmedTime'] = false;
      } else {
        updateData['BuyerConfirmedTime'] = true;
        updateData['SellerConfirmedTime'] = false;
      }

      // Update Firestore document
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update(updateData);

      // Update provider state
      if (isseller) {
        Provider.of<OrderDetailsProvider>(context, listen: false)
            .updateSellerHandoverTime(formattedDateTime);
      } else {
        Provider.of<OrderDetailsProvider>(context, listen: false)
            .updateBuyerHandoverTime(formattedDateTime);
      }

      // Get FCM tokens based on role
      final fcmTokens = await getFCMTokensBasedOnRole(context, isseller);
      print(fcmTokens);

      // If tokens are found, send notifications
      if (fcmTokens != null && fcmTokens.isNotEmpty) {
        for (String token in fcmTokens) {
          // Send notification for each token
          await sendNotification(token); // Implement this function to send notifications
          print(token);
        }
      }

      // Show success message
      _showCustomSnackBar(
        context,
        isseller
            ? 'Seller Handover $formattedDateTime time updated successfully!'
            : 'Buyer Handover $formattedDateTime time updated successfully!',
        Colors.green,
      );
    } catch (e) {
      // Show error message
      _showCustomSnackBar(
        context,
        'Failed to set Time: $e',
        Colors.red,
      );
    }
  }


  Future<List<String>?> getFCMTokensBasedOnRole(BuildContext context, bool isseller) async {
    final orderProvider =
    Provider.of<OrderDetailsProvider>(context, listen: false);
    orderProvider.fetchOrderDetails(widget.orderId);
    String? userId;

    try {
      if (isseller) {
        // Fetch userId from bookDetails (seller case)
        if (orderProvider.bookDetails != null) {
          userId = orderProvider.bookDetails!.get('uid');
        }
      } else {
        // Fetch userId from orderDetails (buyer case)
        if (orderProvider.orderDetaiils != null) {
          userId = orderProvider.orderDetaiils!.get('userId');
        }
      }

      // Fetch the FCM tokens if userId is found
      if (userId != null) {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        if (userDoc.exists) {
          // Return the list of FCM tokens
          return List<String>.from(userDoc.data()?['fcmToken'] ?? []);
        }
      }
    } catch (e) {
      print('Error fetching FCM tokens: $e');
    }

    // Return null if no FCM tokens are found
    return null;
  }
  Future<List<String>> getFCMTokens(BuildContext context) async {
    final orderProvider = Provider.of<OrderDetailsProvider>(context, listen: false);
    orderProvider.fetchOrderDetails(widget.orderId);

    String? buyerUserId;
    String? sellerUserId;
    List<String> fcmTokens = [];

    try {
      // Fetch buyerUserId from orderDetails
      if (orderProvider.orderDetaiils != null) {
        buyerUserId = orderProvider.orderDetaiils!.get('userId');
      }

      // Fetch sellerUserId from bookDetails
      if (orderProvider.bookDetails != null) {
        sellerUserId = orderProvider.bookDetails!.get('uid');
      }

      // Fetch buyer's FCM tokens if buyerUserId is found
      if (buyerUserId != null) {
        final buyerDoc = await FirebaseFirestore.instance.collection('users').doc(buyerUserId).get();
        if (buyerDoc.exists) {
          final buyerTokens = List<String>.from(buyerDoc.data()?['fcmToken'] ?? []);
          fcmTokens.addAll(buyerTokens);  // Add buyer tokens to the list
        }
      }

      // Fetch seller's FCM tokens if sellerUserId is found
      if (sellerUserId != null) {
        final sellerDoc = await FirebaseFirestore.instance.collection('users').doc(sellerUserId).get();
        if (sellerDoc.exists) {
          final sellerTokens = List<String>.from(sellerDoc.data()?['fcmToken'] ?? []);
          fcmTokens.addAll(sellerTokens);  // Add seller tokens to the list
        }
      }
    } catch (e) {
      print('Error fetching FCM tokens: $e');
    }

    // Return the combined FCM tokens list
    return fcmTokens;
  }

  Future<void> sendNotification(String token) async {
    GetServiceKey getServerKey =GetServiceKey();
    String key = await getServerKey.getSericeKeyToken();
    print(key);
    var data = {
      'message': {
        'token': token,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Pending Order',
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
            if (orderProvider.bookDetails == null) {
              return Center(); // Loading indicator
            } else {
              // Close loading when data is fetched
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
                              "#${widget.orderId}",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              orderProvider.bookDetails!.get('title') ??
                                  'Unknown Title',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 4),
                            Text(
                              orderProvider.bookDetails!.get('publisher') ??
                                  'Unknown Publisher',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                fontFamily: 'Metropolis',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    // Price and offers
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '₹${orderProvider.bookDetails!.get('price') ?? 'N/A'}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Metropolis',
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if (orderProvider
                                      .sellerHandoverTime!.isNotEmpty &&
                                  orderProvider.buyerHandoverTime!.isNotEmpty) {
                                try {
                                  await FirebaseFirestore.instance
                                      .collection('orders')
                                      .doc(widget.orderId)
                                      .update({
                                    'SellerConfirmedTime': true,
                                    'BuyerConfirmedTime': true,
                                  });

                                  // Navigate back to bottom bar
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          AdminBottomBar(initialIndex: 2),
                                    ),
                                    (Route<dynamic> route) =>
                                        false, // This ensures all previous routes are removed.
                                  );
                                  final fcmTokens = await getFCMTokens(context);
                                  print(fcmTokens);

                                  // If tokens are found, send notifications
                                  if (fcmTokens.isNotEmpty) {
                                    for (String token in fcmTokens) {
                                      // Send notification for each token
                                      await sendNotification(token); // Implement this function to send notifications
                                      print(token);
                                    }
                                  }
                                  _showCustomSnackBar(
                                    context,
                                    'Successfully set time for handover',
                                    Colors.green,
                                  );
                                } catch (e) {
                                  _showCustomSnackBar(
                                    context,
                                    'Failed to set time: $e',
                                    Colors.red,
                                  );
                                }
                              } else {
                                // If one of the times is null, show a custom Snackbar
                                _showCustomSnackBar(
                                  context,
                                  'Seller or Buyer handover time is empty',
                                  Colors.red,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 15),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 20, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Colors.grey,
                      endIndent: 15,
                    ),
                    Center(
                      child: Text(
                        "Buyer Handover Time",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Color(0xff73673d)),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Buyer Name: John Adam",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis'),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Date & Time",
                      style: TextStyle(
                          fontSize: 19,
                          color: Color(0xff73673d),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis'),
                    ),
                    Text(
                      orderProvider.buyerHandoverTime ?? '',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 20, bottom: 20, right: 20, left: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Change Button
                          OutlinedButton(
                            onPressed: () {
                              _selectDateTime(
                                  context); // Open date and time picker
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.blue,
                              side: BorderSide(color: Colors.blue, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 15),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.access_time,
                                    size: 20, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'Change',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                      color: Colors.grey,
                      endIndent: 15,
                    ),
                    Center(
                      child: Text(
                        "Seller Handover Time",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Color(0xff73673d),
                        ),
                      ),
                    ),
                    Text(
                      "Seller Name: Frankalin Adam",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Metropolis',
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Date & Time",
                      style: TextStyle(
                        fontSize: 19,
                        color: Color(0xff73673d),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Metropolis',
                      ),
                    ),
                    Text(
                      (orderProvider.sellerHandoverTime?.isEmpty ??
                              true) // Check if sellerHandoverTime is null or empty
                          ? "#Set Time"
                          : orderProvider
                              .sellerHandoverTime!, // Use the non-null assertion operator here
                      style: TextStyle(
                        fontSize: 16,
                        color:
                            (orderProvider.sellerHandoverTime?.isEmpty ?? true)
                                ? Colors.redAccent
                                : Colors.black,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Metropolis',
                      ),
                    ),

                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: ElevatedButton(
                        onPressed: () {
                          _selectDateTime(context, isseller: true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                        ),
                        child: Row(
                          children: [
                            Container(
                              child: Row(
                                children: [
                                  Icon(Icons.timer_outlined,
                                      size: 20, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    orderProvider.sellerHandoverTime!.isEmpty
                                        ? 'Set Time'
                                        : 'Change Time',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
