import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:oth_app/repositories/push_notification_topics_repository.dart';
import 'package:oth_app/services/push_notification_service.dart';

class PushNotificationBloc
    extends Bloc<PushNotificationEvent, PushNotificationState> {
  PushNotificationBloc() : super(PushNotificationUninitialized()) {
    _pushNotificationService = PushNotificationService();
    _topicsRepository = PushNotificationTopicsRepository.instance;

    on<PushNotificationEvent>(_mapPushNotificationEventToState);

    // Replace handling of general event with handling of concrete events
    /*
    on<InitPushNotification>(_mapInitPushNotificationToState);
    on<UpdateTopic>(_mapUpdateTopicToState);
    on<UpdateAllTopics>(_mapUpdateAllTopicsToState);
    */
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
        await _pushNotificationService.initialize(event.context);
        final topics = await _getSupportedTopics();
        emit(PushNotificationLoaded(List.unmodifiable(topics)));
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

        emit(PushNotificationLoaded(newTopics));
      } else if (event is UpdateAllTopics) {
        final subscriptions = <Future<void>>[];
        for (final topic in event.topics) {
          subscriptions
              .add(_pushNotificationService.updateTopicSubscription(topic));
        }
        await _topicsRepository.setTopics(event.topics);
        await Future.wait(subscriptions);

        emit(PushNotificationLoaded(List.unmodifiable(event.topics)));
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

  // Replace handling of general event with handling of concrete events
  /*
  Future<void> _mapInitPushNotificationToState(
    InitPushNotification event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      await _pushNotificationService.initialize(event.context);
      final topics = await _getSupportedTopics();

      emit(PushNotificationLoaded(topics));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while loading push notification topics',
        error,
        stacktrace,
      );
      emit(PushNotificationLoadingError());
    }
  }

  Future<void> _mapUpdateTopicToState(
    UpdateTopic event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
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

      emit(PushNotificationLoaded(topics));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating a single push notification topic',
        error,
        stacktrace,
      );
      emit(PushNotificationLoadingError());
    }
  }

  Future<void> _mapUpdateAllTopicsToState(
    UpdateAllTopics event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      final subscriptions = <Future<void>>[];
      for (final topic in event.topics) {
        subscriptions
            .add(_pushNotificationService.updateTopicSubscription(topic));
      }
      await _topicsRepository.setTopics(event.topics);
      await Future.wait(subscriptions);

      emit(PushNotificationLoaded(event.topics));
    } on Exception catch (error, stacktrace) {
      AppLogger.e(
        'Error while updating push notification topics',
        error,
        stacktrace,
      );
      emit(PushNotificationLoadingError());
    }
  }
  */

  Future<List<PushNotificationTopic>> _getSupportedTopics() async {
    final storedTopics = await _topicsRepository.getTopics();

    final supportedTopics = PushNotificationTopic.getSupportedTopics()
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
