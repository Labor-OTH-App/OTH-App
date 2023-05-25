import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationEvent extends Equatable {
  const PushNotificationEvent();

  @override
  List<Object> get props => [];
}

class InitPushNotification extends PushNotificationEvent {
  const InitPushNotification(this._context);

  final BuildContext _context;

  BuildContext get context => _context;
}

class UpdateAllTopics extends PushNotificationEvent {
  const UpdateAllTopics(this._topics);

  final List<PushNotificationTopic> _topics;

  List<PushNotificationTopic> get topics => _topics;
}

class UpdateTopic extends PushNotificationEvent {
  const UpdateTopic(this._topic);

  final PushNotificationTopic _topic;

  PushNotificationTopic get topic => _topic;
}
