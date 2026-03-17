import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CancelOrderDetails extends StatefulWidget {
  final String orderId;

  CancelOrderDetails({required this.orderId});

  @override
  _CancelOrderDetailsState createState() => _CancelOrderDetailsState();
}

class _CancelOrderDetailsState extends State<CancelOrderDetails> {
  final Color themeColor = Color(0xFF73673D);
  DocumentSnapshot? bookDetails;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
    EasyLoading.show(status: 'Loading...');
  }

  bool? orderConfirmed;
  bool? sellerConfirmed;
  bool? readyForPickup;
  bool? delivered;
  String? ordertime;
  String? canceltime;
  String? position;

  Future<void> _fetchOrderDetails() async {
    try {
      // Fetch the order details using the orderId
      DocumentSnapshot orderSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .get();

      if (orderSnapshot.exists) {
        // Fetch order status flags from the order document
        orderConfirmed = orderSnapshot.get('orderconfirmed');
        sellerConfirmed = orderSnapshot.get('SellerConfirmed');
        readyForPickup = orderSnapshot.get('pickup');
        delivered = orderSnapshot.get('Delivered');
        ordertime = orderSnapshot.get('createdAt');
        canceltime = orderSnapshot.get('CancelDate');
        position = orderSnapshot.get('position');

        String bookId =
            orderSnapshot.get('bookId'); // Assuming 'bookId' field exists

        // Fetch the book details using the bookId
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
      EasyLoading.dismiss(); // Dismiss loading spinner once data is fetched
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Cancel Order',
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
            ? Container() // Loading indicator
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product details
                  Row(
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        color: Colors.black87,
                        child: Image.network(imageUrl ??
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
                            bookDetails!.get('title') ?? 'Unknown Title',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            bookDetails!.get('publisher') ??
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
                  Text(
                    '₹${bookDetails!.get('price') ?? 'N/A'}',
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
                  SizedBox(height: 16),
                  // Order steps with dividers, pass the correct completion states
                  _buildOrderStep('Ordered', ordertime!, true, true),
                  _buildOrderStep(
                      position!, 'Then after you cancel Order', true, true),
                  _buildOrderStep('Cancel Order', canceltime!, true, false),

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
                        textAlign:
                            TextAlign.center, // Center the text horizontally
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
