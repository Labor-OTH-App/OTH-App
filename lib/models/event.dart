class Event {
  String id;
  List<String> categories;
  String name;
  DateTime startDate;
  DateTime endDate;
  String location;
  Organizer organizer;
  String description;

  Event(this.id, this.categories, this.name, this.startDate, this.endDate, this.location, this.organizer,
      this.description);

  Event.fromJson(Map<String, dynamic> data) {
    this.id = data['id'];
    this.categories = List.from(data['categories']);
    this.name = data['name'];
    this.startDate = DateTime.parse(data['start']);
    this.endDate = DateTime.parse(data['end']);
    this.location = data['location'];
    this.organizer = Organizer.fromJson(data['organizer']);
    this.description = data['subject'];
  }

  String toJsonString() {
    return '{"id" : "$id", "categories" : $categories, "name" : "$name", "start" : "$startDate", "end" : "$endDate", "location" : "$location", "organizer" : ${organizer.toJsonString()}, "subject" : "$description"}';
  }

  @override
  String toString() {
    return 'Event{id: $id, categories: $categories, name: $name, startDate: $startDate, endDate: $endDate, location: $location, organiser: $organizer, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['id'] = id;
    map['categories'] = categories;
    map['subject'] = name;
    map['start'] = startDate;
    map['end'] = endDate;
    map['location'] = location;
    map['organizer'] = organizer.toMap();
    map['body'] = description;
    return map;
  }
}

class Organizer {
  String name;
  String email;
  String description;

  Organizer(this.name, this.email, this.description);

  Organizer.fromJson(Map<String, dynamic> data) {
    this.name = data['name'];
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