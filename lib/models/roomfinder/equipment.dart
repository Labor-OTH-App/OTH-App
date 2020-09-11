class Equipment {
  String name;
  String infos;

  Equipment(this.name, this.infos);

  Equipment.fromJson(Map<String, dynamic> data){
    this.name = data["name"];
    this.infos = data["infos"];
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "infos" : infos
  };
}