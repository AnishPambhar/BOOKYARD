import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Auth/getkey.dart';
import 'package:book_yard/Provider/orderdetailsprovider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:flutter_easyloading/flutter_easyloading.dart';

class HamndOverDetails extends StatefulWidget {
  final String orderId;

  HamndOverDetails({required this.orderId});

  @override
  _HamndOverDetailsState createState() => _HamndOverDetailsState();
}

class _HamndOverDetailsState extends State<HamndOverDetails> {
  final Color themeColor = Color(0xFF73673D);
  DocumentSnapshot? bookDetails;
  String? imageUrl;
  DateTime? selectedDateTime;

  @override
  void initState() {
    super.initState();
    final orderProvider =
        Provider.of<OrderDetailsProvider>(context, listen: false);
    orderProvider.fetchOrderDetails(widget.orderId);
    EasyLoading.show(status: 'Loading...');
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
      final orderProvider =
          Provider.of<OrderDetailsProvider>(context, listen: false);
      orderProvider.fetchOrderDetails(widget.orderId);

      // Build the map of fields to update
      Map<String, dynamic> updateData = {
        fieldName: formattedDateTime, // Store handover time as a string
      };

      // If seller, also update the SellerConfirmedTime field
      if (isseller) {
        updateData['SellerConfirmedTime'] = true;
        updateData['BuyerConfirmedTime'] = false;
        final fcmTokens = await getFCMTokensBasedOnRole(context, false);
        print(fcmTokens);

        // If tokens are found, send notifications
        if (fcmTokens != null && fcmTokens.isNotEmpty) {
          for (String token in fcmTokens) {
            // Send notification for each token
            await sendNotification(
                token, false); // Implement this function to send notifications
            print(token);
          }
        }
      } else {
        updateData['BuyerConfirmedTime'] = true;
        updateData['SellerConfirmedTime'] = false;
        if (orderProvider.orderDetaiils!.get('SellerHandover') == false) {
          final fcmTokens = await getFCMTokensBasedOnRole(context, true);
          print(fcmTokens);

          // If tokens are found, send notifications
          if (fcmTokens != null && fcmTokens.isNotEmpty) {
            for (String token in fcmTokens) {
              // Send notification for each token
              await sendNotification(token,
                  false); // Implement this function to send notifications
              print(token);
            }
          }
        }
      }

      // Update Firestore document
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update(updateData);

      // Call setState to rebuild the UI if necessary
      setState(() {
        // Update any relevant state variables here, if needed
      });

      // Update provider state
      if (isseller) {
        Provider.of<OrderDetailsProvider>(context, listen: false)
            .updateSellerHandoverTime(formattedDateTime);
      } else {
        Provider.of<OrderDetailsProvider>(context, listen: false)
            .updateBuyerHandoverTime(formattedDateTime);
      }
      // Get FCM tokens based on role

      // Show success message with the correct message based on seller/buyer
      _showCustomSnackBar(
        context,
        isseller
            ? 'Seller Handover $formattedDateTime time updated successfully!'
            : 'Buyer Handover $formattedDateTime time updated successfully!',
        Colors.green,
      );
    } catch (e) {
      // Show error message in case of failure
      _showCustomSnackBar(
        context,
        'Failed to set Time: $e',
        Colors.red,
      );
    }
  }

  Future<void> sendNotification(String token, bool type) async {
    GetServiceKey getServerKey = GetServiceKey();
    String key = await getServerKey.getSericeKeyToken();
    print(key);
    var data;
    if (type == true) {
      data = {
        'message': {
          'token': token,
          'notification': {
            'title': 'Anish Pambhar',
            'body': 'Book handover done',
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
    } else {
      data = {
        'message': {
          'token': token,
          'notification': {
            'title': 'Anish Pambhar',
            'body': 'Change a time from Buyer so new time i am give ',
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
    }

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

  Future<List<String>?> getFCMTokensBasedOnRole(
      BuildContext context, bool isseller) async {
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
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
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

  Future<void> _showConfirmationDialog(
      BuildContext context, String handoverType) async {
    String handoverTitle = handoverType == 'BuyerHandover'
        ? 'Confirm Buyer Handover'
        : 'Confirm Seller Handover';
    String handoverMessage = handoverType == 'BuyerHandover'
        ? 'Are you sure you want to hand over this order as Buyer?'
        : 'Are you sure you want to hand over this order as Seller?';

    showCupertinoDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return CupertinoAlertDialog(
          title: Text(
            handoverTitle ?? 'Handover',
            style: TextStyle(color: Color(0xFF73673D)), // Custom color
          ),
          content: Text(handoverMessage ?? 'Are you sure you want to proceed?'),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.black,
                  fontFamily: 'Metropolis',
                  fontSize: 14,
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
              },
            ),
            CupertinoDialogAction(
              isDestructiveAction: false,
              child: Text(
                'OK',
                style: TextStyle(
                  color: Color(0xFF73673D),
                  fontSize: 14,
                  fontFamily: 'Metropolis', // Custom color
                ),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop(); // Close the dialog

                try {
                  DateTime now = DateTime.now();

                  // Format the date and time as 'dd/MM/yyyy - hh:mm a'
                  String formattedDate =
                      DateFormat('dd/MM/yyyy - h:mm a').format(now);

                  // Check the handoverTitle condition first and update the field accordingly
                  if (handoverType.trim() == 'BuyerHandover') {
                    await FirebaseFirestore.instance
                        .collection('orders')
                        .doc(widget.orderId)
                        .update({
                      'HandOverDone': true,
                      'time':
                          formattedDate, // Update the specific field for BuyerHandover
                    });
                    // Get FCM tokens based on role
                    final fcmTokens =
                        await getFCMTokensBasedOnRole(context, false);
                    print(fcmTokens);

                    // If tokens are found, send notifications
                    if (fcmTokens != null && fcmTokens.isNotEmpty) {
                      for (String token in fcmTokens) {
                        // Send notification for each token
                        await sendNotification(token,
                            true); // Implement this function to send notifications
                        print(token);
                      }
                    }
                  } else {
                    await FirebaseFirestore.instance
                        .collection('orders')
                        .doc(widget.orderId)
                        .update({
                      'sellerHandoverTime':
                          formattedDate, // Update the specific field for BuyerHandover
                    });
                    // Get FCM tokens based on role
                    final fcmTokens =
                        await getFCMTokensBasedOnRole(context, true);
                    print(fcmTokens);

                    // If tokens are found, send notifications
                    if (fcmTokens != null && fcmTokens.isNotEmpty) {
                      for (String token in fcmTokens) {
                        // Send notification for each token
                        await sendNotification(token,
                            true); // Implement this function to send notifications
                        print(token);
                      }
                    }
                  }

                  // Execute Firebase update based on handover type
                  await FirebaseFirestore.instance
                      .collection('orders')
                      .doc(widget.orderId)
                      .update({
                    handoverType: true, // Update the passed handover type field
                  });

                  // Update the state based on handoverType
                  setState(() {
                    if (handoverType == 'BuyerHandover') {
                      Provider.of<OrderDetailsProvider>(context, listen: false)
                          .setBuyerHandover(true);
                    } else {
                      Provider.of<OrderDetailsProvider>(context, listen: false)
                          .setSellerHandover(true);
                    }
                  });

                  // Show success snackbar
                  _showCustomSnackBar(
                    context,
                    '$handoverType successfully updated!',
                    Colors.green,
                  );
                } catch (e) {
                  // Handle the error and show a failure snackbar
                  print('Error updating $handoverType: $e');
                  _showCustomSnackBar(
                    context,
                    'Failed to update $handoverType: $e',
                    Colors.red,
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Handover Order',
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
                      child: Text(
                        '₹${orderProvider.bookDetails!.get('price') ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                        ),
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
                    (orderProvider.BuyererHandover == true)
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
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // Verify Button
                                Flexible(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      _showConfirmationDialog(
                                          context, 'BuyerHandover');
                                    },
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
                                        Flexible(
                                          child: Text(
                                            'Done',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                // Reject Button
                                Flexible(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      _selectDateTime(context);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                      side: BorderSide(
                                          color: Colors.blue, width: 2),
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
                                        Icon(Icons.access_time,
                                            size: 20, color: Colors.blue),
                                        SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            'Change',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                // WhatsApp Icon
                                Flexible(
                                  child: Container(
                                    height: 56,
                                    child: Image.asset("assets/whatsapp.png",
                                        fit: BoxFit.contain),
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
                    (orderProvider.SellerHandover == true)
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
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                // Verify Button
                                Flexible(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      _showConfirmationDialog(
                                          context, 'SellerHandover');
                                    },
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
                                        Flexible(
                                          child: Text(
                                            'Done',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                // Reject Button
                                Flexible(
                                  child: OutlinedButton(
                                    onPressed: () {
                                      _selectDateTime(context);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                      side: BorderSide(
                                          color: Colors.blue, width: 2),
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
                                        Icon(Icons.access_time,
                                            size: 20, color: Colors.blue),
                                        SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            'Change',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                // WhatsApp Icon
                                Flexible(
                                  child: Container(
                                    height: 56,
                                    child: Image.asset("assets/whatsapp.png",
                                        fit: BoxFit.contain),
                                  ),
                                ),
                              ],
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
