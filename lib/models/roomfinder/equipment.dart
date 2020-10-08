class Equipment {
  int id;
  String name;
  String infos;

  Equipment(this.id, this.name, this.infos);

  Equipment.fromJson(Map<String, dynamic> data){
    this.id = data["id"] as int;
    this.name = data["name"];
    this.infos = data["infos"];
  }

  Map<String, dynamic> toMap() => {
    "id": id,
    "name" : name,
    "infos" : infos
  };
}