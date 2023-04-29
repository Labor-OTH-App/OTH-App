import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';

class FloorSelectionSlider extends StatefulWidget {
  const FloorSelectionSlider({Key key, this.floors, this.sliderWidth,
    this.latitude, this.longitude, this.updateCurrentFloor,})
      : super(key: key);

  final List<int> floors;
  final double sliderWidth;

  final double latitude;
  final double longitude;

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
    ..add(DoubleProperty('latitude', latitude))
    ..add(DoubleProperty('longitude', longitude));
  }
}

class _FloorSelectionWidgetState extends State<FloorSelectionSlider> {
  int currentFloor = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.sliderWidth,
      child: Slider(
        min: widget.floors[0].toDouble(),
        max: widget.floors[widget.floors.length - 1].toDouble(),
        value: currentFloor.toDouble(),
        // assert 1 as division factor in case there is only one available floor
        divisions: widget.floors.length > 1 ? widget.floors.length - 1 : 1,
        label: floorLabel(),
        onChanged: (value) {
          setState(() {
            currentFloor = value.toInt();
            // callback the parent class to update the selected floor
            widget.updateCurrentFloor(currentFloor);
            BlocProvider.of<NearestRoomFinderBloc>(context).add(
              UpdateNearestRoomFinder(
                latitude: widget.latitude,
                longitude: widget.longitude,
                floor: currentFloor,
                numberOfRooms: 5,
              ),
            );
          });
        },
      ),
    );
  }

  String floorLabel() {
    switch (currentFloor) {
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
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('currentFloor', currentFloor));
  }
}
