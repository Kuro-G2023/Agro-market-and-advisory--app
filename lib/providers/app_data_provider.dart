import 'package:flutter/material.dart';

class AppDataProvider with ChangeNotifier {
  List<Map<String, dynamic>> marketData = [];
  List<Map<String, dynamic>> userListings = [];
  List<String> queries = [];

  void buyCrop(String crop, double price) {
    marketData.add({'crop': crop, 'price': price, 'timestamp': DateTime.now()});
    notifyListeners();
  }

  void sellCrop(String crop, double price, {double quantity = 1.0}) {
    userListings.add({
      'crop': crop,
      'price': price,
      'quantity': quantity,
      'timestamp': DateTime.now()
    });
    notifyListeners();
  }

  void submitQuery(String query) {
    queries.add(query);
    notifyListeners();
  }
}
