import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/models/urwalking_screen_arguments.dart';
import 'package:oth_app/screens/ur_walking/ur_walking_screen.dart';

class RoomItemWidget extends StatefulWidget {
  const RoomItemWidget({Key key, this.room, this.equipments}) : super(key: key);

  final List<Equipment> equipments;
  final Room room;

  @override
  State<RoomItemWidget> createState() => _RoomItemWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Equipment>('equipments', equipments))
      ..add(DiagnosticsProperty<Room>('room', room));
  }
}

class _RoomItemWidgetState extends State<RoomItemWidget> {
  static const foodSizeFilter = 16.0;

  AppLocalizations _loc;
  List<String> eqItems = <String>[];
  MediaQueryData queryData;

  Widget _timesOfRooms() {
    for (final element in widget.room.times) {
      AppLogger.d('${widget.room.longName}: ${element.start} ${element.end}');
    }

    if (widget.room.times[0].start == 'start' &&
        widget.room.times[0].end == 'end') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Text(
            _loc.room_item_free_until_8pm.toUpperCase(),
            style: const TextStyle(fontSize: 17, color: Colors.black),
          ),
        ],
      );
    } else {
      return ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: widget.room.times.length,
        itemBuilder: (context, index) => Text(
          _getTextFor(widget.room.times[index]),
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            color: Colors.black,
            fontWeight: FontWeight.normal,
          ),
        ),
      );
    }
  }

  String _getTextFor(RoomTime time) {
    final freeFromText = _loc.room_item_free_from.toUpperCase();
    final startTimeText = time.start == 'start'
        ? _loc.room_item_free_from_now.toUpperCase()
        : time.start;
    final endTimeText = time.end == 'end' ? '20:00' : time.end;
    return '$freeFromText $startTimeText - $endTimeText';
  }

  String _eqItems() {
    var count = 0;
    if (eqItems != null) {
      eqItems.clear();
    }
    for (final eqId in widget.room.equipmentIds) {
      if (count <= 6) {
        // Match the current eqId given in room.equipmentIds with the
        // actual equipment
        final eq = widget.equipments.firstWhere(
          (equipment) => equipment.id == eqId,
          orElse: () => null,
        );

        eqItems.add(eq.name);
        count++;
      } else {
        break;
      }
    }
    return eqItems.isNotEmpty ? eqItems.join(', ') : _loc.room_item_none;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    queryData = MediaQuery.of(context);

    return Stack(
      children: <Widget>[
        // Card with description/content
        Padding(
          padding: const EdgeInsets.only(top: 35, left: 10, right: 10),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 20, left: 10),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: 100,
                          child: Text(
                            '${_loc.room_item_type}:',
                            style: const TextStyle(
                              fontSize: foodSizeFilter,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          widget.room.type,
                          style: const TextStyle(
                            fontSize: foodSizeFilter,
                            color: Colors.black87,
                          ),
                        )
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: 100,
                          child: Text(
                            '${_loc.room_item_equipment}:',
                            style: const TextStyle(
                              fontSize: foodSizeFilter,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Flexible(
                          flex: 3, //only 3 rows of eq possible
                          child: Text(
                            _eqItems(),
                            style: const TextStyle(
                              fontSize: foodSizeFilter,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.only(top: 5, right: 10, bottom: 10),
                      child: _timesOfRooms(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // show title of feed
        Padding(
          padding: const EdgeInsets.only(top: 5.5, left: 10, right: 10),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 50,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: InkWell(
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            widget.room.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              letterSpacing: 1.2,
                              color: Colors.white,
                            ),
                          ),
                          GestureDetector(
                            onTap: () async => Navigator.pushNamed(
                              context,
                              UrWalkingScreen.routeName,
                              arguments: UrWalkingScreenArguments(
                                dest: widget.room.urWalkingName,
                                destLabel: widget.room.name,
                              ),
                            ),
                            /* onTap: () async => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const UrWalkingScreen(),
                                settings: RouteSettings(
                                  arguments: UrWalkingScreenArguments(
                                    dest: widget.room.urWalkingName,
                                    destLabel: widget.room.name,
                                  ),
                                ),
                              ),
                            ), */
                            child: const Icon(
                              Icons.location_on,
                              size: 25,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('eqItems', eqItems))
      ..add(DiagnosticsProperty<MediaQueryData>('queryData', queryData));
  }
}
