import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/cart_provider.dart';
import '../provider/favourite_provider.dart';

class FavouritePage extends StatelessWidget {
  const FavouritePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final favouriteIds = Provider.of<FavouriteProvider>(context)
        .favourites
        .map((item) => item['bookId'])
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách yêu thích'),
        backgroundColor: Colors.white,
        elevation: 4.0,
      ),
      body: favouriteIds.isEmpty
          ? const Center(
        child: Text(
          'Chưa có sản phẩm nào được yêu thích!',
          style: TextStyle(fontSize: 16.0, color: Colors.grey),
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
              child: Text('Lỗi khi lấy dữ liệu: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Không có sách nào.'));
          }

          final books = snapshot.data!.docs.where((book) {
            final bookId = book.get('book_id');
            return favouriteIds.contains(bookId);
          }).toList();

          if (books.isEmpty) {
            return const Center(
              child: Text('Không có sách yêu thích!'),
            );
          }

          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: 0.5,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              final bookId = book.get('book_id') ?? 'Unknown ID';
              final bookName = book.get('book_name') ?? 'Tên sách không xác định';
              final img = book.get('img') ?? 'https://via.placeholder.com/150';
              final price = book.get('price') ?? 0;
              final category = book.get('category') ?? 'Danh mục không xác định';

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
                          Text(
                            bookName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.0,
                            ),
                            maxLines: 1, // Đảm bảo tên sách không quá một dòng
                            overflow: TextOverflow.ellipsis, // Cắt bớt nếu dài
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            'Thể loại: $category',
                            style: const TextStyle(
                              fontSize: 14.0,
                              color: Colors.black,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4.0),
                          Text('Giá tiền: ${price.toString()}\$'),
                          const SizedBox(height: 4.0),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.shopping_cart),
                                onPressed: () {
                                  Provider.of<CartProvider>(context, listen: false)
                                      .addToCart(bookId, bookName, img, price.toDouble());
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('$bookName đã được thêm vào giỏ hàng')),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.heart_broken, color: Colors.red),
                                onPressed: () {
                                  Provider.of<FavouriteProvider>(context, listen: false)
                                      .removeFromFavourites(bookId);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('$bookName đã bị xóa khỏi yêu thích')),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
