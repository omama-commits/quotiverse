import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static GlobalKey<ScaffoldMessengerState>? messengerKey;

  static Future<void> initialize(GlobalKey<ScaffoldMessengerState> key) async {
    messengerKey = key;
    
    // Request permission for iOS/Android 13+
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      if (message.notification != null && messengerKey != null) {
        messengerKey!.currentState?.showSnackBar(
          SnackBar(
            content: Text('${message.notification?.title}: ${message.notification?.body}'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.deepPurple,
          ),
        );
      }
    });

    // Background/Terminated state handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  @pragma('vm:entry-point')
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    debugPrint("Handling a background message: ${message.messageId}");
  }
}
