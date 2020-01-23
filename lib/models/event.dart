class Event {
  String eventId;
  String eventType;
  List<String> categories;
  String name;
  DateTime startTime;
  DateTime endTime;
  bool allDay;
  String location;
  Organizer organizer;
  String description;

  Event(this.eventId, this.eventType, this.categories, this.name, this.startTime, this.endTime, this.allDay, this.location, this.organizer,
      this.description);

  Event.fromJson(Map<String, dynamic> data) {
    this.eventId = data['eventId'];
    this.eventType = data['eventType'];
    this.categories = List.from(data['categories']);
    this.name = data['name'];
    this.startTime = DateTime.parse(data['startTime']);
    this.endTime = DateTime.parse(data['endTime']);
    this.allDay = data['allDay'].toString().toLowerCase() == 'true';
    this.location = data['location'];
    this.organizer = Organizer.fromJson(data['organizer']);
    this.description = data['description'];
  }

  String toJsonString() {
    return '{"eventId" : "$eventId", "eventType" : "$eventType", "categories" : $categories, "name" : "$name", "startTime" : "$startTime", "endTime" : "$endTime", "allDay" : "$allDay", "location" : "$location", "organizer" : ${organizer.toJsonString()}, "description" : "$description"}';
  }

  @override
  String toString() {
    return 'Event{eventId: $eventId, eventType: $eventType, categories: $categories, name: $name, startTime: $startTime, endTime: $endTime, allDay: $allDay, location: $location, organizer: ${organizer.toString()}, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['eventId'] = eventId;
    map['eventType'] = eventType;
    map['categories'] = categories;
    map['name'] = name;
    map['startTime'] = startTime.toIso8601String();
    map['endTime'] = endTime.toIso8601String();
    map['allDay'] = allDay;
    map['location'] = location;
    map['organizer'] = organizer.toMap();
    map['description'] = description;
    return map;
  }
}

class Organizer {
  String name;
  String email;
  String description;

  Organizer(this.name, this.email, this.description);

  Organizer.fromJson(Map<String, dynamic> data) {
    this.name = data['name'] ?? 'no name';
    this.email = data['email'];
    this.description = data['description'];
  }

  String toJsonString() {
    return '{ "name" : "$name", "email" : "$email", "description" : "$description"}';
  }

  @override
  String toString() {
    return 'Organizer{name: $name, email: $email, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['name'] = name;
    map['email'] = email;
    map['description'] = description;
    return map;
  }
}