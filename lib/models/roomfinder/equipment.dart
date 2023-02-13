class Equipment {
  Equipment(this.id, this.name, this.infos);

  Equipment.fromJson(Map<String, dynamic> data) {
    id = data['id'] as int;
    name = data['name'];
    infos = data['infos'];
  }

  int id;
  String name;
  String infos;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'infos': infos};
}
