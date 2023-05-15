import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationEvent extends Equatable {
  const PushNotificationEvent();

  @override
  List<Object> get props => [];
}

class InitPushNotification extends PushNotificationEvent {
  const InitPushNotification(this.context);

  final BuildContext context;

  @override
  List<Object> get props => [context];
}

class UpdateAllTopics extends PushNotificationEvent {
  const UpdateAllTopics(this.topics);

  final List<PushNotificationTopic> topics;

  @override
  List<Object> get props => [topics];
}

class UpdateTopic extends PushNotificationEvent {
  const UpdateTopic(this.topic);

  final PushNotificationTopic topic;

  @override
  List<Object> get props => [topic];
}
