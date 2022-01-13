class Equipment {
  int id;
  String name;
  String infos;

  Equipment(this.id, this.name, this.infos);

  Equipment.fromJson(Map<String, dynamic> data) {
    id = data["id"] as int;
    name = data["name"];
    infos = data["infos"];
  }

  Map<String, dynamic> toMap() => {"id": id, "name": name, "infos": infos};
}
