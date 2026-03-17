import 'package:book_yard/Admin/admin_pending_order_details.dart';
import 'package:book_yard/Admin/payment_details.dart';
import 'package:book_yard/Provider/orderprovider.dart';
import 'package:book_yard/Screens/order_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

import 'admin_cancel_details.dart';

class Payment extends StatefulWidget {
  @override
  _PaymentState createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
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
            return orderData['SellerHandover'] == true &&
                orderData['BuyerHandover'] == true &&
                orderData['History'] == false &&
                orderData['CancelOrder'] == false;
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
              String sellerTime =
                  orderData['sellerHandoverTime'] ?? 'Unknown Time';
              String buyerTime = orderData['time'] ?? 'Unknown Time';
              String orderid = orderData['orderId'] ?? 'Unknown Order ID';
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
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Colors.grey[700],
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: orderData[
                                  'sellerHandoverTime'], // Correct conversion
                              style: TextStyle(
                                  color: Colors.grey[700], fontSize: 14),
                            ),
                          ],
                        ),
                      ),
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
                            PaymentOrderDetails(orderId: orderData['orderId']),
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
    if (orderData['Payment'] == true) {
      return {
        'text': 'Completed',
        'color': Colors.green,
      };
    } else {
      return {
        'text': 'Pending',
        'color': Colors.red,
      };
    }
  }
}
