import 'package:equatable/equatable.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

abstract class PushNotificationState extends Equatable {
  final List<PushNotificationTopic> topics;

  const PushNotificationState(this.topics);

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
  final String message;

  const PushNotificationLoadingError(this.message) : super(const []);

  @override
  List<Object> get props => [message];
}
