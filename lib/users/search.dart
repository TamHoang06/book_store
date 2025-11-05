import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../provider/cart_provider.dart';
import '../provider/favourite_provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearchVisible = false;

  void _searchBooks() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm sách'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearchVisible = !_isSearchVisible;
                });
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isSearchVisible)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Tìm kiếm theo tên sách',
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.clear),
                ),
                onChanged: (value) {
                  _searchBooks();
                },
              ),
            ),
          Expanded(
            child: _searchQuery.isEmpty
                ? const Center(
              child: Text('Hãy nhập từ khóa để tìm kiếm theo tên sách'),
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
                  return const Center(child: Text('Không có sách nào.'));
                }

                final books = snapshot.data!.docs;

                final filteredBooks = books.where((book) {
                  final bookName = book.get('book_name')?.toLowerCase() ?? '';
                  return bookName.contains(_searchQuery);
                }).toList();

                if (filteredBooks.isEmpty) {
                  return const Center(child: Text('Không tìm thấy sách nào.'));
                }

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                    childAspectRatio: 0.5,
                  ),
                  itemCount: filteredBooks.length,
                  itemBuilder: (context, index) {
                    final book = filteredBooks[index];
                    final bookId = book.get('book_id') ?? 'Unknown ID';
                    final bookName = book.get('book_name') ?? 'Unknown Name';
                    final img = book.get('img') ?? 'https://via.placeholder.com/150';
                    final price = book.get('price') ?? 0;

                    return Card(
                      elevation: 4.0,
                      margin: const EdgeInsets.all(8.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                              child: Image.network(
                                img,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(Icons.image_not_supported, size: 50);
                                },
                              ),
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
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4.0),
                                Text('Giá tiền: ${price.toString()}\$'),
                                const SizedBox(height: 8.0),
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
                                      icon: Provider.of<FavouriteProvider>(context)
                                          .favourites
                                          .any((item) => item['bookId'] == bookId)
                                          ? const Icon(Icons.favorite, color: Colors.red)
                                          : const Icon(Icons.favorite_border),
                                      onPressed: () {
                                        final favProvider = Provider.of<FavouriteProvider>(context, listen: false);
                                        if (favProvider.favourites.any((item) => item['bookId'] == bookId)) {
                                          favProvider.removeFromFavourites(bookId);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('$bookName đã bị xóa khỏi yêu thích')),
                                          );
                                        } else {
                                          favProvider.addToFavourites(bookId, bookName, img, price.toDouble());
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('$bookName đã được thêm vào yêu thích')),
                                          );
                                        }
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
          ),
        ],
      ),
    );
  }
}
