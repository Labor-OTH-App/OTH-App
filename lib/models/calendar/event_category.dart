import 'package:flutter/material.dart';

class EventCategory {
  String name;
  bool isSelected;
  Color color;

  EventCategory({this.name, this.isSelected, this.color});

  EventCategory.fromJson(Map<String, dynamic> data) {
    name = data['name'];
    isSelected = data['isSelected'] ?? true;
    color =
        data['color'] != null ? Color(int.parse('0xff${data['color']}')) : null;
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'isSelected': isSelected,
        'color': color?.toString()?.substring(10, color.toString().length - 1),
      };
}
