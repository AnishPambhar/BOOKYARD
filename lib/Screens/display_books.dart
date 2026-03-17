import 'package:book_yard/Provider/bookprovider.dart';
import 'package:book_yard/Screens/BookDetails.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class SimilarBooksPage extends StatefulWidget {
  final List<String> bookIds;
  final String author;
  final String category;
  final String search;

  SimilarBooksPage({
    this.author = '',
    this.category = '',
    this.search = '',
    this.bookIds = const [],
  });

  @override
  _SimilarBooksPageState createState() => _SimilarBooksPageState();
}

class _SimilarBooksPageState extends State<SimilarBooksPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: GestureDetector(
          onTap: () {
            Navigator.pop(context); // Pop page when tapped
          },
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(width: 1, color: Color(0xff73673d)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    widget.search.isNotEmpty ? widget.search : 'Search',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Icon(
                    Icons.search,
                    color: Color(0xff73673d),
                  ),
                )
              ],
            ),
          ),
        ),
        backgroundColor: Color(0xff73673d),
      ),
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
            } else {
              List<dynamic> booksToDisplay;
              if (widget.bookIds.isNotEmpty) {
                booksToDisplay = bookProvider.getBooksByIds(widget.bookIds);
              } else {
                booksToDisplay = bookProvider.getSimilarBooks(
                  widget.author,
                  widget.category,
                );
              }

              if (booksToDisplay.isEmpty) {
                return Center(child: Text('No books available'));
              }

              return GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                  childAspectRatio: 0.7,
                ),
                itemCount: booksToDisplay.length,
                itemBuilder: (context, index) {
                  final book = booksToDisplay[index].data() as Map<
                      String,
                      dynamic>;
                  final title = book['title'] ?? 'No Title';
                  final price = book['price'] ?? 'No Price';
                  final mrp = book['mrp'] ?? 'No MRP';
                  final List<dynamic> coverUrls =
                      book['coverUrls'] ?? ['assets/book.png'];
                  final imageUrl = coverUrls.isNotEmpty
                      ? coverUrls[0]
                      : 'assets/book.png';

                  return InkWell(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                            return BookDetailsPage(
                              bookId: book['bookId'] ?? 'No ID',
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