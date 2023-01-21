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
    this.masterId = 'noMaster',
  });

  Event.fromJson(Map<String, dynamic> data) {
    eventId = data['eventId'];
    eventType = data['eventType'];
    // default category : 'Sonstiges'
    categories = (List.from(data['categories']) == null ||
            List.from(data['categories']).isEmpty)
        ? ['Sonstiges']
        : List.from(data['categories']);
    name =
        _checkNullOrEmpty(data['name']) ? 'kein Name festgelegt' : data['name'];
    startTime = DateTime.parse(data['startTime']);
    endTime = DateTime.parse(data['endTime']);
    isAllDay = data['isAllDay'].toString().toLowerCase() == 'true';
    location = _checkNullOrEmpty(data['location'])
        ? 'keine Ortsangabe'
        : data['location'];
    organizer = data['organizer'] != null
        ? Organizer.fromJson(data['organizer'])
        : Organizer.fallback();
    description = _checkNullOrEmpty(data['description'])
        ? 'keine Beschreibung'
        : data['description'];
    masterId = data['masterId'] ?? 'noMaster';
  }

  String toJsonString() {
    final StringBuffer jsonCategoriesBuffer = StringBuffer();
    for (final category in categories) {
      jsonCategoriesBuffer.write('"$category",');
    }
    final String jsonCategories = jsonCategoriesBuffer.toString();

    String jsonDescription = '';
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

  @override
  String toString() =>
      'Event{eventId: $eventId, masterId: $masterId, eventType: $eventType, '
      'categories: $categories, name: $name, startTime: $startTime, '
      'endTime: $endTime, isAllDay: $isAllDay, location: $location, '
      'organizer: ${organizer.toString()}, description: $description}';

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

  bool _checkNullOrEmpty(String value) => value == null || value == '';
}
