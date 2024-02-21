import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum PushNotificationTopicEnum {
  jobMarket,
  news,

  //Admin-UI-Topics:
  hs,
  ank,
  arc,
  bw,
  ei,
  mb,
  im,
  al,
  bau,
  asg,
}

extension on PushNotificationTopicEnum {
  String toTopicKey() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return 'JOB_MARKET';
      case PushNotificationTopicEnum.news:
        return 'NEWS';
      case PushNotificationTopicEnum.hs:
        return 'HS';
      case PushNotificationTopicEnum.ank:
        return 'ANK';
      case PushNotificationTopicEnum.arc:
        return 'ARC';
      case PushNotificationTopicEnum.bw:
        return 'BW';
      case PushNotificationTopicEnum.ei:
        return 'EI';
      case PushNotificationTopicEnum.mb:
        return 'MB';
      case PushNotificationTopicEnum.im:
        return 'IM';
      case PushNotificationTopicEnum.al:
        return 'AL';
      case PushNotificationTopicEnum.bau:
        return 'BAU';
      case PushNotificationTopicEnum.asg:
        return 'ASG';
    }
    return null;
  }

  String toTopicName() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return 'Jobbörse';
      case PushNotificationTopicEnum.news:
        return 'Neuigkeiten';
      case PushNotificationTopicEnum.hs:
        return 'Hochschulweite Neuigkeiten';
      case PushNotificationTopicEnum.ank:
        return 'ANK';
      case PushNotificationTopicEnum.arc:
        return 'ARC';
      case PushNotificationTopicEnum.bw:
        return 'BW';
      case PushNotificationTopicEnum.ei:
        return 'EI';
      case PushNotificationTopicEnum.mb:
        return 'MB';
      case PushNotificationTopicEnum.im:
        return 'IM';
      case PushNotificationTopicEnum.al:
        return 'AL';
      case PushNotificationTopicEnum.bau:
        return 'BAU';
      case PushNotificationTopicEnum.asg:
        return 'ASG';
    }
    return toTopicKey();
  }

  bool defaultEnabled() {
    switch (this) {
      case PushNotificationTopicEnum.jobMarket:
        return true;
      case PushNotificationTopicEnum.news:
        return true;
      case PushNotificationTopicEnum.hs:
        return true;
      case PushNotificationTopicEnum.ank:
        return false;
      case PushNotificationTopicEnum.arc:
        return false;
      case PushNotificationTopicEnum.bw:
        return false;
      case PushNotificationTopicEnum.ei:
        return false;
      case PushNotificationTopicEnum.mb:
        return false;
      case PushNotificationTopicEnum.im:
        return false;
      case PushNotificationTopicEnum.al:
        return false;
      case PushNotificationTopicEnum.bau:
        return false;
      case PushNotificationTopicEnum.asg:
        return false;
    }
    return true;
  }
}

class PushNotificationTopic extends Equatable {
  const PushNotificationTopic(this.topicEnum, {this.subscribed});

  PushNotificationTopic.forKey(String key, {bool subscribed})
      : this(
          PushNotificationTopicEnum.values
              .firstWhere((element) => element.toTopicKey() == key),
          subscribed: subscribed,
        );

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
        .map(
          (element) => PushNotificationTopic(
            element,
            subscribed: element.defaultEnabled(),
          ),
        )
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
      case PushNotificationTopicEnum.hs:
        return loc.push_notification_topic_hs;
      case PushNotificationTopicEnum.ank:
        return loc.faculty_applied_natural_sciences_and_cultural_studies;
      case PushNotificationTopicEnum.arc:
        return loc.faculty_architecture;
      case PushNotificationTopicEnum.bw:
        return loc.faculty_civil_business_studies;
      case PushNotificationTopicEnum.ei:
        return loc.faculty_civil_electrical_engineering;
      case PushNotificationTopicEnum.mb:
        return loc.faculty_civil_mechanical_engineering;
      case PushNotificationTopicEnum.im:
        return loc.faculty_civil_computer_science;
      case PushNotificationTopicEnum.al:
        return loc.faculty_civil_alumni;
      case PushNotificationTopicEnum.bau:
        return loc.faculty_civil_engineering;
      case PushNotificationTopicEnum.asg:
        return loc.faculty_civil_social_and_health_care;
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
