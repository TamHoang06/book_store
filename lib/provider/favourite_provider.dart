import 'package:flutter/material.dart';

class FavouriteProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _favourites = [];

  List<Map<String, dynamic>> get favourites => List.unmodifiable(_favourites);

  void addToFavourites(String bookId, String bookName, String img, double price) {
    if (!_favourites.any((item) => item['bookId'] == bookId)) {
      _favourites.add({
        'bookId': bookId,
        'bookName': bookName,
        'img': img,
        'price': price,
      });
      notifyListeners();
    }
  }

  void removeFromFavourites(String bookId) {
    _favourites.removeWhere((item) => item['bookId'] == bookId);
    notifyListeners();
  }

  bool isFavourite(String bookId) {
    return _favourites.any((item) => item['bookId'] == bookId);
  }
}
