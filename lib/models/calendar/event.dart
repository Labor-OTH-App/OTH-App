import 'package:oth_app/models/calendar/organizer.dart';
import 'package:oth_app/models/meta/faculty.dart';

class Event {
  String eventId;
  String eventType;
  List<String> categories;
  String name;
  DateTime startTime;
  DateTime endTime;
  bool isAllDay;
  String location;
  Organizer organizer;
  String description;
  String masterId;
  bool isNotificationSet;
  Faculty faculty;

  Event(this.eventId, this.eventType, this.categories, this.name,
      this.startTime, this.endTime, this.isAllDay, this.location,
      this.organizer,
      this.description, this.isNotificationSet, {this.masterId = 'noMaster'});

  Event.fromJson(Map<String, dynamic> data) {
    this.eventId = data['eventId'];
    this.eventType = data['eventType'];
    // default category : 'Sonstiges'
    this.categories = (List.from(data['categories']) == null || List
        .from(data['categories'])
        .length == 0) ? ['Sonstiges']
    : List.from(data['categories']);
    this.name = _checkNullOrEmpty(data['name']) ? 'kein Name festgelegt' : data['name'];
    this.startTime = DateTime.parse(data['startTime']);
    this.endTime = DateTime.parse(data['endTime']);
    this.isAllDay = data['isAllDay'].toString().toLowerCase() == 'true';
    this.location = _checkNullOrEmpty(data['location']) ? 'keine Ortsangabe' : data['location'];
    this.organizer = data['organizer'] != null ? Organizer.fromJson(data['organizer']) : Organizer.fallback();
    this.description = _checkNullOrEmpty(data['description']) ? 'keine Beschreibung' : data['description'];
    this.masterId = data['masterId'] ?? 'noMaster';
  }

  String toJsonString() {
    String jsonCategories = '';
    this.categories.forEach((category) => jsonCategories += '\"$category\",');

    String jsonDescription = '';
    this.description.split('\n').forEach((string) =>
    jsonDescription += string.replaceAll('"', '\\"').trim());
    return '{"eventId" : "$eventId", "eventType" : "$eventType", '
        '"categories" : [${jsonCategories.substring(
        0, jsonCategories.length - 1)}], '
        '"name" : "$name", "startTime" : "$startTime", "endTime" : "$endTime", "isAllDay" : "$isAllDay", '
        '"location" : "$location", "organizer" : ${organizer.toJsonString()}, '
        '"description" : "$jsonDescription", "masterId" : "$masterId"}';
  }

  @override
  String toString() {
    return 'Event{eventId: $eventId, masterId: $masterId, eventType: $eventType, categories: $categories, name: $name, startTime: $startTime, endTime: $endTime, isAllDay: $isAllDay, location: $location, organizer: ${organizer
        .toString()}, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['eventId'] = eventId;
    map['eventType'] = eventType;
    map['categories'] = categories;
    map['name'] = name;
    map['startTime'] = startTime.toIso8601String();
    map['endTime'] = endTime.toIso8601String();
    map['isAllDay'] = isAllDay;
    map['location'] = location;
    map['organizer'] = organizer.toMap();
    map['description'] = description;
    map['isNotificationSet'] = isNotificationSet;
    map['masterId'] = masterId;
    return map;
  }

  bool _checkNullOrEmpty(String value) {
    return value == null || value == '';
  }
}