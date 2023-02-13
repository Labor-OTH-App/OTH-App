import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// Function to open the given url in the browser
Future<void> launchURL(String url) async {
  if (await canLaunchUrlString(url)) {
    await launchUrlString(url, mode: LaunchMode.externalApplication);
  } else {
    throw Exception('Could not launch $url');
  }
}

String formatTimeOfDay(TimeOfDay time) {
  var timeString = '';
  time.hour < 10 ? timeString += '0${time.hour}' : timeString += '${time.hour}';
  timeString += ':';
  time.minute < 10
      ? timeString += '0${time.minute}'
      : timeString += '${time.minute}';

  return timeString;
}

String getFloorDescription(int floor) {
  String description;

  if (floor < 0) {
    description = 'UG ${floor * (-1)}';
  } else if (floor == 0) {
    description = 'EG';
  } else {
    description = 'OG $floor';
  }

  return description;
}
