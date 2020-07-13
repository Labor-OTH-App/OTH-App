class Equipment {
  String name;
  String infos;

  Equipment(this.name, this.infos);

  Equipment.fromJson(Map<String, dynamic> data){
    this.name = data["Name"];
    this.infos = data["Infos"];
  }

  Map<String, dynamic> toMap() => {
    "Name" : name,
    "Infos" : infos
  };
}