import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class OrderDetailsProvider with ChangeNotifier {
  DocumentSnapshot? bookDetails;
  DocumentSnapshot? orderDetaiils;
  String? imageUrl;
  String? sellerHandoverTime;
  String? buyerHandoverTime;
  bool? SellerHandover;
  bool? BuyererHandover;
  bool? HandOverDone;
  bool? Paymnet;

  bool? orderConfirmed;
  bool? sellerConfirmed;
  bool? readyForPickup;
  bool? delivered;
  bool? CancelOrder;
  String? ordertime;
  String? canceltime;
  String? position;

  Future<void> fetchOrderDetails(String orderId) async {
    try {
      // Fetch the order details using the orderId
      DocumentSnapshot orderSnapshot = await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .get();
      if (orderSnapshot.exists) {
        orderDetaiils = orderSnapshot;
        notifyListeners();
      }

      if (orderSnapshot.exists) {
        String bookId = orderSnapshot.get('bookId');
        sellerHandoverTime = orderSnapshot.get('sellerHandoverTime');
        buyerHandoverTime = orderSnapshot.get('time');
        SellerHandover = orderSnapshot.get('SellerHandover');
        BuyererHandover = orderSnapshot.get('BuyerHandover');
        Paymnet = orderSnapshot.get('PaymentDone');
        orderConfirmed = orderSnapshot.get('orderconfirmed');
        sellerConfirmed = orderSnapshot.get('SellerConfirmed');
        readyForPickup = orderSnapshot.get('pickup');
        delivered = orderSnapshot.get('Delivered');
        ordertime = orderSnapshot.get('createdAt');
        canceltime = orderSnapshot.get('CancelDate');
        position = orderSnapshot.get('position');
        CancelOrder = orderSnapshot.get('CancelOrder');

        // Fetch the book details using the bookId
        DocumentSnapshot bookSnapshot = await FirebaseFirestore.instance
            .collection('books')
            .doc(bookId)
            .get();

        List<dynamic>? imageList = bookSnapshot['coverUrls'] as List<dynamic>?;
        imageUrl = imageList != null && imageList.isNotEmpty
            ? imageList[0] as String
            : 'https://via.placeholder.com/150';

        if (bookSnapshot.exists) {
          bookDetails = bookSnapshot;
          notifyListeners(); // Notify listeners of changes
        }
      }
    } catch (e) {
      print('Error fetching order/book details: $e');
    }
  }

  // Method to update buyer handover time
  void updateBuyerHandoverTime(String newTime) {
    buyerHandoverTime = newTime;
    notifyListeners(); // Notify listeners of changes
  }

  // Method to update seller handover time
  void updateSellerHandoverTime(String newTime) {
    sellerHandoverTime = newTime;
    notifyListeners(); // Notify listeners of changes
  }

  void setBuyerHandover(bool value) {
    BuyererHandover = value;
    notifyListeners(); // Notify listeners to rebuild the UI
  }

  void setSellerHandover(bool value) {
    SellerHandover = value;
    notifyListeners(); // Notify listeners to rebuild the UI
  }

  void cancel(bool value) {
    CancelOrder = value;
    notifyListeners(); // Notify listeners to rebuild the UI
  }

  void setPaymnet(bool value) {
    Paymnet = value;
    notifyListeners(); // Notify listeners to rebuild the UI
  }
}
