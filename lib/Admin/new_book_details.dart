// import 'package:book_yard/Admin/new_book.dart';
import 'package:book_yard/Admin/admin_bottom_bar.dart';
import 'package:book_yard/Screens/confirmation.dart';
import 'package:book_yard/common/round_button.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class NewBookDetailsPage extends StatefulWidget {
  final String bookId;

  NewBookDetailsPage({required this.bookId});
  @override
  _NewBookDetailsPageState createState() => _NewBookDetailsPageState();
}

class _NewBookDetailsPageState extends State<NewBookDetailsPage> {
  int _current = 0;
  final CarouselSliderController _carouselController =
  CarouselSliderController();

  List<String> imgList = [];
  String bookTitle = '';
  String bookAuthor = '';
  String bookPublisher = '';
  String bookCondition = '';
  String bookBinding = '';
  String bookLanguage = '';
  String bookPages = '';
  String bookPrice = '';
  String bookMrp = '';
  bool conditioncheck = false;

  @override
  void initState() {
    super.initState();
    _fetchBookDetails();
  }
  void _showConfirmationDialog(BuildContext context, String action) {
    TextEditingController reasonController = TextEditingController();
    String selectedCondition = '';

    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoTheme(
          data: CupertinoThemeData(
            primaryColor: Color(0xFF73673D), // Set primary color for the theme
          ),
          child: CupertinoAlertDialog(
            title: Text(
              'Confirm $action',
              style: TextStyle(color: Color(0xFF73673D)), // Title color
            ),
            content: action == 'Reject'
                ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Please provide a reason for rejection:'),
                SizedBox(height: 10),
                CupertinoTextField(
                  controller: reasonController,
                  placeholder: 'Enter reason here',
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFF7e724d)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            )
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Choose condition for verification:'),
                SizedBox(height: 10),
                CupertinoSegmentedControl<String>(
                  children: {
                    'Good': Text('Good'),
                    'Very Good': Text('Very Good'),
                    'Excellent': Text('Excellent'),
                  },
                  onValueChanged: (value) {
                    selectedCondition = value!;
                  },
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('Cancel'),
              ),
              CupertinoDialogAction(
                onPressed: () async {
                  if (action == 'Reject') {
                    // Ensure reason is provided
                    if (reasonController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please provide a reason for rejection.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else {
                      Navigator.of(context).pop(); // Close dialog
                      await _updateDocument(
                        isVerify: false,
                        isReject: true,
                        reason: reasonController.text,
                        condition: '',
                      ); // Reject with reason
                    }
                  } else {
                    // Ensure a condition is selected
                    if (selectedCondition.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please select a condition for verification.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else {
                      Navigator.of(context).pop(); // Close dialog
                      await _updateDocument(
                        isVerify: true,
                        isReject: true,
                        reason: '',
                        condition: selectedCondition,
                      ); // Verify with condition
                    }
                  }
                },
                child: Text('Confirm'),
              ),
            ],
          ),
        );
      },
    );
  }


  Future<void> _updateDocument({
    required bool isVerify,
    required bool isReject,
    required String reason,
    required String condition,
  }) async {
    try {
      // Show loading indicator
      EasyLoading.show(status: 'Updating...');

      // Update the Firestore document
      await FirebaseFirestore.instance
          .collection('books') // Replace with your collection name
          .doc(widget.bookId) // Update the specific document
          .update({
        'reject': isReject, // Reject flag
        'conditioncheck': isVerify, // Verify flag
        'reason': reason, // Only store reason if rejected
        'condition': condition, // Only store condition if verified
      });

      // Hide loading indicator
      EasyLoading.dismiss();

      // Show success SnackBar
      _showCustomSnackBar(
        context,
        isVerify ? 'Document verified successfully' : 'Document rejected successfully',
        Colors.green,
      );

      // Navigate to AdminBottomBar and set index to 1 (NewBook)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AdminBottomBar(initialIndex: 1,), // Navigate back to bottom bar
        ),
      );
    } catch (error) {
      // Hide loading indicator
      EasyLoading.dismiss();

      // Show error SnackBar
      _showCustomSnackBar(
        context,
        'Failed to update document: $error',
        Colors.red,
      );
    }
  }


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

  Future<void> _fetchBookDetails() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final bookDoc =
      await firestore.collection('books').doc(widget.bookId).get();

      if (bookDoc.exists) {
        final data = bookDoc.data()!;

        // Initialize an empty list to store valid image URLs
        List<String> validCoverUrls = [];

        // Extract cover URLs from the document data
        List<dynamic> coverUrls = data['coverUrls'] ?? [];

        // Loop through each URL and add only valid ones to the list
        for (var url in coverUrls) {
          if (url != null && url is String && url.isNotEmpty) {
            validCoverUrls.add(url);
          }
        }

        // Set state with the filtered list of valid URLs
        setState(() {
          imgList = validCoverUrls;

          bookTitle = data['title']?.toString() ?? '';
          bookAuthor = data['author']?.toString() ?? '';
          bookPublisher = data['publisher']?.toString() ?? '';
          bookCondition = data['condition']?.toString() ?? '';
          bookBinding = data['binding']?.toString() ?? '';
          bookLanguage = data['language']?.toString() ?? '';
          bookPages = data['pages']?.toString() ?? '';
          bookPrice = data['price']?.toString() ?? '';
          bookMrp = data['mrp']?.toString() ?? '';
          conditioncheck = data['conditioncheck'] ?? false;
        });
      }
    } catch (e) {
      print("Error fetching book details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image carousel
            CarouselSlider(
              items: imgList
                  .map((item) => Container(
                width: MediaQuery.of(context)
                    .size
                    .width, // Full width of the screen
                child: Image.network(
                  item,
                  fit: BoxFit
                      .cover, // Ensures the image covers the entire container
                ),
              ))
                  .toList(),
              carouselController: _carouselController,
              options: CarouselOptions(
                height: MediaQuery.of(context).size.height *
                    0.60, // Adjust height as needed
                // autoPlay: true,
                // enlargeCenterPage: true,
                aspectRatio: 16 / 9, // Example aspect ratio
                viewportFraction:
                1.0, // Ensures each image covers the full width of the carousel
                onPageChanged: (index, reason) {
                  setState(() {
                    _current = index;
                  });
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: imgList.asMap().entries.map((entry) {
                return GestureDetector(
                  onTap: () => _carouselController.animateToPage(entry.key),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 5, right: 3),
                    child: CircleAvatar(
                      radius:
                      4.0, // Adjust the radius to change the size of the indicator
                      backgroundColor: _current == entry.key
                          ? (Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Color(0xff73673d))
                          : (Theme.of(context).brightness == Brightness.dark
                          ? Colors.white.withOpacity(0.4)
                          : Colors.black.withOpacity(0.4)),
                      // child: Text(
                      //   '${entry.key + 1}', // Optionally show the page number inside the indicator
                      //   style: TextStyle(
                      //     fontSize: 10.0, // Adjust font size as needed
                      //     color: Colors.transparent, // Hide the text if not needed
                      //   ),
                      // ),
                    ),
                  ),
                );
              }).toList(),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 16, right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 10,
                    ),
                    child: Text(
                      'Computer eng sem1 / civil eng sem1 etc...',
                      style: TextStyle(
                        fontSize: 15,
                        // fontWeight: FontWeight.w400,
                        color: Color(0xffb2b2b2),
                      ),
                    ),
                  ),
                  // Book name
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      bookTitle,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis'),
                    ),
                  ),
                  Visibility(
                    visible: conditioncheck,
                    child: Row(
                      children: [
                        Text(
                          '(Xerox)',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xff73673d),
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Metropolis'),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Image.asset(
                            "assets/check.png",
                            height: 20,
                          ),
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      bookAuthor + '(Author)',
                      style: TextStyle(
                          fontSize: 16,
                          color: Color(0xff73673d),
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Metropolis'),
                    ),
                  ),
                  Text(
                    bookPublisher + '(Publication)',
                    style: TextStyle(
                        fontSize: 16,
                        color: Color(0xff73673d),
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Metropolis'),
                  ),
                  Divider(
                    thickness: 2,
                    color: Colors.grey,
                  ),



                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'Other details ',
                      style: TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Metropolis'),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Binding:',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            'Language:',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            'Pages:',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            'Publishes:',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookBinding,
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            bookLanguage,
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            bookPages,
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            bookPublisher,
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Divider(
                    thickness: 2,
                    color: Colors.grey,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pay Only',
                          style: TextStyle(
                              fontSize: 20,
                              color: Color(0xffb2b2b2),
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Metropolis'),
                        ),
                        Row(
                          children: [
                            Text(
                              bookPrice + '/-',
                              style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Metropolis'),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '(',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(
                                            0xff73673d), // Red color for the bookMrp value
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Metropolis',
                                      ),
                                    ),
                                    TextSpan(
                                      text: '$bookMrp ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors
                                            .red, // Red color for the bookMrp value
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Metropolis',
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'M.R.P)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(
                                            0xff73673d), // Original color for the rest of the text
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Metropolis',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20,bottom: 20,right: 20,left: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Space between the buttons
                children: [
                  // Verify Button
                  ElevatedButton(
                    onPressed: () {
                      _showConfirmationDialog(context, 'Verify');
                      print('Verified');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, // Green color for verify
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15), // Padding for button size
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, size: 20, color: Colors.white), // Check icon for verify
                        SizedBox(width: 8), // Space between icon and text
                        Text(
                          'Verify',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Reject Button
                  OutlinedButton(
                    onPressed: () {
                      _showConfirmationDialog(context, 'Reject');
                      print('Rejected');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red, // Red text color for reject
                      side: BorderSide(color: Colors.red, width: 2), // Border color and width
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12), // Rounded corners
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15), // Padding for button size
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.cancel_outlined, size: 20, color: Colors.red), // Cancel icon for reject
                        SizedBox(width: 8), // Space between icon and text
                        Text(
                          'Reject',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),


          ],
        ),
      ),
    );
  }
}
