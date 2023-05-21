import 'package:equatable/equatable.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationState extends Equatable {
  @override
  List<Object> get props => [];
}

class PushNotificationUninitialized extends PushNotificationState {}

class PushNotificationLoading extends PushNotificationState {}

class PushNotificationLoaded extends PushNotificationState {
  PushNotificationLoaded(this._topics);

  final List<PushNotificationTopic> _topics;

  List<PushNotificationTopic> get topics => _topics;
}

class PushNotificationLoadingError extends PushNotificationState {}
