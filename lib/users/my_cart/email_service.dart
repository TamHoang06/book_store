import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../../entity/cart_item.dart';

class EmailService {
  static const String senderEmail = 'thanhtamhoang1102@gmail.com';
  static const String senderPassword = 'tmig yisz bxgz pzxx';

  static Future<bool> sendPaymentConfirmationEmail({
    required String recipientEmail,
    required double totalPrice,
    required List<CartItem> cartItems,
  }) async {
    final smtpServer = gmail(senderEmail, senderPassword);

    final message = Message()
      ..from = Address(senderEmail, 'Thanh toán thành công')
      ..recipients.add(recipientEmail)
      ..subject = 'Xác nhận thanh toán thành công'
      ..text = '''
Chào bạn,

Cảm ơn bạn đã thanh toán đơn hàng. Đây là thông tin đơn hàng của bạn:

Tổng tiền: ${totalPrice.toStringAsFixed(0)}\$

Danh sách sách đã mua:
${cartItems.map((item) => '${item.bookName} - ${item.price.toStringAsFixed(0)}\$').join('\n')}

Cảm ơn bạn đã mua sắm tại chúng tôi!

HTT Book Store
''';

    try {
      final sendReport = await send(message, smtpServer);
      return sendReport != null;
    } catch (e) {
      print('Error sending email: $e');
      return false;
    }
  }
}
