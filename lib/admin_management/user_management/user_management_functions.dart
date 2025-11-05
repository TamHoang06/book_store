import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

List<String> roles = ['User', 'Admin'];

Future<void> addUser(BuildContext context, Function updateState) async {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController imgUrlController = TextEditingController();
  String role = roles[0]; // Mặc định là User

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New User'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  TextField(
                    controller: imgUrlController,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: roles.map((roleItem) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            role = roleItem; // Cập nhật vai trò khi bấm
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: role == roleItem ? Colors.blue : Colors.transparent, // Tô màu khi chọn
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: role == roleItem ? Colors.blue : Colors.grey, // Thêm đường viền
                            ),
                          ),
                          child: Text(
                            roleItem,
                            style: TextStyle(
                              color: role == roleItem ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  FirebaseFirestore.instance.collection('users').add({
                    'name': nameController.text,
                    'email': emailController.text,
                    'password': passwordController.text,
                    'role': role,
                    'img': imgUrlController.text,
                  }).then((value) {
                    updateState(); // Làm mới dữ liệu
                    Navigator.of(context).pop();
                  });
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> updateUser(BuildContext context, String userId, Map<String, dynamic> userData, Function updateState) async {
  TextEditingController nameController = TextEditingController(text: userData['name']);
  TextEditingController emailController = TextEditingController(text: userData['email']);
  TextEditingController passwordController = TextEditingController(text: userData['password']);
  TextEditingController imgUrlController = TextEditingController(text: userData['img']);
  String role = userData['role'] ?? roles[0];

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Edit User'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  TextField(
                    controller: imgUrlController,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: roles.map((roleItem) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            role = roleItem; // Cập nhật vai trò khi bấm
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            color: role == roleItem ? Colors.blue : Colors.transparent, // Tô màu khi chọn
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: role == roleItem ? Colors.blue : Colors.grey, // Thêm đường viền
                            ),
                          ),
                          child: Text(
                            roleItem,
                            style: TextStyle(
                              color: role == roleItem ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  FirebaseFirestore.instance.collection('users').doc(userId).update({
                    'name': nameController.text,
                    'email': emailController.text,
                    'password': passwordController.text,
                    'role': role,
                    'img': imgUrlController.text,
                  }).then((value) {
                    updateState(); // Làm mới dữ liệu
                    Navigator.of(context).pop();
                  });
                },
                child: const Text('Update'),
              ),
            ],
          );
        },
      );
    },
  );
}

Future<void> deleteUser(BuildContext context, String userId, Function updateState) async {
  bool confirmDelete = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this user?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      );
    },
  ) ?? false;

  if (confirmDelete) {
    FirebaseFirestore.instance.collection('users').doc(userId).delete().then((value) {
      updateState();
    });
  }
}
