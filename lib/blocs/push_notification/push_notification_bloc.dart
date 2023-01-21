import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:oth_app/repositories/push_notification_topics_repository.dart';
import 'package:oth_app/services/push_notification_service.dart';

class PushNotificationBloc
    extends Bloc<PushNotificationEvent, PushNotificationState> {
  PushNotificationService _pushNotificationService;
  PushNotificationTopicsRepository _topicsRepository;

  PushNotificationBloc() {
    _pushNotificationService = PushNotificationService();
    _topicsRepository = PushNotificationTopicsRepository.instance;
  }

  @override
  PushNotificationState get initialState =>
      const PushNotificationUninitialized();

  @override
  Stream<PushNotificationState> mapEventToState(
    PushNotificationEvent event,
  ) async* {
    try {
      yield PushNotificationLoading(topics: state.topics);
      if (event is InitPushNotification) {
        await _pushNotificationService.initialize(event.context);
        final topics = await _getSupportedTopics();
        yield PushNotificationLoaded(List.unmodifiable(topics));
      } else if (event is UpdateTopic) {
        await _pushNotificationService.updateTopicSubscription(event.topic);
        await _topicsRepository.setTopic(event.topic);

        //final topics = [event.topic]
        //  ..addAll(state.topics.where((t) => t != event.topic));

        final newTopics = List.from(state.topics);
        final idx = newTopics.indexOf(event.topic);
        if (idx == -1) {
          newTopics.add(event.topic);
        } else {
          newTopics[idx] = event.topic;
        }

        yield PushNotificationLoaded(List.unmodifiable(newTopics));
      } else if (event is UpdateAllTopics) {
        final List<Future<void>> subscriptions = [];
        for (final topic in event.topics) {
          subscriptions
              .add(_pushNotificationService.updateTopicSubscription(topic));
        }
        await _topicsRepository.setTopics(event.topics);
        await Future.wait(subscriptions);

        yield PushNotificationLoaded(List.unmodifiable(event.topics));
      } else {
        throw Exception('Event not supported $event');
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error occured while processing event $event',
        error,
        stacktrace,
      );
      yield PushNotificationLoadingError(error.toString());
    }
  }

  Future<List<PushNotificationTopic>> _getSupportedTopics() async {
    final storedTopics = await _topicsRepository.getTopics();

    final List<PushNotificationTopic> supportedTopics = PushNotificationTopic
            .getSupportedTopics()
        .map((t) => storedTopics.firstWhere((st) => st == t, orElse: () => t))
        .toList();

    final updatingSupported = Future.wait(
      supportedTopics
          .map((t) => _pushNotificationService.updateTopicSubscription(t)),
    );

    final unsupportedTopics = storedTopics.where(
      (st) => !PushNotificationTopic.getSupportedTopics().contains(st),
    );

    await Future.wait(
      unsupportedTopics
          .map((t) => _pushNotificationService.unsubscribeFromTopic(t.key)),
    );
    await updatingSupported;

    return supportedTopics;
  }
}
