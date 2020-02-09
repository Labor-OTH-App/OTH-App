import 'package:oth_app/models/organizer.dart';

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

  Event(this.eventId, this.eventType, this.categories, this.name, this.startTime, this.endTime, this.isAllDay, this.location, this.organizer,
      this.description);

  Event.fromJson(Map<String, dynamic> data) {
    this.eventId = data['eventId'];
    this.eventType = data['eventType'];
    // default category : 'Sonstiges'
    this.categories = List.from(data['categories']) == null ? ['Sonstiges'] : (List.from(data['categories']).length == 0 ? ['Sonstiges'] : List.from(data['categories']));
    this.name = data['name'] ?? 'kein Name festgelegt';
    this.startTime = DateTime.parse(data['startTime']);
    this.endTime = DateTime.parse(data['endTime']);
    this.isAllDay = data['isAllDay'].toString().toLowerCase() == 'true';
    this.location = data['location'] ?? 'keine Ortsangabe';
    this.organizer = Organizer.fromJson(data['organizer']);
    this.description = data['description'] ?? 'keine Beschreibung';
  }

  String toJsonString() {
    String jsonCategories = '';
    this.categories.forEach((category) => jsonCategories += '\"$category\",');

    String jsonDescription = '';
    this.description.split('\n').forEach((string) => jsonDescription += string.replaceAll('"', '\\"').trim());
    return '{"eventId" : "$eventId", "eventType" : "$eventType", "categories" : [${jsonCategories.substring(0, jsonCategories.length - 1)}], "name" : "$name", "startTime" : "$startTime", "endTime" : "$endTime", "isAllDay" : "$isAllDay", "location" : "$location", "organizer" : ${organizer.toJsonString()}, "description" : "$jsonDescription"}';
  }

  @override
  String toString() {
    return 'Event{eventId: $eventId, eventType: $eventType, categories: $categories, name: $name, startTime: $startTime, endTime: $endTime, isAllDay: $isAllDay, location: $location, organizer: ${organizer.toString()}, description: $description}';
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
    return map;
  }
}