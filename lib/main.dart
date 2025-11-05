import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'provider/cart_provider.dart';
import 'provider/favourite_provider.dart';
import 'provider/category_provider.dart';
import 'users/my_cart/cart.dart';
import 'myhomepage.dart';
import 'auth/login.dart';
import 'admin_management/book_management/book_management_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavouriteProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: MaterialApp(
        title: 'Book Store',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Center(child: Text('Đã có lỗi xảy ra.'));
              }

              if (snapshot.hasData) {
                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('users')
                      .doc(snapshot.data!.uid)
                      .get(),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (userSnapshot.hasError) {
                      return const Center(child: Text('Đã có lỗi khi tải thông tin người dùng.'));
                    }

                    final userDoc = userSnapshot.data;
                    if (userDoc != null) {
                      final role = userDoc['role'];

                      if (role == 'Admin') {
                        return const BookManagementPage();
                      } else {
                        return const MyHomePage();
                      }
                    } else {
                      return const Center(child: Text('Không tìm thấy người dùng.'));
                    }
                  },
                );
              }

              return const LoginPage();
            },
          ),
          '/users/login': (context) => const LoginPage(),
          '/cart': (context) => const CartPage(),
        },
      ),
    );
  }
}
