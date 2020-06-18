class CanteenDTO {
  final int id;
  final String name;

  CanteenDTO({this.id, this.name});

  factory CanteenDTO.fromJson(Map<String, dynamic> json) {
    return CanteenDTO(
      id: json['id'],
      name: json['name'],
    );
  }
}
