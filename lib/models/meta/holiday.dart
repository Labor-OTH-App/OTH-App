class Holiday {
  Holiday({this.name, this.longName, this.start, this.end});

  factory Holiday.fromJson(Map<String, dynamic> data) => Holiday(
        name: data['name'],
        longName: data['longName'],
        start: DateTime.parse(data['startDate']),
        end: DateTime.parse(data['endDate']),
      );

  final String name;
  final String longName;
  final DateTime start;
  final DateTime end;
}
