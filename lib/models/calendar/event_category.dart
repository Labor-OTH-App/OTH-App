class EventCategory {
  String name;
  bool isSelected;

  EventCategory({this.name, this.isSelected});

  EventCategory.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.isSelected = data["isSelected"] ?? true;
  }

  Map<String, dynamic> toMap() => {
        "name": name,
        "isSelected": isSelected,
      };
}
