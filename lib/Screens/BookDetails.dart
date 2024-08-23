import 'package:book_yard/common/round_button.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class BookDetailsPage extends StatefulWidget {
  @override
  _BookDetailsPageState createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  int _current = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  final List<String> imgList = [
    'https://images.unsplash.com/photo-1520342868574-5fa3804e551c?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=6ff92caffcdd63681a35134a6770ed3b&auto=format&fit=crop&w=1951&q=80',
    'https://images.unsplash.com/photo-1522205408450-add114ad53fe?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=368f45b0888aeb0b7b08e3a1084d3ede&auto=format&fit=crop&w=1950&q=80',
    'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=94a1e718d89ca60a6337a6008341ca50&auto=format&fit=crop&w=1950&q=80',
    'https://images.unsplash.com/photo-1520342868574-5fa3804e551c?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=6ff92caffcdd63681a35134a6770ed3b&auto=format&fit=crop&w=1951&q=80',
    'https://images.unsplash.com/photo-1522205408450-add114ad53fe?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=368f45b0888aeb0b7b08e3a1084d3ede&auto=format&fit=crop&w=1950&q=80',
    'https://images.unsplash.com/photo-1519125323398-675f0ddb6308?ixlib=rb-0.3.5&ixid=eyJhcHBfaWQiOjEyMDd9&s=94a1e718d89ca60a6337a6008341ca50&auto=format&fit=crop&w=1950&q=80',
  ];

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
              padding: const EdgeInsets.only(left: 16,right: 10),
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
                      'The Book Yard',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Metropolis'),
                    ),
                  ),
                  Row(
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
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'By Rajavi Ahir (Author)',
                      style: TextStyle(
                          fontSize: 16,
                          color: Color(0xff73673d),
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Metropolis'),
                    ),
                  ),
                  Text(
                    'Atul Prakashan (Publication)',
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
                          'Good',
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
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            'PapeerBack',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            'Gujarati',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            '500',
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.black38,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Metropolis'),
                          ),
                          Text(
                            'Atul parakashan',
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
                              '450/-',
                              style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Metropolis'),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Text(
                                '(700 M.R.P)',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xff73673d),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Metropolis'),
                              ),
                            ),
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
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => const LoginView(),
                  //   ),
                  // );
                },
              ),
            ),
          ],
        ),
      ),

    );
  }
}
