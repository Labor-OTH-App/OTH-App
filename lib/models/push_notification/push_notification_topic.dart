import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PushNotificationTopic extends Equatable {
  static List<PushNotificationTopic> getSupportedTopics() {
    return const [
      PushNotificationTopic('JOB_MARKET', 'Jobbörse', subscribed: true),
      PushNotificationTopic('NEWS', 'Neuigkeiten', subscribed: true),
    ];
  }

  static String getLocalizedTopicByKey(BuildContext context, String topic) {
    AppLocalizations loc = AppLocalizations.of(context);

    switch (topic) {
      case 'JOB_MARKET':
        return loc.push_notification_topic_job_market;
      case 'NEWS':
        return loc.push_notification_topic_news;
      default:
        return topic;
    }
  }

  final String key;
  final String name;
  final bool subscribed;

  const PushNotificationTopic(this.key, this.name, {this.subscribed});

  PushNotificationTopic.from(PushNotificationTopic topic, {bool subscribed})
      : this(topic.key, topic.name, subscribed: subscribed);

  PushNotificationTopic.fromJson(Map<String, dynamic> props)
      : this(props['key'], props['name'], subscribed: props['subscribed']);

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'subscribed': subscribed,
      };

  @override
  List<Object> get props => [key];
}
