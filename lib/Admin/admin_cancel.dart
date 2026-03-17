import 'package:book_yard/Admin/admin_pending_order_details.dart';
import 'package:book_yard/Provider/orderprovider.dart';
import 'package:book_yard/Screens/order_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'admin_cancel_details.dart';

class AdminCancel extends StatefulWidget {
  @override
  _AdminCancelState createState() => _AdminCancelState();
}

class _AdminCancelState extends State<AdminCancel> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

          if (orderProvider.orderWithBookDetails.isEmpty) {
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
          var filteredOrders =
              orderProvider.orderWithBookDetails.where((order) {
            var orderData = order['orderData'];
            return orderData['CancelOrder'] == true;
          }).toList();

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
              String orderid = orderData['orderId'] ?? 'Unknown Author';
              String publisher = orderData['publisher'] ?? 'Unknown Publisher';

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
                    '#$orderid',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Metropolis',
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          text: 'Completed on  ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Colors.grey,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: orderProvider.orderWithBookDetails[index]
                                  ['cancelDate'] // Convert DateTime to String
                              , // If cancelDate is null, display a placeholder
                              style: TextStyle(
                                color: Colors.grey,
                                fontFamily: 'Metropolis',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CancelOrderDetails(orderId: orderData['orderId']),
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
    if (orderData['Delivered'] == true) {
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
