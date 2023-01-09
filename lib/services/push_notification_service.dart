import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:oth_app/providers/push_notification_route_arguments_provider.dart';

class PushNotificationService {
  static PushNotificationService _instance;

  final PushNotificationRouteArgumentsProvider _argumentsProvider =
      PushNotificationRouteArgumentsProvider();

  factory PushNotificationService() {
    _instance ??= PushNotificationService._();
    return _instance;
  }

  PushNotificationService._();

  /// Initializes push notifications. This method needs to be called before
  /// any other method in this service can be used.
  Future<void> initialize(BuildContext context) async {
    var fcm = FirebaseMessaging.instance;
    if (Platform.isIOS) {
      var settings = await fcm.requestPermission();
      AppLogger.d('permissions requested: ${settings.authorizationStatus}');
      // ignore: use_build_context_synchronously
      _checkInitialMessage(context);
    }
    var token = await fcm.getToken();
    AppLogger.d('My FCM Token:\n$token');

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
    return FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  /// Unsubscribes from the topic with the given name.
  Future<void> unsubscribeFromTopic(String topic) {
    return FirebaseMessaging.instance.unsubscribeFromTopic(topic);
  }

  Future<void> _checkInitialMessage(BuildContext context) async {
    var msg = await FirebaseMessaging.instance.getInitialMessage();
    if (msg != null) {
      // ignore: use_build_context_synchronously
      _handleMessage(context, msg);
    }
  }

  void _handleMessage(BuildContext context, RemoteMessage message) {
    String completeRoute = message.data['route'];
    if (completeRoute != null) {
      var routes = completeRoute.split('/');
      for (String route in routes) {
        var arguments =
            _argumentsProvider.getRouteArguments('/$route', message.data);
        Navigator.pushNamed(context, '/$route', arguments: arguments);
      }
    }
  }
}
