import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'book_detail_page.dart'; // Import trang chi tiết sách

class BookCard extends StatelessWidget {
  final DocumentSnapshot book;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const BookCard({
    super.key,
    required this.book,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bookName = book['book_name'];
    final img = book['img'];
    final price = book['price'];
    final category = book['category'];

    final user = FirebaseAuth.instance.currentUser;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data?.exists == false) {
          return const Center(child: Text('User data not found.'));
        }

        final userData = snapshot.data?.data() as Map<String, dynamic>;
        final userRole = userData['role'] ?? '';

        if (userRole != 'User' && userRole != 'Admin') {
          return const Center(child: Text('Bạn không có quyền xem sách này.'));
        }

        return Card(
          elevation: 4.0,
          margin: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Image.network(
                  img,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 50);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookDetailPage(book: book),
                          ),
                        );
                      },
                      child: Text(
                        bookName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Thể loại: $category'),
                    Text('Giá tiền: ${price.toString()}\$'),
                  ],
                ),
              ),
              ButtonBar(
                children: [
                  if (userRole == 'Admin') ...[
                    IconButton(icon: const Icon(Icons.edit), onPressed: onEdit),
                    IconButton(icon: const Icon(Icons.delete), onPressed: onDelete),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
