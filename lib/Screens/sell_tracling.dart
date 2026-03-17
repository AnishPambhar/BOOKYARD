import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class SellTrackingPage extends StatefulWidget {
  final String bookId;

  SellTrackingPage({required this.bookId});

  @override
  _SellTrackingPageState createState() => _SellTrackingPageState();
}

class _SellTrackingPageState extends State<SellTrackingPage> {
  final Color themeColor = Color(0xFF73673D);
  String price = '₹1,749';
  Map<String, dynamic>? bookData;
  String? firstImageUrl;

  bool conditionCheck = false;
  bool selled = false;
  bool scheduled = false;
  bool handover = false;
  bool payment = false;

  @override
  void initState() {
    super.initState();
    _fetchBookData();
  }

  Future<void> _fetchBookData() async {
    EasyLoading.show(status: 'Loading...');
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('books')
          .doc(widget.bookId)
          .get();

      setState(() {
        bookData = snapshot.data() as Map<String, dynamic>?;
        price = '₹${bookData?['price']}';

        // Fetch the conditions from Firestore
        conditionCheck = bookData?['conditioncheck'] ?? false;
        selled = bookData?['selled'] ?? false;
        scheduled = bookData?['scheduled'] ?? false;
        handover = bookData?['handover'] ?? false;
        payment = bookData?['payment'] ?? false;

        // Fetch the first image from the image list if available
        if (bookData?['coverUrls'] != null && bookData?['coverUrls'].length > 0) {
          firstImageUrl = bookData?['coverUrls'][0]; // Get the first image URL
        } else {
          firstImageUrl = null; // Handle if no images are found
        }
      });
    } catch (e) {
      print('Error fetching book data: $e');
    } finally {
      EasyLoading.dismiss();
    }
  }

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
        child: bookData == null
            ? Center(child: Container())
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
                    child: firstImageUrl != null
                        ? Image.network(
                      firstImageUrl!,
                      fit: BoxFit.cover,
                    )
                        : Image.asset("assets/book.png"), // Fallback if no image
                  ),
                  SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookData?['title'] ?? 'No Title',
                        style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold,fontFamily: 'Metropolis',),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "${ bookData?['author'] }(Author)"?? 'No Author',
                        style: TextStyle(
                          fontSize: 16, color: Colors.grey[600],fontFamily: 'Metropolis',),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "${bookData?['publisher']}(Publisher)" ?? 'No Publisher',
                        style: TextStyle(
                          fontSize: 14, color: Colors.grey[600],fontFamily: 'Metropolis',),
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
                    style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold,fontFamily: 'Metropolis',),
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
              // Order steps with dynamic statuses
              _buildOrderStep('Verification by Team',
                  'Your book has been verified by our team.', conditionCheck, selled),
              _buildOrderStep('Book Sold',
                  'A buyer has purchased your book. Please prepare it for handover.', selled, scheduled,extraHeight: 10),
              _buildOrderStep('Handover Scheduled',
                  'The handover time and place have been scheduled.', scheduled, handover,extraHeight: 10),
              _buildOrderStep('Book Handed Over',
                  'You have handed over the book to our team.', handover, payment),
              _buildOrderStep('Payment Released',
                  'Payment has been released to your account.', payment, false),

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

  Widget _buildOrderStep(String title, String description, bool isCompleted, bool isNextCompleted, {double extraHeight = 0}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              Icons.check_circle,
              color: isCompleted ? themeColor : Colors.grey,
              size: 24,
            ),
            _buildOrderDivider(isNextCompleted, extraHeight: extraHeight), // Pass extra height if needed
          ],
        ),
        SizedBox(width: 12),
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
        ),
      ],
    );
  }

  Widget _buildOrderDivider(bool isVisible, {double extraHeight = 0}) {
    return Visibility(
      visible: isVisible,
      child: Container(
        height: 30 + extraHeight, // Add extraHeight to increase the space between steps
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
            decoration: InputDecoration(hintText: 'Enter new price'),
            keyboardType: TextInputType.number,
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
