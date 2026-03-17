import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NewBookProvider with ChangeNotifier {
  List<DocumentSnapshot> books = [];
  bool isLoading = true;
  String? errorMessage;

  // Constructor to fetch books
  NewBookProvider() {
    fetchBooks();
  }

  void fetchBooks() {
    isLoading = true;
    notifyListeners();

    // Listen for real-time updates from Firestore
    FirebaseFirestore.instance
        .collection('books')
        .where('reject', isEqualTo: false)
        .snapshots()
        .listen((QuerySnapshot querySnapshot) {
      books = querySnapshot.docs;
      isLoading = false;
      errorMessage = null; // Reset error message on success
      notifyListeners();
    }, onError: (error) {
      errorMessage = 'Failed to load books: $error';
      isLoading = false;
      notifyListeners();
    });
  }
}
