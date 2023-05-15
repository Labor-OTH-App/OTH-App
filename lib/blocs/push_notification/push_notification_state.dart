import 'package:equatable/equatable.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationState extends Equatable {
  @override
  List<Object> get props => [];
}

class PushNotificationUninitialized extends PushNotificationState {}

class PushNotificationLoading extends PushNotificationState {}

class PushNotificationLoaded extends PushNotificationState {
  PushNotificationLoaded(this.topics);

  final List<PushNotificationTopic> topics;

  @override
  List<Object> get props => [topics];
}

class PushNotificationLoadingError extends PushNotificationState {}
