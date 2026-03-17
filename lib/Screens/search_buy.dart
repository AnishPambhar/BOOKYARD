import 'dart:async';
import 'package:book_yard/Screens/display_books.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // For Firestore

class SearchBuy extends StatefulWidget {
  const SearchBuy({Key? key}) : super(key: key);

  @override
  State<SearchBuy> createState() => _SearchBuyState();
}

class _SearchBuyState extends State<SearchBuy> {
  bool _isSearching = false;
  TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];

  // Speech recognition variables
  bool _hasSpeech = false;
  double _speechLevel = 0.0;
  String lastWords = '';
  final SpeechToText _speechToText = SpeechToText();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    initSpeechState();
  }

  Future<void> initSpeechState() async {
    var hasSpeech = await _speechToText.initialize(
      onError: _errorListener,
      onStatus: _statusListener,
    );
    setState(() {
      _hasSpeech = hasSpeech;
    });
  }

  void _onSearchChanged() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _isSearching = true;
      });
      _fetchSearchResults(_searchController.text);
    } else {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
    }
  }

  Future<void> _fetchSearchResults(String query) async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('books').get();
      List<QueryDocumentSnapshot> books = snapshot.docs;

      Set<String> uniqueBooks = {};
      List<Map<String, dynamic>> searchResults = books.where((doc) {
        final title = doc['title'].toString().toLowerCase();
        final author = doc['author'].toString().toLowerCase();
        final List<dynamic> keywords = doc['keyword'] ?? [];

        // Check if the query matches the title, author, or any keyword
        return title.contains(query.toLowerCase()) ||
            author.contains(query.toLowerCase()) ||
            keywords.any((keyword) => keyword.toString().toLowerCase().contains(query.toLowerCase()));
      }).where((doc) {
        final combination = '${doc['title']}_${doc['author']}';
        if (uniqueBooks.contains(combination)) {
          return false;
        } else {
          uniqueBooks.add(combination);
          return true;
        }
      }).map((doc) {
        return {
          'bookId': doc.id,
          'title': doc['title'],
          'author': doc['author'],
        };
      }).toList();

      setState(() {
        _searchResults = searchResults;
      });
    } catch (e) {
      print("Error fetching search results: $e");
    }
  }

  void _startListening() {
    lastWords = '';
    _speechToText.listen(
      onResult: _resultListener,
      listenFor: Duration(seconds: 10),
      onSoundLevelChange: _soundLevelListener,
      cancelOnError: true,
    );
  }

  void _stopListening() {
    _speechToText.stop();
  }

  void _resultListener(SpeechRecognitionResult result) {
    setState(() {
      lastWords = result.recognizedWords;
      _searchController.text = lastWords; // Fill in the search text
    });
  }

  void _soundLevelListener(double level) {
    setState(() {
      _speechLevel = level;
    });
  }

  void _statusListener(String status) {
    setState(() {});
  }

  void _errorListener(SpeechRecognitionError error) {
    setState(() {
      lastWords = "Error: ${error.errorMsg}";
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _speechToText.stop();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _isSearching = true;
                });
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isSearching
                    ? Container(
                  key: const ValueKey(1),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: const Color(0xff73673d)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              hintText: "Search by book, author...",
                              hintStyle: TextStyle(fontSize: 18),
                              border: InputBorder.none,
                            ),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (value) async {
                              final snapshot = await FirebaseFirestore.instance.collection('books').get();
                              List<QueryDocumentSnapshot> books = snapshot.docs;

                              final List<String> bookIds = books.where((doc) {
                                final title = doc['title'].toString().toLowerCase();
                                final author = doc['author'].toString().toLowerCase();
                                final keywords = List<String>.from(doc['keyword'] ?? []).map((keyword) => keyword.toLowerCase());

                                // Check if the input value matches the title, author, or any of the keywords
                                return title.contains(value.toLowerCase()) ||
                                    author.contains(value.toLowerCase()) ||
                                    keywords.any((keyword) => keyword.contains(value.toLowerCase()));
                              }).map((doc) => doc.id).toList();

                              if (bookIds.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SimilarBooksPage(
                                      bookIds: bookIds,
                                      search: value,
                                    ),
                                  ),
                                );
                              }
                            },

                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.clear, color: Color(0xff73673d)),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _isSearching = false;
                            _searchResults = [];
                          });
                        },
                      ),
                    ],
                  ),
                )
                    : Container(
                  key: const ValueKey(0),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 3,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset("assets/book.png"),
                          const SizedBox(width: 10),
                          Text(
                            "Search by book, author...",
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: IconButton(
                          icon: Icon(
                            _speechToText.isListening ? Icons.stop : Icons.mic,
                            color: Color(0xff73673d),
                          ),
                          onPressed: _hasSpeech
                              ? (_speechToText.isListening ? _stopListening : _startListening)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _searchResults.isNotEmpty
                ? ListView.builder(
              itemCount: _searchResults.length,
              itemBuilder: (context, index) {
                final book = _searchResults[index];
                return ListTile(
                  leading: Icon(Icons.book, color: Color(0xff73673d)),
                  title: Text(
                    book['title'],
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    book['author'],
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(Icons.arrow_forward, color: Color(0xff73673d)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SimilarBooksPage(
                          author: book['author'] ?? 'Unknown Author',
                          category: book['publisher'] ?? 'Unknown Publisher',
                          search: _searchController.text.toString(),
                        ),
                      ),
                    );
                  },
                );
              },
            )
                : _speechToText.isListening
                ? Container(
              alignment: Alignment.center,
              child: ListeningBars(level: _speechLevel),
            )
                : Center(
              child: Image.asset(
                "assets/research.png",
                height: MediaQuery.of(context).size.height * 0.12,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }


}
class ListeningBars extends StatefulWidget {
  final double level;

  const ListeningBars({Key? key, required this.level}) : super(key: key);

  @override
  _ListeningBarsState createState() => _ListeningBarsState();
}

class _ListeningBarsState extends State<ListeningBars> {
  double bar1Height = 20.0;
  double bar2Height = 30.0;
  double bar3Height = 20.0;

  @override
  void didUpdateWidget(covariant ListeningBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    animateBars();
  }

  void animateBars() {
    double audioLevel = widget.level;

    if (audioLevel <= 0.0) {
      audioLevel = 0.0;
    }

    bar1Height = 20.0 + audioLevel * 4;
    bar2Height = 30.0 + audioLevel * 4;
    bar3Height = 20.0 + audioLevel * 4;

    setState(() {}); // Trigger animation update
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildBar(bar1Height),
        SizedBox(width: 4),
        _buildBar(bar2Height),
        SizedBox(width: 4),
        _buildBar(bar3Height),
      ],
    );
  }

  Widget _buildBar(double height) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 12.0, // Width of each bar
      height: height,
      decoration: BoxDecoration(
        color: Color(0xff73673d), // Adjust color as needed
        borderRadius: BorderRadius.circular(8.0), // Rounded corners
      ),
    );
  }
}
