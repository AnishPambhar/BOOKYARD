import 'package:firebase_auth/firebase_auth.dart'; // Import FirebaseAuth
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';
import 'package:book_yard/Provider/orderprovider.dart';
import 'package:book_yard/Screens/order_tracking.dart';

class MyOrdersPage extends StatefulWidget {
  @override
  _MyOrdersPageState createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid; // Get current user UID

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff73673d),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'My Orders',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Metropolis',
            color: Colors.white,
            fontSize: 24,
          ),
        ),
      ),
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, child) {
          if (orderProvider.isLoading) {
            EasyLoading.show(status: 'Loading...');
            return SizedBox(); // Empty widget while loading
          } else {
            EasyLoading.dismiss();
          }

          if (orderProvider.errorMessage != null) {
            return Center(
              child: Text(
                orderProvider.errorMessage!,
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                  fontFamily: 'Metropolis',
                ),
              ),
            );
          }

          // Filter orders where 'userId' matches the current authenticated user's uid
          var filteredOrders = orderProvider.orderWithBookDetails
              .where((order) => order['orderData']['userId'] == uid)
              .toList();

          if (filteredOrders.isEmpty) {
            return Center(
              child: Text(
                "No orders found.",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Metropolis',
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              var orderData = filteredOrders[index]['orderData'];
              var bookData = filteredOrders[index]['bookData'];

              List<dynamic>? imageList =
              bookData['coverUrls'] as List<dynamic>?;
              String imageUrl = imageList != null && imageList.isNotEmpty
                  ? imageList[0] as String
                  : 'https://via.placeholder.com/150';

              String title = bookData['title'] ?? 'Unknown Title';
              String author = bookData['author'] ?? 'Unknown Author';
              String publisher = bookData['publisher'] ?? 'Unknown Publisher';

              // Determine status and color
              var statusInfo = _determineOrderStatus(orderData);
              String status = statusInfo['text'];
              Color statusColor = statusInfo['color'];

              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: ListTile(
                  leading: Image.network(imageUrl),
                  title: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Metropolis',
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Author: $author'),
                      Text('Publisher: $publisher'),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: statusColor,
                            size: 10,
                          ),
                          SizedBox(width: 8),
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            OrderTrackingPage(orderId: orderData['orderId']),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Map<String, dynamic> _determineOrderStatus(Map<String, dynamic> orderData) {
    if (orderData['CancelOrder'] == true) {
      return {
        'text': 'Cancel Order',
        'color': Colors.grey,
      };
    } else if (orderData['Delivered'] == true) {
      return {
        'text': 'Delivered',
        'color': Colors.green,
      };
    } else if (orderData['pickup'] == true) {
      return {
        'text': 'In Transit',
        'color': Colors.blue,
      };
    } else if (orderData['SellerConfirmed'] == true) {
      return {
        'text': 'Seller Confirmed',
        'color': Colors.orange,
      };
    } else if (orderData['orderconfirmed'] == true) {
      return {
        'text': 'Order Confirmed',
        'color': Colors.yellow,
      };
    } else {
      return {
        'text': 'Pending',
        'color': Colors.red,
      };
    }
  }
}
