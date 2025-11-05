import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'category_item.dart';
import 'book_card.dart';
import 'book_detail_dialog.dart';
import '../../provider/category_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildCategoryItem(context, "Tất cả", Icons.library_books),
                _buildCategoryItem(context, "Tình cảm", Icons.favorite),
                _buildCategoryItem(context, "Tâm lý", Icons.mood),
                _buildCategoryItem(context, "Kinh dị", Icons.emoji_nature),
                _buildCategoryItem(context, "Phiêu lưu", Icons.explore),
                _buildCategoryItem(context, "Dạy nấu ăn", Icons.restaurant),
                _buildCategoryItem(context, "Khoa học", Icons.science),
              ],
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('books').snapshots(),
            builder: (context, snapshot) {
              final selectedCategory = context.watch<CategoryProvider>().selectedCategory;

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Đã xảy ra lỗi: ${snapshot.error}'));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('Không có sách nào.'));
              }

              final books = selectedCategory == "Tất cả"
                  ? snapshot.data!.docs
                  : snapshot.data!.docs.where((book) => book.get('category') == selectedCategory).toList();

              return GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 4.0,
                  mainAxisSpacing: 4.0,
                  childAspectRatio: 0.5,
                ),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  return BookCard(book: books[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(BuildContext context, String category, IconData icon) {
    return CategoryItem(category: category, icon: icon);
  }
}
