import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/models/timetable/timetable_occurrence_screen_arguments.dart';


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

var androidPlatformChannelSpecifics = AndroidNotificationDetails(
    'oth_app_channel_id',
    'oth_app',
    'OTH-App lokale Benachrichtigungen bei Events',
    importance: Importance.Max,
    priority: Priority.High,
    ticker: 'ticker',
    icon: 'notification_icon');
var iOSPlatformChannelSpecifics = IOSNotificationDetails();
var platformChannelSpecifics = NotificationDetails(
    androidPlatformChannelSpecifics, iOSPlatformChannelSpecifics);


Future<void> scheduleTimetableOccurrenceNotification(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin, Subject subject, TimetableOccurrence ttOcc) async {
  return await flutterLocalNotificationsPlugin.schedule(
      ttOcc.id.hashCode,
      subject.name,
      (ttOcc.exercise ? "Übung" : "Vorlesung") + " beginnt in 15 Minuten.",
      ttOcc.startTime.subtract(Duration(minutes: 15)),
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      payload: jsonEncode(TimetableOccurrenceScreenArguments(subject, ttOcc).toMap()));
}