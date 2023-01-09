import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationEvent extends Equatable {
  const PushNotificationEvent();
}

class InitPushNotification extends PushNotificationEvent {
  final BuildContext context;

  const InitPushNotification(this.context);
}

class UpdateAllTopics extends PushNotificationEvent {
  final List<PushNotificationTopic> topics;

  const UpdateAllTopics(this.topics);

  @override
  List<Object> get props => [topics];
}

class UpdateTopic extends PushNotificationEvent {
  final PushNotificationTopic topic;

  const UpdateTopic(this.topic);

  @override
  List<Object> get props => [topic];
}
