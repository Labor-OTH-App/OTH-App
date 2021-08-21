import 'package:flutter/material.dart';

class EventCategory {
  String name;
  bool isSelected;
  Color color;

  EventCategory({this.name, this.isSelected, this.color});

  EventCategory.fromJson(Map<String, dynamic> data) {
    this.name = data["name"];
    this.isSelected = data["isSelected"] ?? true;
    this.color = data["color"] != null ? Color(int.parse("0xff" + data["color"].toString())) : null;
  }

  Map<String, dynamic> toMap() => {
    "name" : name,
    "isSelected" : isSelected,
    "color" : color != null ? color.toString().substring(10, color.toString().length - 1) : null,
  };
}
