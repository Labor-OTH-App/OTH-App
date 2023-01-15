import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/screens/calendar/event_detail_screen.dart';

class EventTile extends StatelessWidget {
  final Event event;
  final Color color;
  final bool roundedCorners;
  final List<PendingNotificationRequest> activeNotifications;

  const EventTile({
    Key key,
    this.event,
    this.color,
    this.roundedCorners,
    this.activeNotifications,
  }) : super(key: key);

  double get _listTileHeight => 68;

  @override
  Widget build(BuildContext context) {
    final NewsFeedState state = BlocProvider.of<NewsFeedBloc>(context).state;
    Faculty faculty;

    if (state is NewsFeedLoaded) {
      for (final Faculty f in state.faculties) {
        if (event.categories.contains('Fakultät ${f.identifier}')) {
          faculty = f;
          break;
        }

        if (f.identifier == 'ARC') {
          if (event.categories.contains('Fakultät A')) {
            faculty = f;
            break;
          }
        }
      }
    }

    event.faculty = faculty;
    return InkWell(
      onTap: () async => Navigator.pushNamed(
        context,
        EventDetailScreen.routeName,
        arguments: event,
      ),
      child: Padding(
        padding: const EdgeInsets.only(right: 5),
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(roundedCorners ? 8.0 : 0.0),
              bottomRight: Radius.circular(roundedCorners ? 8.0 : 0.0),
            ),
          ),
          height: _listTileHeight,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Container(
                  width: 5,
                  height: _listTileHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: faculty != null ? faculty.color : Colors.transparent,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 42, right: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.subtitle1,
                      ),
                      Text(
                        getFormattedHourString(context, event),
                        style: Theme.of(context).textTheme.bodyText2.copyWith(
                              color: Theme.of(context).textTheme.caption.color,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              getNotificationIcon()
            ],
          ),
        ),
      ),
    );
  }

  Widget getNotificationIcon() {
    try {
      final List<PendingNotificationRequest> r =
          activeNotifications.where((element) {
        final jsonEvent =
            Map<String, dynamic>.from(jsonDecode(element.payload));
        return (Event.fromJson(jsonEvent['event']).eventId == event.eventId) &&
            Event.fromJson(jsonEvent['event']).startTime == event.startTime;
      }).toList();
      final jsonFirstEvent =
          Map<String, dynamic>.from(jsonDecode(r.first.payload));
      if (r != null &&
          Event.fromJson(jsonFirstEvent['event']).eventId == event.eventId &&
          Event.fromJson(jsonFirstEvent['event']).startTime ==
              event.startTime) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            //borderRadius: BorderRadius.circular(10),
            color: Colors.deepOrange,
          ),
          constraints: const BoxConstraints(
            minWidth: 13,
            minHeight: 13,
          ),
        );
      } else {
        return Container();
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while getting notification icon.', error, stacktrace);
      return Container();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Event>('event', event));
    properties.add(ColorProperty('color', color));
    properties.add(DiagnosticsProperty<bool>('roundedCorners', roundedCorners));
    properties.add(
      IterableProperty<PendingNotificationRequest>(
        'activeNotifications',
        activeNotifications,
      ),
    );
  }
}
