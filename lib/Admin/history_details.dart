import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class HistorylOrderDetails extends StatefulWidget {
  final String orderId;

  HistorylOrderDetails({required this.orderId});

  @override
  _HistorylOrderDetailsState createState() => _HistorylOrderDetailsState();
}

class _HistorylOrderDetailsState extends State<HistorylOrderDetails> {
  final Color themeColor = Color(0xFF73673D);
  DocumentSnapshot? bookDetails;
  DocumentSnapshot? orderDetaiils;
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
        if (orderSnapshot.exists) {
          orderDetaiils = orderSnapshot;
        }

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
          'History',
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
            : SingleChildScrollView(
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
                    Center(
                      child: Text(
                        "Buyer Details",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Color(0xff73673d)),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),

                    RichText(
                      text: TextSpan(
                        text: 'Buyer Name :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Anish Pambhar', // Correct conversion
                            style: TextStyle(
                                color: Colors.black,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    RichText(
                      text: TextSpan(
                        text: 'Payment :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text:
                                '₹${bookDetails!.get('price') ?? 'N/A'}', // Correct conversion
                            style: TextStyle(
                                color: Colors.green,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),

                    RichText(
                      text: TextSpan(
                        text: 'Handover Time :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: orderDetaiils?.get('time'), // Correct conversion
                            style: TextStyle(
                                color: Colors.black,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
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
                        "Seller Details",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Color(0xff73673d)),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),

                    RichText(
                      text: TextSpan(
                        text: 'Buyer Name :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: 'Anish Pambhar', // Correct conversion
                            style: TextStyle(
                                color: Colors.black,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    RichText(
                      text: TextSpan(
                        text: 'Payment :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text:
                                ' ₹${(double.parse(bookDetails!.get('price').toString()) * 0.9).toInt()}', // Correct conversion
                            style: TextStyle(
                                color: Colors.green,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),

                    RichText(
                      text: TextSpan(
                        text: 'Handover Time :-   ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: orderDetaiils?.get('sellerHandoverTime'), // Correct conversion
                            style: TextStyle(
                                color: Colors.black,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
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
                        "Seller Payment",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Metropolis',
                            color: Color(0xff73673d)),
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        text: 'Payment Time :- ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: orderDetaiils?.get('paymentTime'), // Correct conversion
                            style: TextStyle(
                                color: Colors.black,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    RichText(
                      text: TextSpan(
                        text: 'Payment :- ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis',
                          color: Colors.grey[700],
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: ' ₹${(double.parse(bookDetails!.get('price').toString()) * 0.9).toInt()}', // Correct conversion
                            style: TextStyle(
                                color: Colors.green,
                                fontFamily: 'Metropolis',
                                fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                            begin: 1.0, end: 1.5), // Scale from 1.0 to 1.1
                        duration: Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        onEnd: () {
                          // Restart the animation
                          setState(() {});
                        },
                        builder: (context, scale, child) {
                          return Transform.scale(
                            scale: scale,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Payment Done",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Metropolis',
                                    color: Colors.green,
                                  ),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Image.asset(
                                  "assets/check.png",
                                  height: 24,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
