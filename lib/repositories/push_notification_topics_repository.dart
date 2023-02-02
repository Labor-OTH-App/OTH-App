import 'package:oth_app/data/push_notification_topics_store.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

class PushNotificationTopicsRepository {
  PushNotificationTopicsRepository._() {
    _store = PushNotificationTopicsStore.instance;
  }

  static final instance = PushNotificationTopicsRepository._();

  PushNotificationTopicsStore _store;

  Future<void> setTopic(PushNotificationTopic topic) => _store.update(topic);

  Future<void> setTopics(List<PushNotificationTopic> topics) =>
      _store.updateAll(topics);

  Future<PushNotificationTopic> getTopic(String key) => _store.getByKey(key);

  Future<List<PushNotificationTopic>> getTopics() => _store.getAll();

  Future<void> removeTopic(PushNotificationTopic topic) => _store.delete(topic);
}
