import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../provider/cart_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'email_service.dart';
import '../../entity/cart_item.dart';

class PaymentPage extends StatefulWidget {
  final double totalPrice;
  final List<String> selectedItemIds;
  final String userId;

  PaymentPage({
    Key? key,
    required this.totalPrice,
    required this.selectedItemIds,
    required this.userId,
  }) : super(key: key);

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  String selectedCard = 'Visa';

  @override
  void initState() {
    super.initState();
    _cardNumberController.text = '';
    _expiryDateController.text = '';
    _cardHolderController.text = '';
  }

  Future<void> _sendConfirmationEmail(BuildContext context, String userEmail, List<CartItem> cartItems) async {
    try {
      final success = await EmailService.sendPaymentConfirmationEmail(
        recipientEmail: userEmail,
        totalPrice: widget.totalPrice,
        cartItems: cartItems,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mã xác nhận đã được gửi tới email của bạn!')) ,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi gửi mã xác nhận qua email.')) ,
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi gửi mã xác nhận: $error')) ,
      );
    }
  }

  bool _validatePaymentInfo() {
    if (_cardNumberController.text.isEmpty ||
        _expiryDateController.text.isEmpty ||
        _cardHolderController.text.isEmpty) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;

    // Kiểm tra null trước khi sử dụng '!'
    final List<CartItem> selectedCartItems = widget.selectedItemIds
        .map((id) => cart.items[id])
        .whereType<CartItem>()  // Lọc null
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
      ),
      body: cart.items.isEmpty
          ? const Center(
        child: Text('Giỏ hàng của bạn trống'),
      )
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text(
                      'Tổng thanh toán:',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.totalPrice.toStringAsFixed(0)}\$',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Chọn loại thẻ:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCard = 'Visa';
                          _cardNumberController.text = '';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7.0),
                        decoration: BoxDecoration(
                          color: selectedCard == 'Visa' ? Colors.blueAccent : Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Image.network(
                              'https://cdn-icons-png.flaticon.com/128/196/196578.png',
                              width: screenWidth * 0.1,
                              height: screenWidth * 0.1,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Visa',
                              style: TextStyle(
                                color: selectedCard == 'Visa' ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCard = 'Vietinbank';
                          _cardNumberController.text = '';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7.0),
                        decoration: BoxDecoration(
                          color: selectedCard == 'Vietinbank' ? Colors.blueAccent : Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Image.network(
                              'https://cdn.haitrieu.com/wp-content/uploads/2022/01/Logo-VietinBank-CTG-Ori.png',
                              width: screenWidth * 0.1,
                              height: screenWidth * 0.1,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Vietinbank',
                              style: TextStyle(
                                color: selectedCard == 'Vietinbank' ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _cardNumberController,
                decoration: InputDecoration(
                  labelText: 'Số thẻ',
                  hintText: '9704 1234 5678 9123',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _expiryDateController,
                decoration: InputDecoration(
                  labelText: 'Tháng/Năm phát hành',
                  hintText: '12/18',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _cardHolderController,
                decoration: InputDecoration(
                  labelText: 'Tên chủ thẻ',
                  hintText: 'HOANG THANH TAM',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  if (_validatePaymentInfo()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Thanh toán thành công! Hóa đơn đã gửi về email của bạn.')),

                    );

                    final userEmail = FirebaseAuth.instance.currentUser?.email;
                    if (userEmail != null) {
                      _sendConfirmationEmail(context, userEmail, selectedCartItems);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Không thể lấy email người dùng.')),
                      );
                    }

                    cart.removeSelectedItemsFromCart(widget.selectedItemIds);

                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Vui lòng nhập đầy đủ thông tin thanh toán!')) ,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: Size(double.infinity, 50),
                ),
                child: const Text(
                  'Xác nhận thanh toán',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
