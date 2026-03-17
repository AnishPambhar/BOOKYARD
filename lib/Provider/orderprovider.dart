import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class OrderProvider with ChangeNotifier {
  List<Map<String, dynamic>> _orderWithBookDetails = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, dynamic>> get orderWithBookDetails => _orderWithBookDetails;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  OrderProvider() {
    listenToOrder();
  }

  void listenToOrder() {
    FirebaseFirestore.instance.collection('orders').snapshots().listen(
      (snapshot) async {
        _orderWithBookDetails = []; // Reset the list

        for (var order in snapshot.docs) {
          String bookId = order['bookId']; // Ensure 'bookId' is a String

          try {
            // Fetch book details from the 'books' collection
            var bookSnapshot = await FirebaseFirestore.instance
                .collection('books')
                .doc(bookId)
                .get();

            if (bookSnapshot.exists) {
              var bookData = bookSnapshot.data() as Map<String, dynamic>;

              // Retrieve the CancelDate from the order (if it's a Timestamp, convert it to DateTime)
              var cancelDate =
                  order['CancelDate']; // Handle if CancelDate is null

              _orderWithBookDetails.add({
                'orderData': order.data(),
                'bookData': bookData,
                'cancelDate': cancelDate, // Add the CancelDate to the map
              });
            }
          } catch (e) {
            _errorMessage = 'Failed to fetch book details: $e';
          }
        }

        _isLoading = false;
        notifyListeners(); // Notify listeners to rebuild the UI
      },
      onError: (e) {
        _errorMessage = 'Failed to load orders: $e';
        _isLoading = false;
        notifyListeners(); // Notify listeners even on error
      },
    );
  }
}
