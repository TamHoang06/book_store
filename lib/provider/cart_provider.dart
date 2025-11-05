import 'package:flutter/material.dart';
import '../entity/cart_item.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  void addToCart(String bookId, String bookName, String img, double price) {
    if (_items.containsKey(bookId)) {
      _items[bookId]!.quantity += 1;
    } else {
      _items[bookId] = CartItem(
        bookId: bookId,
        bookName: bookName,
        img: img,
        price: price,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  void removeFromCart(String bookId) {
    _items.remove(bookId);
    notifyListeners();
  }

  void updateQuantity(String bookId, int newQuantity) {
    if (_items.containsKey(bookId)) {
      _items[bookId]!.quantity = newQuantity;
      if (_items[bookId]!.quantity <= 0) {
        removeFromCart(bookId);
      }
      notifyListeners();
    }
  }

  double get totalAmount {
    return _items.values
        .fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  void removeSelectedItemsFromCart(List<String> selectedItemIds) {
    for (var bookId in selectedItemIds) {
      _items.remove(bookId);
    }
    notifyListeners();
  }
}
