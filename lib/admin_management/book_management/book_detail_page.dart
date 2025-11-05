import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookDetailPage extends StatelessWidget {
  final DocumentSnapshot book;

  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final bookName = book['book_name'];
    final img = book['img'];
    final price = book['price'];
    final category = book['category'];

    return Scaffold(
      appBar: AppBar(
        title: Text(bookName),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Full-width image with auto-scaling and aspect ratio handling
              AspectRatio(
                aspectRatio: 16 / 9, // You can adjust this ratio depending on the image aspect
                child: Image.network(
                  img,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 50);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                bookName,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Thể loại: $category', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text('Giá tiền: ${price.toString()}\$', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
