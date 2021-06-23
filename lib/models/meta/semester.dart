class Semester {
  String id;
  String name;
  String longName;

  Semester({this.id, this.name, this.longName});

  Semester.fromJson(Map<String, dynamic> data) {
    this.id = data["id"].toString();
    this.name = data["name"];
    this.longName = data["longName"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "longName": longName,
      };
}
