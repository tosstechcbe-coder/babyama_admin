import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

/// 🔔 NotificationService
/// Handles all notification types: In-App, Push (FCM), and placeholders for SMS/Email.
class NotificationService {
  static const String _fcmServerKey = "YOUR_FCM_SERVER_KEY_HERE"; // 🔥 Replace with your FCM key

  /// -----------------------------------------------------------
  /// 1️⃣ In-App Notifications (stored in Firestore)
  /// -----------------------------------------------------------
  static Future<void> sendInApp({
    required String toUserId,
    required String title,
    required String message,
    Map<String, dynamic>? meta,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'toUserId': toUserId,
        'title': title,
        'message': message,
        'meta': meta ?? {},
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'type': 'in_app',
      });
    } catch (e) {
      print("❌ Error sending in-app notification: $e");
    }
  }

  /// -----------------------------------------------------------
  /// 2️⃣ Push Notifications (Firebase Cloud Messaging)
  /// -----------------------------------------------------------
  static Future<void> sendPushNotification({
    required String title,
    required String message,
    String? topic, // defaults to 'all'
  }) async {
    final String finalTopic = topic ?? 'all';
    final url = Uri.parse("https://fcm.googleapis.com/fcm/send");

    final body = jsonEncode({
      "to": "/topics/$finalTopic",
      "notification": {
        "title": title,
        "body": message,
        "sound": "default",
      },
      "priority": "high",
      "data": {
        "click_action": "FLUTTER_NOTIFICATION_CLICK",
        "type": "push",
        "timestamp": DateTime.now().millisecondsSinceEpoch,
      },
    });

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "key=$_fcmServerKey",
        },
        body: body,
      );

      if (response.statusCode == 200) {
        print("✅ Push notification sent to topic: $finalTopic");
      } else {
        print("❌ FCM send error: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      print("⚠️ Push notification error: $e");
    }
  }

  /// -----------------------------------------------------------
  /// 3️⃣ SMS Notification (Future-ready)
  /// -----------------------------------------------------------
  static Future<void> sendSMS({
    required String phoneNumber,
    required String message,
  }) async {
    // TODO: integrate with Twilio / MSG91
    print("📱 SMS queued to $phoneNumber: $message");
  }

  /// -----------------------------------------------------------
  /// 4️⃣ Email Notification (Future-ready)
  /// -----------------------------------------------------------
  static Future<void> sendEmail({
    required String toEmail,
    required String subject,
    required String message,
  }) async {
    // TODO: integrate with SendGrid / SMTP
    print("📧 Email queued to $toEmail: $subject");
  }

  /// -----------------------------------------------------------
  /// 5️⃣ Multi-channel helper (for admin use)
  /// -----------------------------------------------------------
  static Future<void> broadcastAll({
    required String title,
    required String message,
  }) async {
    await sendPushNotification(title: title, message: message);
    await FirebaseFirestore.instance.collection('notifications').add({
      'title': title,
      'message': message,
      'type': 'broadcast',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
