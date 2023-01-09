import 'package:equatable/equatable.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationState extends Equatable {

  const PushNotificationState(this.topics);
  final List<PushNotificationTopic> topics;

  @override
  List<Object> get props => [topics];
}

class PushNotificationUninitialized extends PushNotificationState {
  const PushNotificationUninitialized() : super(const []);
}

class PushNotificationLoading extends PushNotificationState {
  const PushNotificationLoading({List<PushNotificationTopic> topics = const []})
      : super(topics);
}

class PushNotificationLoaded extends PushNotificationState {
  const PushNotificationLoaded(List<PushNotificationTopic> topics)
      : super(topics);
}

class PushNotificationLoadingError extends PushNotificationState {

  const PushNotificationLoadingError(this.message) : super(const []);
  final String message;

  @override
  List<Object> get props => [message];
}
