import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:geolocator/geolocator.dart';
import '../../myhomepage.dart';
import '../admin_management/book_management/book_management_page.dart';

Future<void> signInWithGoogle(BuildContext context) async {
  try {
    final GoogleSignIn googleSignIn = GoogleSignIn();

    await googleSignIn.signOut();

    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      return;
    }

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
    final user = userCredential.user;

    if (user != null) {
      final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final userDoc = await userDocRef.get();

      String avatarUrl = googleUser.photoUrl ?? '';

      if (!userDoc.exists) {
        await userDocRef.set({
          'email': user.email ?? '',
          'img': avatarUrl,
          'name': user.displayName ?? '',
          'password': '',
          'role': 'User',
        });
      } else {
        await userDocRef.update({
          'img': avatarUrl,
        });
      }

      await sendLoginNotification(user, context);

      final role = userDoc.exists ? userDoc['role'] : 'User';

      if (role == 'Admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BookManagementPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MyHomePage()),
        );
      }
    }
  } catch (e) {
    print('Lỗi khi đăng nhập bằng Google: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Lỗi khi đăng nhập bằng Google: $e')),
    );
  }
}

Future<bool> checkLocationPermission() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return false;

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) return false;
  }

  if (permission == LocationPermission.deniedForever) {
    return false;
  }

  return true;
}

Future<void> sendLoginNotification(User user, BuildContext context) async {
  try {
    final deviceInfo = DeviceInfoPlugin();
    String deviceDetails = "Không thể lấy thông tin thiết bị.";
    String locationDetails = "Không thể lấy vị trí địa lý.";

    if (Theme.of(context).platform == TargetPlatform.android) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceDetails = "Thiết bị Android: ${androidInfo.model} (${androidInfo.brand})\n"
          "Phiên bản: ${androidInfo.version.release}";
    } else if (Theme.of(context).platform == TargetPlatform.iOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceDetails = "Thiết bị iOS: ${iosInfo.name} (${iosInfo.systemName})\n"
          "Phiên bản: ${iosInfo.systemVersion}";
    }

    if (await checkLocationPermission()) {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      locationDetails = "Vị trí: ${position.latitude}, ${position.longitude}";
    } else {
      locationDetails = "Không thể lấy vị trí: Quyền truy cập vị trí bị từ chối.";
    }

    final smtpServer = gmail('thanhtamhoang1102@gmail.com', 'tmig yisz bxgz pzxx');

    final message = Message()
      ..from = Address('thanhtamhoang1102@gmail.com', 'HTT Book Store')
      ..recipients.add(user.email ?? '')
      ..subject = 'Đăng nhập thành công từ thiết bị mới'
      ..text = 'Xin chào ${user.displayName},\n\n'
          'Tài khoản của bạn vừa đăng nhập thành công từ một thiết bị mới.\n\n'
          'Thông tin thiết bị:\n$deviceDetails\n\n'
          'Thông tin vị trí:\n$locationDetails\n\n'
          'Nếu bạn không thực hiện hành động này, vui lòng thay đổi mật khẩu ngay lập tức.\n\n'
          'Trân trọng,\nHTT Book Store';

    await send(message, smtpServer);
    print("Thông báo đăng nhập đã được gửi qua email.");
  } catch (e) {
    print("Lỗi khi gửi thông báo qua email: $e");
  }
}
