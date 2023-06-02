import 'dart:convert';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/helpers/timezone_helper.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

FlutterLocalNotificationsPlugin getLocalNotificationsPlugin() =>
    flutterLocalNotificationsPlugin;

AndroidNotificationDetails androidPlatformChannelSpecifics =
    const AndroidNotificationDetails(
  'oth_app_channel_id',
  'oth_app',
  channelDescription: 'OTH-App local notification for events',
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
  AppLocalizations loc,
) async {
  final exerciseOrLectureText = ttOcc.exercise
      ? loc.timetable_occurrence_title_exercise
      : loc.timetable_occurrence_title_lecture;
  final notificationBody = '$exerciseOrLectureText '
      '${loc.timetable_add_subject_dialog_reminder_notes}.';

  await flutterLocalNotificationsPlugin.zonedSchedule(
    ttOcc.id.hashCode,
    subject.name,
    notificationBody,
    toTZDateTime(ttOcc.startTime.subtract(const Duration(minutes: 15))),
    platformChannelSpecifics,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    payload: jsonEncode(
      TimetableOccurrenceScreenArguments(
        subject: subject,
        timetableOccurrence: ttOcc,
      ).toMap(),
    ),
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.dateAndTime,
  );
}
