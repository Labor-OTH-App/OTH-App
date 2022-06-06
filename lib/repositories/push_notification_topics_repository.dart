import 'package:oth_app/data/push_notification_topics_store.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

class PushNotificationTopicsRepository {
  static final instance = PushNotificationTopicsRepository._();

  PushNotificationTopicsStore _store;

  PushNotificationTopicsRepository._() {
    _store = PushNotificationTopicsStore.instance;
  }

  Future<void> setTopic(PushNotificationTopic topic) {
    return _store.update(topic);
  }

  Future<void> setTopics(List<PushNotificationTopic> topics) {
    return _store.updateAll(topics);
  }

  Future<PushNotificationTopic> getTopic(String key) {
    return _store.getByKey(key);
  }

  Future<List<PushNotificationTopic>> getTopics() {
    return _store.getAll();
  }

  Future<void> removeTopic(PushNotificationTopic topic) {
    return _store.delete(topic);
  }
}
