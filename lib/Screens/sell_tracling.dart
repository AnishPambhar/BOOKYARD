import 'package:flutter/material.dart';

class SellTrackingPage extends StatefulWidget {
  @override
  _SellTrackingPageState createState() => _SellTrackingPageState();
}

class _SellTrackingPageState extends State<SellTrackingPage> {
  final Color themeColor = Color(0xFF73673D);
  String price = '₹1,749';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sell Tracking',
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Metropolis',
              color: Colors.white,
              fontSize: 24),
        ),
        backgroundColor: themeColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 15, top: 16),
        child: SingleChildScrollView(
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
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              // Price and edit option
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    price,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: themeColor),
                    onPressed: () {
                      _editPrice(context);
                    },
                  ),
                ],
              ),
              Divider(
                color: Colors.grey,
                endIndent: 15,
              ),
              SizedBox(height: 16),
              // Order steps with dividers
              _buildOrderStep('Verification by Team', 'Your book has been verified by our team.', true, true),
              _buildOrderStep('Book Sold', 'A buyer has purchased your book. Please prepare it for handover.', true, true),
              _buildOrderStep('Handover Scheduled', 'The handover time and place have been scheduled.', true, false),
              _buildOrderStep('Book Handed Over', 'You have handed over the book to our team.', false, false),
              _buildOrderStep('Payment Released', 'Payment has been released to your account.', false, false),
          
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: Image.asset(
                    "assets/namaste.png",
                    height: MediaQuery.of(context).size.height * 0.15,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Center(
                  child: Text(
                    "Thank You !!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Metropolis',
                      color: themeColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderStep(String title, String description, bool isCompleted, bool isNextCompleted) {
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
        Expanded(
          child: Column(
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

  void _editPrice(BuildContext context) {
    TextEditingController priceController = TextEditingController(text: price);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Edit Price'),
          content: TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: "Enter new price"),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Save'),
              onPressed: () {
                setState(() {
                  price = priceController.text;
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
