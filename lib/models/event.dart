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

  @override
  String toString() {
    return 'Event{id: $id, categories: $categories, name: $name, startDate: $startDate, endDate: $endDate, location: $location, organiser: $organizer, description: $description}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['id'] = id;
    map['categories'] = categories;
    map['subject'] = name;
    map['body'] = description;
    map['start'] = startDate;
    map['end'] = endDate;
    map['location'] = location;
    map['organizer'] = organizer.toMap();
    return map;
  }
}

class Organizer {
  String name;
  String email;
  String description;

  Organizer(this.name, this.email, this.description);

  @override
  String toString() {
    return 'Organizer{name: $name, email: $email}';
  }

  Map<String, dynamic> toMap() {
    var map = Map<String, dynamic>();
    map['name'] = name;
    map['email'] = email;
    map['description'] = description;
    return map;
  }
}