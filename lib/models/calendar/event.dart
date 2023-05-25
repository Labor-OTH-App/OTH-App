import 'package:oth_app/models/calendar/organizer.dart';
import 'package:oth_app/models/meta/faculty.dart';

class Event {
  Event({
    this.eventId,
    this.eventType,
    this.categories,
    this.name,
    this.startTime,
    this.endTime,
    this.location,
    this.organizer,
    this.description,
    this.isAllDay,
    this.isNotificationSet,
    this.faculty,
    this.masterId = 'noMaster',
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    // define function here because a factory cant access member functions
    bool checkNullOrEmpty(String value) => value == null || value == '';

    return Event(
      eventId: json['eventId'],
      eventType: json['eventType'],
      // default category : 'Sonstiges'
      categories: (List.from(json['categories']) == null ||
              List.from(json['categories']).isEmpty)
          ? ['Sonstiges']
          : List.from(json['categories']),
      name: checkNullOrEmpty(json['name'])
          ? 'kein Name festgelegt'
          : json['name'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      isAllDay: json['isAllDay'].toString().toLowerCase() == 'true',
      location: checkNullOrEmpty(json['location'])
          ? 'keine Ortsangabe'
          : json['location'],
      organizer: json['organizer'] != null
          ? Organizer.fromJson(json['organizer'])
          : Organizer.fallback(),
      description: checkNullOrEmpty(json['description'])
          ? 'keine Beschreibung'
          : json['description'],
      masterId: json['masterId'] ?? 'noMaster',
    );
  }

  final String eventId;
  final String eventType;
  final List<String> categories;
  final String name;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final String location;
  final Organizer organizer;
  final String description;
  final String masterId;

  // changeable
  bool isNotificationSet;
  Faculty faculty;

  String toJsonString() {
    final jsonCategoriesBuffer = StringBuffer();
    for (final category in categories) {
      jsonCategoriesBuffer.write('"$category",');
    }
    final jsonCategories = jsonCategoriesBuffer.toString();

    var jsonDescription = '';
    description.split('\n').forEach(
          (string) => jsonDescription += string.replaceAll('"', r'\"').trim(),
        );
    return '{"eventId" : "$eventId", "eventType" : "$eventType", '
        '"categories" : '
        '[${jsonCategories.substring(0, jsonCategories.length - 1)}], '
        '"name" : "$name", "startTime" : "$startTime", "endTime" : "$endTime", '
        '"isAllDay" : "$isAllDay", "location" : "$location", '
        '"organizer" : ${organizer.toJsonString()}, '
        '"description" : "$jsonDescription", "masterId" : "$masterId"}';
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{};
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

  @override
  String toString() =>
      'Event{eventId: $eventId, masterId: $masterId, eventType: $eventType, '
      'categories: $categories, name: $name, startTime: $startTime, '
      'endTime: $endTime, isAllDay: $isAllDay, location: $location, '
      'organizer: $organizer, description: $description}';
}
