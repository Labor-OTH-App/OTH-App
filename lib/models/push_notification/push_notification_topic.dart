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
    }
    return null;
  }

  String toTopicName() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return 'Jobbörse';
      case PushNotificationTopicEnum.news:
        return 'Neuigkeiten';
    }
    return null;
  }
}

class PushNotificationTopic extends Equatable {
  const PushNotificationTopic(this.topicEnum, {this.subscribed});

  PushNotificationTopic.fromJson(Map<String, dynamic> props)
      : this(
          PushNotificationTopicEnum.values
              .firstWhere((element) => element.toTopicKey() == props['key']),
          subscribed: props['subscribed'],
        );

  PushNotificationTopic.from(PushNotificationTopic topic, {bool subscribed})
      : this(topic.topicEnum, subscribed: subscribed);
  static List<PushNotificationTopic> getSupportedTopics() {
    return PushNotificationTopicEnum.values
        .map((element) => PushNotificationTopic(element, subscribed: true))
        .toList();
  }

  static String getLocalizedTopic(
    BuildContext context,
    PushNotificationTopicEnum topic,
  ) {
    final loc = AppLocalizations.of(context);

    switch (topic) {
      case PushNotificationTopicEnum.jobMarket:
        return loc.push_notification_topic_job_market;
      case PushNotificationTopicEnum.news:
        return loc.push_notification_topic_news;
    }

    return topic.toTopicName();
  }

  final PushNotificationTopicEnum topicEnum;
  final bool subscribed;

  String get key => topicEnum.toTopicKey();

  String get name => topicEnum.toTopicName();

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'subscribed': subscribed,
      };

  @override
  List<Object> get props => [key];
}
