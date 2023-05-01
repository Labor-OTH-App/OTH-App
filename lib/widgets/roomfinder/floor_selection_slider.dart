import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FloorSelectionSlider extends StatefulWidget {
  const FloorSelectionSlider({Key key, this.floors, this.sliderWidth,
    this.currentFloor, this.updateCurrentFloor,}) : super(key: key);

  final List<int> floors;
  final double sliderWidth;
  final int currentFloor;


  // callback function to update current floor of the parent class
  final void Function(int) updateCurrentFloor;

  @override
  State<FloorSelectionSlider> createState() => _FloorSelectionWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties..add(DoubleProperty('sliderWidth', sliderWidth))
    ..add(IterableProperty<int>('floors', floors))
    ..add(ObjectFlagProperty<void Function(int p1)>.has
      ('updateCurrentFloor', updateCurrentFloor),)
      ..add(IntProperty('currentFloor', currentFloor));
  }
}

class _FloorSelectionWidgetState extends State<FloorSelectionSlider> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.sliderWidth,
      child: Slider(
        min: widget.floors[0].toDouble(),
        max: widget.floors[widget.floors.length - 1].toDouble(),
        value: widget.currentFloor.toDouble(),
        // assert 1 as division factor in case there is only one available floor
        divisions: widget.floors.length > 1 ? widget.floors.length - 1 : 1,
        label: floorLabel(),
        onChanged: (value) {
          setState(() {
            // callback the parent class to update the selected floor
            widget.updateCurrentFloor(value.toInt());
          });
        },
      ),
    );
  }

  String floorLabel() {
    switch (widget.currentFloor) {
      case -2:
        return 'UG 2';
        break;
      case -1:
        return 'UG 1';
        break;
      case 0:
        return 'EG';
        break;
      case 1:
        return 'OG 1';
        break;
      case 2:
        return 'OG 2';
        break;
      case 3:
        return 'OG 3';
        break;
      default:
        return '';
    }
  }
}
