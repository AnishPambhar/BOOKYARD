import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class BookProvider with ChangeNotifier {
  List<QueryDocumentSnapshot> _books = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<QueryDocumentSnapshot> get books => _books;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  BookProvider() {
    listenToBooks();
  }

  void listenToBooks() {
    FirebaseFirestore.instance.collection('books').snapshots().listen(
          (snapshot) {
        _books = snapshot.docs;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load books: $e';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // Fetch books by a list of bookIds
  List<QueryDocumentSnapshot> getBooksByIds(List<String> bookIds) {
    return _books.where((book) {
      final bookId = book['bookId'];
      return bookId != null && bookIds.contains(bookId);
    }).toList();
  }

  // Fetch similar books based on author or publisher
  List<QueryDocumentSnapshot> getSimilarBooks(String author, String category) {
    return _books.where((book) {
      final bookAuthor = book['author'];
      final bookCategory = book['publisher'];
      return (bookAuthor != null && bookAuthor == author) ||
          (bookCategory != null && bookCategory == category);
    }).toList();
  }
}
