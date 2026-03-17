import 'dart:convert';

import 'package:book_yard/Auth/getkey.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../Provider/orderdetailsprovider.dart';

class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  OrderTrackingPage({required this.orderId});

  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  final Color themeColor = Color(0xFF73673D);
  DocumentSnapshot? bookDetails;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    final orderProvider =
        Provider.of<OrderDetailsProvider>(context, listen: false);
    orderProvider.fetchOrderDetails(widget.orderId);

    EasyLoading.show(status: 'Loading...');
  }

  String? bookId;
  // Future<void> _fetchOrderDetails() async {
  //   try {
  //     // Fetch the order details using the orderId
  //     DocumentSnapshot orderSnapshot = await FirebaseFirestore.instance
  //         .collection('orders')
  //         .doc(widget.orderId)
  //         .get();
  //
  //     if (orderSnapshot.exists) {
  //       // Fetch order status flags from the order document
  //       orderConfirmed = orderSnapshot.get('orderconfirmed');
  //       sellerConfirmed = orderSnapshot.get('SellerConfirmed');
  //       readyForPickup = orderSnapshot.get('pickup');
  //       delivered = orderSnapshot.get('Delivered');
  //       CancelOrder = orderSnapshot.get('CancelOrder');
  //       ordertime = orderSnapshot.get('createdAt');
  //       canceltime = orderSnapshot.get('CancelDate');
  //
  //       bookId = orderSnapshot.get('bookId'); // Assuming 'bookId' field exists
  //
  //       // Fetch the book details using the bookId
  //       DocumentSnapshot bookSnapshot = await FirebaseFirestore.instance
  //           .collection('books')
  //           .doc(bookId)
  //           .get();
  //
  //       List<dynamic>? imageList = bookSnapshot['coverUrls'] as List<dynamic>?;
  //       imageUrl = imageList != null && imageList.isNotEmpty
  //           ? imageList[0] as String
  //           : 'https://via.placeholder.com/150';
  //
  //       if (bookSnapshot.exists) {
  //         setState(() {
  //           bookDetails = bookSnapshot;
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print('Error fetching order/book details: $e');
  //   } finally {
  //     EasyLoading.dismiss(); // Dismiss loading spinner once data is fetched
  //   }
  // }

  Future<void> _cancelOrder(BuildContext context) async {
    final orderProvider = Provider.of<OrderDetailsProvider>(context, listen: false);

    // Fetch order details and await to ensure we have them before proceeding
    await orderProvider.fetchOrderDetails(widget.orderId);

    // Show Cupertino confirmation dialog
    bool confirmCancel = await showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            'Confirm Cancel',
            style: TextStyle(
              fontFamily: 'Metropolis',
              fontWeight: FontWeight.bold,
              color: Color(0xFF73673d), // Custom theme color
            ),
          ),
          content: Text(
            'Are you sure you want to cancel this order?',
            style: TextStyle(
              fontFamily: 'Metropolis',
              color: Colors.black,
            ),
          ),
          actions: [
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop(false); // Cancel action
              },
              child: Text(
                'No',
                style: TextStyle(
                  fontFamily: 'Metropolis',
                  color: Color(0xFF73673d), // Custom theme color
                ),
              ),
            ),
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop(true); // Confirm action
              },
              child: Text(
                'Yes',
                style: TextStyle(
                  fontFamily: 'Metropolis',
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF73673d), // Custom theme color
                ),
              ),
            ),
          ],
        );
      },
    );

    // Proceed only if the user confirms cancellation
    if (confirmCancel == true) {
      // Ensure bookId is not null before using it
      String? bookId = orderProvider.orderDetaiils?.get('bookId');
      if (bookId == null) {
        // Handle case where bookId is null
        _showCustomSnackBar(context, 'Error: Book ID not found.', Colors.red);
        return;
      }

      // Get the current date and time
      String currentTime = DateFormat('dd/MM/yyyy - hh:mm a').format(DateTime.now());

      // Check if seller has confirmed (ensure sellerConfirmed is not null)
      bool isSellerConfirmed = orderProvider.sellerConfirmed ?? false;

      try {
        if (isSellerConfirmed) {
          await FirebaseFirestore.instance.collection('books').doc(bookId).update({
            'selled': true,
          });
          // Update Firestore to indicate seller confirmed the cancellation
          await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
            'CancelOrder': true,
            'position': 'SellerConfirmed',
            'CancelDate': currentTime,
          });
        } else {
          await FirebaseFirestore.instance.collection('books').doc(bookId).update({
            'selled': true,
          });
          // If seller has not confirmed, update with order confirmation
          await FirebaseFirestore.instance.collection('orders').doc(widget.orderId).update({
            'CancelOrder': true,
            'position': 'OrderConfirmed',
            'CancelDate': currentTime,
          });
        }

        // Notify listeners in the provider
        orderProvider.cancel(true);

        // Send FCM notifications
        final fcmTokens = await getFCMTokensFromBook(bookId);
        if (fcmTokens != null && fcmTokens.isNotEmpty) {
          for (String token in fcmTokens) {
            await sendNotification(token); // Send notification to each token
          }
        }

        // Show success message
        if (mounted) _showCustomSnackBar(context, 'Order has been canceled.', Colors.red);

      } catch (e) {
        // Handle Firestore errors
        _showCustomSnackBar(context, 'Error canceling order: $e', Colors.red);
      }
    }
  }


  // Custom snack bar method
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
          'body': 'Subscribe to my channel',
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
          'Order Tracking',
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
                            (orderProvider.CancelOrder == true)
                                ? Container(
                              width: 100,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(
                                        0.3), // Shadow color with opacity
                                    spreadRadius:
                                    1, // How much the shadow spreads
                                    blurRadius:
                                    6, // How blurry the shadow is
                                    offset: Offset(0,
                                        3), // The position of the shadow (x, y)
                                  ),
                                ],
                              ),
                              child: Center(
                                  child: Text(
                                    'Canceled',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Metropolis',
                                      fontSize: 16,
                                    ),
                                  )),
                            )
                                : InkWell(
                              onTap: () {
                                _cancelOrder(context);
                              },
                              child: Container(
                                width: 100,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(
                                          0.3), // Shadow color with opacity
                                      spreadRadius:
                                      1, // How much the shadow spreads
                                      blurRadius:
                                      6, // How blurry the shadow is
                                      offset: Offset(0,
                                          3), // The position of the shadow (x, y)
                                    ),
                                  ],
                                ),
                                child: Center(
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Metropolis',
                                        fontSize: 16,
                                      ),
                                    )),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        color: Colors.grey,
                        endIndent: 15,
                      ),
                      SizedBox(height: 16),
                      // Order steps with dividers, pass the correct completion states
                      (orderProvider.CancelOrder == true)
                          ? Column(
                              children: [
                                _buildOrderStep('Ordered', orderProvider.ordertime!, true, true),
                                _buildOrderStep(
                                    orderProvider.position!, 'Then after you cancel Order', true, true),
                                _buildOrderStep('Cancel Order', orderProvider.canceltime!, true, false),
                              ],
                            )
                          : Column(
                              children: [
                                _buildOrderStep(
                                  'Order Confirmed',
                                  'Order confirmed by the system.',
                                  orderProvider.orderConfirmed ?? false,
                                  orderProvider.sellerConfirmed ?? false,
                                ),
                                _buildOrderStep(
                                  'Seller Confirmed',
                                  'Seller has confirmed the order.',
                                  orderProvider.sellerConfirmed ?? false,
                                  orderProvider.readyForPickup ?? false,
                                ),
                                _buildOrderStep(
                                  'Ready for Pickup',
                                  'Ready for pickup by the buyer.',
                                  orderProvider.readyForPickup ?? false,
                                  orderProvider.delivered ?? false,
                                ),
                                _buildOrderStep(
                                  'Delivered',
                                  'Order has been delivered.',
                                  orderProvider.delivered ?? false,
                                  false,
                                ),
                              ],
                            ),
                      Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Center(
                          child: Image.asset(
                            "assets/namaste.png",
                            height: MediaQuery.of(context).size.height * 0.2,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: Center(
                          child: Text(
                            "Thank You !!",
                            textAlign: TextAlign
                                .center, // Center the text horizontally
                            style: TextStyle(
                              fontFamily: 'Metropolis',
                              color: Color(0xff73673d),
                              fontWeight: FontWeight.bold,
                              fontSize: 30,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
            },
          )
          // Loading indicator

          ),
    );
  }

  Widget _buildOrderStep(String title, String description, bool isCompleted,
      bool isNextCompleted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              Icons.check_circle,
              color: isCompleted ? themeColor : Colors.grey,
            ),
            _buildOrderDivider(isCompleted && isNextCompleted),
          ],
        ),
        SizedBox(width: 8),
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? Colors.black : Colors.grey,
                    fontFamily: 'Metropolis',
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isCompleted ? Colors.black87 : Colors.grey,
                    fontFamily: 'Metropolis',
                  ),
                ),
              ],
            ),
          ],
        )
      ],
    );
  }

  Widget _buildOrderDivider(bool isVisible) {
    return Visibility(
      visible: isVisible,
      child: Container(
        height: 30,
        width: 2,
        color: themeColor,
      ),
    );
  }
}
