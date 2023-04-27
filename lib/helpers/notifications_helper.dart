import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/helpers/timezone_helper.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

AndroidNotificationDetails androidPlatformChannelSpecifics =
    const AndroidNotificationDetails(
  'oth_app_channel_id',
  'oth_app',
  channelDescription: 'OTH-App lokale Benachrichtigungen bei Events',
  importance: Importance.max,
  priority: Priority.high,
  ticker: 'ticker',
  icon: 'notification_icon',
);
DarwinNotificationDetails iOSPlatformChannelSpecifics =
    const DarwinNotificationDetails();
NotificationDetails platformChannelSpecifics = NotificationDetails(
  android: androidPlatformChannelSpecifics,
  iOS: iOSPlatformChannelSpecifics,
);

Future<void> scheduleTimetableOccurrenceNotification(
  Subject subject,
  TimetableOccurrence ttOcc,
) async {
  await flutterLocalNotificationsPlugin.zonedSchedule(
    ttOcc.id.hashCode,
    subject.name,
    '${ttOcc.exercise ? 'Übung' : 'Vorlesung'} beginnt in 15 Minuten.',
    toTZDateTime(ttOcc.startTime.subtract(const Duration(minutes: 15))),
    platformChannelSpecifics,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    payload: jsonEncode(
      TimetableOccurrenceScreenArguments(subject, ttOcc).toMap(),
    ),
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}
