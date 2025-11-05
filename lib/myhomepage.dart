import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'users/myhome/home_page.dart';
import 'users/favourite.dart';
import 'users/search.dart';
import 'users/my_cart/cart.dart';
import 'users/my_profile/profile.dart';
import 'provider/cart_provider.dart';
import 'provider/favourite_provider.dart';
import 'provider/category_provider.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const FavouritePage(),
    const SearchPage(),
    const CartPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
        title: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (userSnapshot.hasError || !userSnapshot.hasData) {
              return const Text('Chào Mừng Đến Với HTT Book Store');
            }

            final user = userSnapshot.data!;
            final uid = user.uid;

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const Text('Chào Mừng Đến Với HTT Book Store');
                }

                final userDoc = snapshot.data!;
                final name = userDoc.get('name') ?? 'User';
                final imgUrl = userDoc.get('img') ?? '';

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Chào Mừng $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    CircleAvatar(
                      radius: 15,
                      backgroundImage: imgUrl.isNotEmpty
                          ? NetworkImage(imgUrl)
                          : const AssetImage('assets/default_avatar.png') as ImageProvider,
                      child: imgUrl.isEmpty
                          ? const Icon(Icons.person, size: 24, color: Colors.white) // Hiển thị icon nếu không có ảnh
                          : null,
                    ),
                  ],
                );
              },
            );
          },
        ),
      )
          : null,
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Yêu Thích',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Tìm Kiếm',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Giỏ Hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Hồ Sơ',
          ),
        ],
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}
