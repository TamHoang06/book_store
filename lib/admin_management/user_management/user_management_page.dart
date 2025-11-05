import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../book_management/book_management_page.dart';
import '/auth/login.dart';
import 'user_management_functions.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({Key? key}) : super(key: key);

  @override
  _UserManagementPageState createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  late Future<List<DocumentSnapshot>> _usersData;
  TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _usersData = _fetchUsersData();
  }

  Future<List<DocumentSnapshot>> _fetchUsersData() async {
    try {
      QuerySnapshot snapshot;
      if (_searchQuery.isEmpty) {
        snapshot = await FirebaseFirestore.instance.collection('users').get();
      } else {
        snapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isGreaterThanOrEqualTo: _searchQuery)
            .where('email', isLessThanOrEqualTo: '$_searchQuery\uf8ff')
            .get();
      }
      return snapshot.docs;
    } catch (e) {
      debugPrint('Error fetching users data: $e');
    }
    return [];
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: const Text('Quản lý sách'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BookManagementPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.group),
            title: const Text('Quản lý người dùng'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Đăng xuất'),
            onTap: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isLoggedIn', false);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                    (Route<dynamic> route) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm người dùng...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.black),
          ),
          style: const TextStyle(color: Colors.black),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.trim();
              _usersData = _fetchUsersData(); // Re-fetch data when search query changes
            });
          },
        )
            : const Text('Quản lí người dùng'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();  // Clear the search field when closing
                }
              });
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _usersData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error fetching data: ${snapshot.error}'));
          }

          final usersData = snapshot.data;

          if (usersData == null || usersData.isEmpty) {
            return const Center(child: Text('No user data found.'));
          }

          return ListView.builder(
            itemCount: usersData.length,
            itemBuilder: (context, index) {
              final userData = usersData[index].data() as Map<String, dynamic>;
              final userId = snapshot.data![index].id;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 2.0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thông tin tài khoản:',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Text('Name: ${userData['name'] ?? 'N/A'}'),
                        Text('Email: ${userData['email'] ?? 'N/A'}'),
                        Text('Role: ${userData['role'] ?? 'User'}'),
                        Text('Password: ${userData['password'] ?? 'N/A'}'),
                        if (userData['img'] != null && userData['img'].isNotEmpty)
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: NetworkImage(userData['img']),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                updateUser(context, userId, userData, _reloadData);
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                deleteUser(context, userId, _reloadData);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          addUser(context, _reloadData);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _reloadData() {
    setState(() {
      _usersData = _fetchUsersData();
    });
  }
}
