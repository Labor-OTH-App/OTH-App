class Equipment {
  Equipment({
    this.id,
    this.name,
    this.infos,
  });

  factory Equipment.fromJson(Map<String, dynamic> data) => Equipment(
        id: data['id'] as int,
        name: data['name'],
        infos: data['infos'],
      );

  final int id;
  final String name;
  final String infos;

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'infos': infos};
}
