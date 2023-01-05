import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum PushNotificationTopicEnum { jobMarket, news }

extension on PushNotificationTopicEnum {
  String toTopicKey() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return 'JOB_MARKET';
      case PushNotificationTopicEnum.news:
        return 'NEWS';
      default:
        return null;
    }
  }

  String toTopicName() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return 'Jobbörse';
      case PushNotificationTopicEnum.news:
        return 'Neuigkeiten';
      default:
        return null;
    }
  }
}

class PushNotificationTopic extends Equatable {
  static List<PushNotificationTopic> getSupportedTopics() {
    return PushNotificationTopicEnum.values.map((element) {
      return PushNotificationTopic(element, true);
    }).toList();
  }

  static String getLocalizedTopic(
      BuildContext context, PushNotificationTopicEnum topic) {
    AppLocalizations loc = AppLocalizations.of(context);

    switch (topic) {
      case PushNotificationTopicEnum.jobMarket:
        return loc.push_notification_topic_job_market;
      case PushNotificationTopicEnum.news:
        return loc.push_notification_topic_news;
      default:
        return topic.toTopicName();
    }
  }

  final PushNotificationTopicEnum topicEnum;
  final bool subscribed;

  get key {
    return topicEnum.toTopicKey();
  }

  get name {
    return topicEnum.toTopicName();
  }

  const PushNotificationTopic(this.topicEnum, this.subscribed);

  PushNotificationTopic.from(PushNotificationTopic topic, {bool subscribed})
      : this(topic.topicEnum, subscribed);

  PushNotificationTopic.fromJson(Map<String, dynamic> props)
      : this(
            PushNotificationTopicEnum.values
                .firstWhere((element) => element.toTopicKey() == props['key']),
            props['subscribed']);

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'subscribed': subscribed,
      };

  @override
  List<Object> get props => [key];
}
