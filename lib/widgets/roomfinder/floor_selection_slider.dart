import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FloorSelectionSlider extends StatefulWidget {
  const FloorSelectionSlider({
    Key key,
    this.floors,
    this.widgetWidth,
    this.currentFloor,
    this.sliderActive,
    this.updateSelectedFloor,
    this.updateSliderActive,
  }) : super(key: key);

  final List<int> floors;
  final double widgetWidth;
  final int currentFloor;
  final bool sliderActive;

  // callback function to update current floor of the parent class
  final void Function(int) updateSelectedFloor;
  final void Function(bool) updateSliderActive;

  @override
  State<FloorSelectionSlider> createState() => _FloorSelectionWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('sliderWidth', widgetWidth))
      ..add(IterableProperty<int>('floors', floors))
      ..add(IntProperty('currentFloor', currentFloor))
      ..add(
        ObjectFlagProperty<void Function(int p1)>.has(
          'updateSelectedFloor',
          updateSelectedFloor,
        ),
      )
      ..add(
        ObjectFlagProperty<void Function(bool p1)>.has(
          'updateSliderActive',
          updateSliderActive,
        ),
      )
      ..add(DiagnosticsProperty<bool>('sliderActive', sliderActive));
  }
}

class _FloorSelectionWidgetState extends State<FloorSelectionSlider> {
  AppLocalizations _loc;
  var _sliderActive = false;

  @override
  void initState() {
    _sliderActive = widget.sliderActive;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return SizedBox(
      width: widget.widgetWidth,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: widget.widgetWidth * 0.60,
            child: _getSlider(),
          ),
          SizedBox(
            width: widget.widgetWidth * 0.4,
            child: _getSwitch(
              _loc.timetable_occurrence_form_reminder_off,
              _loc.timetable_occurrence_form_reminder_on,
              _sliderActive,
              (nV) => _sliderActive = nV,
            ),
          ),
        ],
      ),
    );
  }

  Widget _getSlider() {
    return Padding(
      // add a constant padding for the adjusted slider
      padding: const EdgeInsets.only(left: 15, right: 15),
      child: SliderTheme(
        data: SliderThemeData(
          trackShape: CustomTrackShape(),
        ),
        child: Slider(
          min: widget.floors.isNotEmpty ? widget.floors[0].toDouble() : 0,
          max: widget.floors.isNotEmpty
              ? widget.floors[widget.floors.length - 1].toDouble()
              : 0,
          value: widget.currentFloor.toDouble(),
          // assert 1 as division factor if there is only one available floor
          divisions: widget.floors.length > 1 ? widget.floors.length - 1 : 1,
          label: floorLabel(),
          onChanged: _sliderActive
              ? (value) {
                  setState(() {
                    // callback the parent class to update the selected floor
                    widget.updateSelectedFloor(value.toInt());
                  });
                }
              : null,
        ),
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

  // get the switch which controls the slider
  Widget _getSwitch(
    String option1,
    String option2,
    bool value,
    ValueChanged<bool> updateValue,
  ) =>
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            option1,
            style: TextStyle(
              fontWeight: (value != null && value)
                  ? FontWeight.normal
                  : FontWeight.bold,
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              activeTrackColor: Colors.grey,
              inactiveTrackColor: Colors.grey,
              activeColor: Theme.of(context).primaryColor,
              inactiveThumbColor: Theme.of(context).primaryColor,
              value: value,
              onChanged: (newValue) {
                updateValue(newValue);
                _sliderActive = newValue;
                setState(() {
                  widget.updateSliderActive(_sliderActive);
                });
              },
            ),
          ),
          Text(
            option2,
            style: TextStyle(
              fontWeight: (value != null && value)
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('sliderActive', _sliderActive));
  }
}

// this class defines a custom shape for the slider to adjust paddings
class CustomTrackShape extends RoundedRectSliderTrackShape {
  @override
  Rect getPreferredRect({
    @required RenderBox parentBox,
    Offset offset = Offset.zero,
    @required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight;
    final trackLeft = offset.dx;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}
