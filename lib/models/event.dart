class Event {
  String id;
  String name;
  DateTime startDate;
  DateTime endDate;
  String location;
  String organiser;
  String description;

  Event(this.id, this.name, this.startDate, this.endDate, this.location, this.organiser,
      this.description);

  @override
  String toString() {
    return 'Event{id: $id, name: $name, startDate: $startDate, endDate: $endDate, location: $location, organiser: $organiser, description: $description}';
  }

}