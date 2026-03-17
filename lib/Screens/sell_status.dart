import 'package:book_yard/Provider/bookprovider.dart'; // Use BookProvider
import 'package:book_yard/Screens/sell_tracling.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import FirebaseAuth

class MySellStatus extends StatefulWidget {
  @override
  _MySellStatusState createState() => _MySellStatusState();
}

class _MySellStatusState extends State<MySellStatus> {
  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser!.uid; // Get current user UID

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff73673d),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'My Books',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Metropolis',
            color: Colors.white,
            fontSize: 24,
          ),
        ),
      ),
      body: Consumer<BookProvider>(
        builder: (context, bookProvider, child) {
          if (bookProvider.isLoading) {
            EasyLoading.show(status: 'Loading...');
            return SizedBox(); // Empty widget while loading
          } else if (bookProvider.errorMessage != null) {
            EasyLoading.showError('Error: ${bookProvider.errorMessage}');
            return SizedBox(); // Empty widget while error
          } else {
            EasyLoading.dismiss();
          }

          // Filter books where 'userId' matches the current authenticated user's uid
          var filteredBooks = bookProvider.books
              .where((book) => (book.data() as Map<String, dynamic>)['uid'] == uid)
              .toList();

          if (filteredBooks.isEmpty) {
            return Center(
              child: Text(
                "No books found.",
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'Metropolis',
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: filteredBooks.length,
            itemBuilder: (context, index) {
              var bookData = filteredBooks[index].data() as Map<String, dynamic>?; // Explicitly cast

              if (bookData == null) {
                EasyLoading.showError('Error: Data is null');
                return SizedBox(); // Empty widget if data is null
              }

              List<dynamic>? imageList = bookData['coverUrls'] as List<dynamic>?;
              String imageUrl = imageList != null && imageList.isNotEmpty
                  ? imageList[0] as String
                  : 'https://via.placeholder.com/150';

              String title = bookData['title'] ?? 'Unknown Title';
              String author = bookData['author'] ?? 'Unknown Author';
              String publisher = bookData['publisher'] ?? 'Unknown Publisher';

              // Determine order status
              var statusInfo = _determineOrderStatus(bookData);
              String status = statusInfo['text'];
              Color statusColor = statusInfo['color'];

              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: ListTile(
                  leading: Image.network(imageUrl),
                  title: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Metropolis',
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Author: $author'),
                      Text('Publisher: $publisher'),
                      Text(
                        'Status: $status',
                        style: TextStyle(color: statusColor),
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SellTrackingPage(bookId: filteredBooks[index].id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Map<String, dynamic> _determineOrderStatus(Map<String, dynamic> orderData) {
    if (orderData['payment'] == true) {
      return {
        'text': 'Payment Released',
        'color': Colors.green,
      };
    } else if (orderData['handover'] == true) {
      return {
        'text': 'Book Handed Over',
        'color': Colors.blue,
      };
    } else if (orderData['scheduled'] == true) {
      return {
        'text': 'Handover Scheduled',
        'color': Colors.orange,
      };
    } else if (orderData['selled'] == true) {
      return {
        'text': 'Book Sold',
        'color': Colors.yellow,
      };
    } else if (orderData['conditioncheck'] == true) {
      return {
        'text': 'Verification by Team',
        'color': Colors.purple,
      };
    } else {
      return {
        'text': 'Pending',
        'color': Colors.red,
      };
    }
  }
}
