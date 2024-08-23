import 'package:flutter/material.dart';

class OrderTrackingPage extends StatefulWidget {
  @override
  _OrderTrackingPageState createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  final Color themeColor = Color(0xFF73673D);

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
        leading: Icon(Icons.arrow_back, color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 15, top: 16),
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
                  child: Image.asset("assets/book.png"),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'C++ Programming ..',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '10, Black',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Seller: CAMPUS COMPANY STORE',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            // Price and offers
            Text(
              '₹1,749',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Divider(
              color: Colors.grey,
              endIndent: 15,
            ),
            SizedBox(height: 16),
            // Order steps with dividers
            _buildOrderStep('Order Confirmed', 'Order confirmed by the system.',
                true, true),
            _buildOrderStep(
                'Seller Confirmed',
                'Seller has confirmed the order.',
                true,
                false // Next step is not completed, so no divider
                ),
            _buildOrderStep('Ready for Pickup',
                'Ready for pickup by the buyer.', false, false),
            _buildOrderStep(
                'Delivered', 'Order has been delivered.', false, false),
            Padding(
              padding: const EdgeInsets.only(top: 40
              ),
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
                  textAlign: TextAlign.center, // Center the text horizontally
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
                      fontFamily: 'Metropolis'
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: isCompleted ? Colors.black87 : Colors.grey,
                      fontFamily: 'Metropolis'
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
