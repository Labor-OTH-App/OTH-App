class UniversityRoom {
  String id;
  String name;
  String longName;

  UniversityRoom(this.id, this.name, this.longName);

  UniversityRoom.fromJson(Map<String, dynamic> data) {
    id = data["id"].toString();
    name = data["name"];
    longName = data["longName"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "longName": longName,
      };
}
