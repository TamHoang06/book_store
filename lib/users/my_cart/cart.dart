import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../entity/cart_item.dart';
import 'package:provider/provider.dart';
import '../../../../provider/cart_provider.dart';
import 'payment.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Set<String> _selectedBooks = {};

  void _clearSelection() {
    setState(() {
      _selectedBooks.clear();
    });
  }

  void _selectAll() {
    setState(() {
      if (_selectedBooks.length == Provider.of<CartProvider>(context, listen: false).items.length) {
        _selectedBooks.clear();
      } else {
        _selectedBooks.addAll(Provider.of<CartProvider>(context, listen: false).items.keys);
      }
    });
  }

  void _showDeleteConfirmation(String bookId, CartProvider cart) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa hàng'),
          content: const Text('Bạn có chắc chắn muốn xóa sản phẩm này khỏi giỏ hàng?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Hủy'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Xóa'),
              onPressed: () {
                cart.removeFromCart(bookId);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    double totalPrice = _selectedBooks.isEmpty
        ? 0
        : _selectedBooks.fold(0.0, (sum, bookId) {
      final item = cart.items[bookId];
      if (item != null) {
        return sum + (item.price * item.quantity);
      }
      return sum;
    });

    bool isPayButtonDisabled = _selectedBooks.isEmpty || totalPrice == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        backgroundColor: Colors.white,
        elevation: 4.0,
        actions: [
          if (_selectedBooks.isNotEmpty) ...[
            TextButton(
              onPressed: () {
                for (var bookId in _selectedBooks) {
                  cart.removeFromCart(bookId);
                }
                _clearSelection();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xóa các mục đã chọn!')),

                );
              },
              child: const Text(
                'Xóa',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ]
        ],
      ),
      body: cart.items.isEmpty
          ? const Center(
        child: Text(
          'Giỏ hàng của bạn đang trống!',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('books').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error fetching data: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No books available.'));
          }

          final books = snapshot.data!.docs;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    Checkbox(
                      value: _selectedBooks.length == cart.items.length,
                      onChanged: (value) {
                        _selectAll();
                      },
                    ),
                    const Text('Chọn tất cả'),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final cartItem = cart.items.values.toList()[index];
                    final book = books
                        .cast<QueryDocumentSnapshot<Object?>?>()
                        .firstWhere(
                          (book) => book?.get('book_id') == cartItem.bookId,
                      orElse: () => null,
                    );

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 16.0,
                      ),
                      elevation: 4.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selectedBooks.contains(cartItem.bookId),
                              onChanged: (value) {
                                setState(() {
                                  if (value!) {
                                    _selectedBooks.add(cartItem.bookId);  // Thêm vào danh sách chọn
                                  } else {
                                    _selectedBooks.remove(cartItem.bookId);  // Bỏ chọn
                                  }
                                });
                              },
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.network(
                                cartItem.img,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image_not_supported, size: 50),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cartItem.bookName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.0,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${cartItem.price.toStringAsFixed(0)}\$',
                                    style: const TextStyle(
                                      fontSize: 14.0,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                        onPressed: () {
                                          if (cartItem.quantity == 1) {
                                            _showDeleteConfirmation(cartItem.bookId, cart);
                                          } else {
                                            cart.updateQuantity(cartItem.bookId, cartItem.quantity - 1);
                                          }
                                        },
                                      ),
                                      Text(
                                        '${cartItem.quantity}',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                        onPressed: () {
                                          cart.updateQuantity(cartItem.bookId, cartItem.quantity + 1);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng tiền: ${totalPrice.toStringAsFixed(0)}\$',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: isPayButtonDisabled
                          ? null
                          : () {
                        final selectedItems = _selectedBooks
                            .map((bookId) => cart.items[bookId])
                            .whereType<CartItem>()
                            .toList();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentPage(
                              totalPrice: totalPrice,
                              selectedItemIds: _selectedBooks.toList(),
                              userId: 'user-id-placeholder', // Replace with actual user ID
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isPayButtonDisabled ? Colors.grey : Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: const Text(
                        'Thanh toán',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
