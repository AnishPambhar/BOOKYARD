import 'package:book_yard/Provider/bookprovider.dart';
import 'package:book_yard/Screens/BookDetails.dart';
import 'package:book_yard/Screens/search_buy.dart';
import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:book_yard/common/drawaer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String userField = '';
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _getUserField();
  }

  Future<void> _getUserField() async {
    final userId = user?.uid; // Retrieve logged-in user ID
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (userDoc.exists) {
      setState(() {
        userField = userDoc['field'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Consumer<BookProvider>(
          builder: (context, bookProvider, child) {
            if (bookProvider.isLoading) {
              return Center(
                child: SpinKitFadingCircle(
                  color: Color(0xff73673d),
                  size: 50.0,
                ),
              );
            } else if (bookProvider.errorMessage != null) {
              return Center(child: Text(bookProvider.errorMessage!));
            } else if (bookProvider.books.isEmpty) {
              return Center(child: Text('No books available'));
            } else {
// Filter books that match the user's field, are not sold, and have conditioncheck == true
              List filteredBooks = bookProvider.books.where((book) {
                final keywords = List<String>.from(book['keyword'] ?? []);
                final isSelled = book['selled'] == false; // Default to true if not found
                final isConditionChecked = book['conditioncheck'] == true; // Default to false if not found
                return keywords.contains(userField) && !isSelled && isConditionChecked; // Filter by conditioncheck == true
              }).toList();

// Add the rest of the books that do not match the user's field, are sold, or don't meet the conditioncheck
              List otherBooks = bookProvider.books.where((book) {
                final keywords = List<String>.from(book['keyword'] ?? []);
                final isSelled = book['selled']==false;
                final isConditionChecked = book['conditioncheck']==true;
                return (!keywords.contains(userField) && !isSelled && isConditionChecked) || isSelled;
              }).toList();

// Combine both lists, showing matching books first
              List displayBooks = [...filteredBooks, ...otherBooks];


              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                  childAspectRatio: 0.7,
                ),
                itemCount: displayBooks.length,
                itemBuilder: (context, index) {
                  final book = displayBooks[index];
                  final title = book['title'] ?? 'No Title';
                  final price = book['price'] ?? 'No Price';
                  final mrp = book['mrp'] ?? 'No MRP';
                  final List<dynamic> coverUrls = book['coverUrls'] ?? ['assets/book.png'];
                  final imageUrl = coverUrls.isNotEmpty ? coverUrls[0] : 'assets/book.png';

                  return InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) {
                        return BookDetailsPage(
                          bookId: book['bookId'],
                        );
                      }));
                    },
                    child: Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      elevation: 2.0,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: imageUrl.startsWith('http')
                                  ? Image.network(
                                imageUrl,
                                fit: BoxFit.contain,
                              )
                                  : Image.asset(
                                imageUrl,
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(height: 8.0),
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.0,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  "$price/-",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.0,
                                  ),
                                ),
                                Text(
                                  "$mrp M.R.P",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.0,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
