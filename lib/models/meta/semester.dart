class Semester {
  Semester({this.id, this.name, this.longName});

  factory Semester.fromJson(Map<String, dynamic> data) => Semester(
        id: data['id'].toString(),
        name: data['name'],
        longName: data['longName'],
      );

  final String id;
  final String name;
  final String longName;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'longName': longName,
      };
}
