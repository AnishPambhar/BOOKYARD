import 'package:book_yard/Screens/confirmation.dart';
import 'package:book_yard/common/round_button.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BookDetailsPage extends StatefulWidget {
  final String bookId;

  BookDetailsPage({required this.bookId});
  @override
  _BookDetailsPageState createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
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
                        // Text(
                        //   '(Xerox)',
                        //   style: TextStyle(
                        //       fontSize: 15,
                        //       color: Color(0xff73673d),
                        //       fontWeight: FontWeight.w500,
                        //       fontFamily: 'Metropolis'),
                        // ),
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
                  // Book condition
                  Visibility(
                    visible: conditioncheck,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Row(
                            children: [
                              Text(
                                'Condition:- ',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'Metropolis'),
                              ),
                              Text(
                                bookCondition,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.green,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Text(
                                  '(verified by BookYard)',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff73673d),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          thickness: 2,
                          color: Colors.grey,
                        ),
                      ],
                    ),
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

            // Contact seller button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              child: RoundButton(
                title: "Buy Book",
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) {
                    return Confirmation(
                      bookid: widget.bookId,
                    );
                  }));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
