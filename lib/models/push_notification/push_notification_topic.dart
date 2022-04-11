import 'package:equatable/equatable.dart';

class PushNotificationTopic extends Equatable {
  static const supportedTopics = [
    PushNotificationTopic("JOB_MARKET", "Jobbörse", true),
    PushNotificationTopic("NEWS", "Neuigkeiten", true),
  ];

  final String key;
  final String name;
  final bool subscribed;

  const PushNotificationTopic(this.key, this.name, this.subscribed);

  PushNotificationTopic.from(PushNotificationTopic topic, {bool subscribed})
      : this(topic.key, topic.name, subscribed);

  PushNotificationTopic.fromJson(Map<String, dynamic> props)
      : this(props["key"], props["name"], props["subscribed"]);

  Map<String, dynamic> toMap() => {
        "key": key,
        "name": name,
        "subscribed": subscribed,
      };

  @override
  List<Object> get props => [key];
}
