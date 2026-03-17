import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminOrderDetailsPage extends StatefulWidget {
  final String orderId;

  AdminOrderDetailsPage({required this.orderId});

  @override
  _AdminOrderDetailsPageState createState() => _AdminOrderDetailsPageState();
}

class _AdminOrderDetailsPageState extends State<AdminOrderDetailsPage> {
  final Color themeColor = Color(0xFF73673D);
  DocumentSnapshot? bookDetails;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
    EasyLoading.show(status: 'Loading...');
  }

  Future<void> _fetchOrderDetails() async {
    try {
      DocumentSnapshot orderSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .get();

      if (orderSnapshot.exists) {
        String bookId = orderSnapshot.get('bookId');

        DocumentSnapshot bookSnapshot = await FirebaseFirestore.instance
            .collection('books')
            .doc(bookId)
            .get();

        List<dynamic>? imageList = bookSnapshot['coverUrls'] as List<dynamic>?;
        imageUrl = imageList != null && imageList.isNotEmpty
            ? imageList[0] as String
            : 'https://via.placeholder.com/150';

        if (bookSnapshot.exists) {
          setState(() {
            bookDetails = bookSnapshot;
          });
        }
      }
    } catch (e) {
      print('Error fetching order/book details: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _confirmOrder() async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update({'status': 'Confirmed'}); // Update order status
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order confirmed successfully!')),
      );
    } catch (e) {
      print('Error confirming order: $e');
    }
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
        child: bookDetails == null
            ? Center(child: CircularProgressIndicator()) // Loading indicator
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 100,
                  width: 100,
                  color: Colors.black87,
                  child: Image.network(imageUrl ??
                      'https://via.placeholder.com/150'),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bookDetails!.get('title') ?? 'Unknown Title',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      bookDetails!.get('author') ?? 'Unknown Author',
                      style: TextStyle(
                        fontSize: 16, color: Colors.grey[600], fontFamily: 'Metropolis',
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      bookDetails!.get('publisher') ?? 'Unknown Publisher',
                      style: TextStyle(
                        fontSize: 14, color: Colors.grey[600], fontFamily: 'Metropolis',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              '₹${bookDetails!.get('price') ?? 'N/A'}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Metropolis'),
            ),
            Divider(color: Colors.grey, endIndent: 15),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _confirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
              ),
              child: Text('Confirm Order'),
            ),
          ],
        ),
      ),
    );
  }
}
