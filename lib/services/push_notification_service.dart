import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

class PushNotificationService {
  static PushNotificationService _instance;

  factory PushNotificationService() {
    _instance ??= PushNotificationService._();
    return _instance;
  }

  PushNotificationService._();

  /// Initializes push notifications. This method needs to be called before
  /// any other method in this service can be used.
  Future<void> initialize(BuildContext context) async {
    print("initializing firebase app ...");
    var fcm = FirebaseMessaging.instance;
    if (Platform.isIOS) {
      var settings = await fcm.requestPermission();
      print("permissions requested: ${settings.authorizationStatus}");
    }
    var token = await fcm.getToken();
    print("my token: $token");
    FirebaseMessaging.onMessage.listen((message) {
      print("onMessage: $message");
      RemoteNotification notification = message.notification;
      print(
          "notification: title=${notification.title};body=${notification.body}");
      print("data: ${message.data}");
    });
    FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);

    FirebaseMessaging.onMessageOpenedApp
        .listen((message) => _handleMessage(context, message));
  }

  /// Subscribes to or unsubscribes from this `topic` according to
  /// its `subscribed` value.
  Future<void> updateTopicSubscription(PushNotificationTopic topic) {
    return topic.subscribed
        ? subscribeToTopic(topic.key)
        : unsubscribeFromTopic(topic.key);
  }

  /// Subscribes to the topic with the given name.
  Future<void> subscribeToTopic(String topic) {
    print("Subscribing to topic $topic");
    return FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  /// Unsubscribes from the topic with the given name.
  Future<void> unsubscribeFromTopic(String topic) {
    print("Unsubscribing from topic $topic");
    return FirebaseMessaging.instance.unsubscribeFromTopic(topic);
  }

  void _handleMessage(BuildContext context, RemoteMessage message) {
    String route = message.data["route"];
    Navigator.pushNamed(context, route);
  }
}

Future<void> onBackgroundMessage(RemoteMessage message) async {
  print("onBackgroundMessage: $message");
  RemoteNotification notification = message.notification;
  print("notification: title=${notification.title};body=${notification.body}");
  print("data: ${message.data}");
}
