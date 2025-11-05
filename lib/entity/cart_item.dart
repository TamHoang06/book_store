class CartItem {
  final String bookId;
  final String bookName;
  final String img;
  final double price;
  int quantity;

  CartItem({
    required this.bookId,
    required this.bookName,
    required this.img,
    required this.price,
    this.quantity = 1,
  });

  double get totalPrice => price * quantity;

  void updateQuantity(int newQuantity) {
    quantity = newQuantity;
  }
}
