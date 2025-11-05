import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'book_detail_dialog.dart';
import '../../provider/cart_provider.dart';
import '../../provider/favourite_provider.dart';

class BookCard extends StatelessWidget {
  final dynamic book;

  const BookCard({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final bookId = book.get('book_id') ?? 'Unknown ID';
    final bookName = book.get('book_name') ?? 'Unknown Name';
    final category = book.get('category') ?? 'Unknown Category';
    final img = book.get('img') ?? 'https://upload.wikimedia.org/wikipedia/commons/a/a3/Image-not-found.png?20210521171500';
    final num price = book.get('price') ?? 0.0;

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) {
            return BookDetailDialog(bookName: bookName, img: img, category: category, price: price);
          },
        );
      },
      child: Card(
        elevation: 4.0,
        margin: const EdgeInsets.all(4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(
                img,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[300],
                    child: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/a/a3/Image-not-found.png?20210521171500',
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0), // Adjusted padding for more compact layout
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bookName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.0,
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
                              SnackBar(content: Text('$bookName đã được thêm vào danh sách yêu thích.')),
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
      ),
    );
  }
}
