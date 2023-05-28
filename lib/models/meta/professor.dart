class Professor {
  Professor({
    this.id,
    this.name,
    this.foreName,
    this.longName,
    this.title,
    this.faculty,
  });

  factory Professor.fromJson(Map<String, dynamic> data) => Professor(
        id: data['id'].toString(),
        name: data['name'],
        foreName: data['foreName'],
        longName: data['longName'],
        title: data['title'],
        faculty: data['faculty'],
      );

  final String id;
  final String name;
  final String foreName;
  final String longName;
  final String title;
  final String faculty;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'foreName': foreName,
        'longName': longName,
        'title': title,
        'faculty': faculty,
      };
}
