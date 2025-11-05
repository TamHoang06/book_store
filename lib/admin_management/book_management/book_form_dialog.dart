import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookFormDialog extends StatefulWidget {
  final String? bookId;
  const BookFormDialog({Key? key, this.bookId}) : super(key: key);

  @override
  _BookFormDialogState createState() => _BookFormDialogState();
}

class _BookFormDialogState extends State<BookFormDialog> {
  final TextEditingController bookNameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();
  String? selectedCategory;
  final List<String> categories = [
    'Tình cảm',
    'Tâm lý',
    'Kinh dị',
    'Phiêu lưu',
    'Dạy nấu ăn',
    'Khoa học',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.bookId != null) {
      _loadBookData();
    }
  }

  Future<void> _loadBookData() async {
    final bookRef =
    FirebaseFirestore.instance.collection('books').doc(widget.bookId);
    final docSnapshot = await bookRef.get();
    if (docSnapshot.exists) {
      final bookData = docSnapshot.data()!;
      bookNameController.text = bookData['book_name'] ?? '';
      priceController.text = bookData['price'].toString();
      imageUrlController.text = bookData['img'] ?? '';
      selectedCategory = bookData['category'] ?? categories[0];
      setState(() {});
    }
  }

  Future<void> _saveBook(BuildContext context) async {
    final bookName = bookNameController.text;
    final price = double.tryParse(priceController.text) ?? 0.0;
    final imageUrl = imageUrlController.text.isEmpty
        ? 'https://via.placeholder.com/150'
        : imageUrlController.text;

    final firestore = FirebaseFirestore.instance;

    if (widget.bookId == null) {
      // Thêm sách mới (Firestore tự tạo book_id và lưu vào field "book_id")
      final newDocRef = firestore.collection('books').doc();
      await newDocRef.set({
        'book_id': newDocRef.id,
        'book_name': bookName,
        'price': price,
        'img': imageUrl,
        'category': selectedCategory,
      });
    } else {
      // Cập nhật sách đã tồn tại
      await firestore.collection('books').doc(widget.bookId).update({
        'book_name': bookName,
        'price': price,
        'img': imageUrl,
        'category': selectedCategory,
      });
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.bookId == null ? 'Thêm sách mới' : 'Sửa sách'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: bookNameController,
              decoration: const InputDecoration(labelText: 'Tên sách'),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Giá sách'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: imageUrlController,
              decoration: const InputDecoration(labelText: 'URL hình ảnh'),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: selectedCategory,
              onChanged: (String? newValue) {
                setState(() {
                  selectedCategory = newValue;
                });
              },
              items: categories.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              isExpanded: true,
              hint: const Text('Chọn thể loại'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _saveBook(context),
          child: Text(widget.bookId == null ? 'Thêm' : 'Cập nhật'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
      ],
    );
  }
}
