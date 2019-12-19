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
}

class Organizer {
  String name;
  String email;

  Organizer(this.name, this.email);

  @override
  String toString() {
    return 'Organizer{name: $name, email: $email}';
  }
}