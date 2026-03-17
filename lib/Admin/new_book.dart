import 'package:book_yard/Admin/new_book_details.dart';
import 'package:book_yard/Provider/newbookprovider.dart';
import 'package:flutter/material.dart';
import 'package:book_yard/Provider/bookprovider.dart';
import 'package:book_yard/Screens/BookDetails.dart';
import 'package:book_yard/Screens/search_buy.dart';
import 'package:book_yard/common/bottom_NavigationBar.dart';
import 'package:book_yard/common/drawaer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
class NewBook extends StatefulWidget {
  const NewBook({Key? key}) : super(key: key);

  @override
  State<NewBook> createState() => _NewBookState();
}

class _NewBookState extends State<NewBook> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff73673d),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navigator.pop(context);
          },
        ),
        title: Text(
          'New Books',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Metropolis',
            color: Colors.white,
            fontSize: 24,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Consumer<NewBookProvider>(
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
              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                  childAspectRatio: 0.7,
                ),
                itemCount: bookProvider.books.length,
                itemBuilder: (context, index) {
                  final book = bookProvider.books[index];
                  final title = book['title'] ?? 'No Title';
                  final price = book['price'] ?? 'No Price';
                  final mrp = book['mrp'] ?? 'No MRP';
                  final List<dynamic> coverUrls =
                      book['coverUrls'] ?? ['assets/book.png'];
                  final imageUrl = coverUrls.isNotEmpty
                      ? coverUrls[0]
                      : 'assets/book.png';
// print("&&&&&&&&&&&&&&&&&");
                  return InkWell(
                    onTap: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context){
                        return NewBookDetailsPage(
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
