import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/repositories/push_notification_topics_repository.dart';
import 'package:oth_app/services/push_notification_service.dart';
import 'package:provider/provider.dart';

class PushNotificationBloc
    extends Bloc<PushNotificationEvent, PushNotificationState> {
  PushNotificationBloc() : super(PushNotificationUninitialized()) {
    _pushNotificationService = PushNotificationService();
    _topicsRepository = PushNotificationTopicsRepository.instance;

    on<PushNotificationEvent>(_mapPushNotificationEventToState);
  }

  PushNotificationService _pushNotificationService;
  PushNotificationTopicsRepository _topicsRepository;

  Future<void> _mapPushNotificationEventToState(
    PushNotificationEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    try {
      emit(PushNotificationLoading());
      if (event is InitPushNotification) {
        final selectedFaculty =
            Provider.of<Config>(event.context, listen: false).selectedFaculty;
        await _pushNotificationService.initialize(event.context);
        final topics = await _getSupportedTopics(selectedFaculty);
        await _topicsRepository.setTopics(topics); // Save new topic settings
        emit(
          PushNotificationLoaded(
            List.unmodifiable(topics.sorted((a, b) => a.key.compareTo(b.key))),
          ),
        );
      } else if (event is UpdateTopic) {
        await _pushNotificationService.updateTopicSubscription(event.topic);
        await _topicsRepository.setTopic(event.topic);

        final topics = await _topicsRepository.getTopics();
        final newTopics = [...topics.where((t) => t != event.topic)];
        final idx = newTopics.indexOf(event.topic);
        if (idx == -1) {
          newTopics.add(event.topic);
        } else {
          newTopics[idx] = event.topic;
        }

        emit(
          PushNotificationLoaded(
            newTopics.sorted((a, b) => a.key.compareTo(b.key)),
          ),
        );
      } else if (event is UpdateAllTopics) {
        final subscriptions = <Future<void>>[];
        for (final topic in event.topics) {
          subscriptions
              .add(_pushNotificationService.updateTopicSubscription(topic));
        }
        await _topicsRepository.setTopics(event.topics);
        await Future.wait(subscriptions);
        final topics = await _topicsRepository.getTopics();

        emit(
          PushNotificationLoaded(
            List.unmodifiable(topics.sorted((a, b) => a.key.compareTo(b.key))),
          ),
        );
      } else {
        throw Exception('Event not supported $event');
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error occured while processing event $event',
        error,
        stacktrace,
      );
      emit(PushNotificationLoadingError());
    }
  }

  Future<List<PushNotificationTopic>> _getSupportedTopics(
    String selectedFaculty,
  ) async {
    //Load the stored notification settings
    final storedTopics = await _topicsRepository.getTopics();

    //Use default settings for topics without stored settings
    final supportedTopicsRaw = PushNotificationTopic.getSupportedTopics();
    final facultyIdx = supportedTopicsRaw
        .indexWhere((element) => element.key == selectedFaculty);
    if (facultyIdx != -1) {
      supportedTopicsRaw[facultyIdx] =
          PushNotificationTopic.forKey(selectedFaculty, subscribed: true);
    }

    //Then load the settings and discard unnecessary defaults
    final supportedTopics = supportedTopicsRaw
        .map((t) => storedTopics.firstWhere((st) => st == t, orElse: () => t))
        .toList();

    //Send loaded settings to firebase
    final updatingSupported = Future.wait(
      supportedTopics
          .map((t) => _pushNotificationService.updateTopicSubscription(t)),
    );

    //Find topic settings that are no longer supported
    final unsupportedTopics = storedTopics.where(
      (st) => !PushNotificationTopic.getSupportedTopics().contains(st),
    );

    //Remove the unsupported topics
    await Future.wait(
      unsupportedTopics
          .map((t) => _pushNotificationService.unsubscribeFromTopic(t.key)),
    );
    await updatingSupported;

    return supportedTopics;
  }
}
