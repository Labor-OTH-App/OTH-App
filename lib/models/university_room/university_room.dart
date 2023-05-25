class UniversityRoom {
  UniversityRoom({this.id, this.name, this.longName});

  factory UniversityRoom.fromJson(Map<String, dynamic> data) => UniversityRoom(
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
