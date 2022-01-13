class Professor {
  String id;
  String name;
  String foreName;
  String longName;
  String title;

  Professor({this.id, this.name, this.foreName, this.longName, this.title});

  Professor.fromJson(Map<String, dynamic> data) {
    id = data["id"].toString();
    name = data["name"];
    foreName = data["foreName"];
    longName = data["longName"];
    title = data["title"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "foreName": foreName,
        "longName": longName,
        "title": title,
      };
}
