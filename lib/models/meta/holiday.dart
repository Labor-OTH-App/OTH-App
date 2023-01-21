class Holiday {
  Holiday(this.name, this.longName, this.start, this.end);

  Holiday.fromJson(Map<String, dynamic> data) {
    name = data['name'];
    longName = data['longName'];
    start = DateTime.parse(data['startDate']);
    end = DateTime.parse(data['endDate']);
  }

  String name;
  String longName;
  DateTime start;
  DateTime end;
}
