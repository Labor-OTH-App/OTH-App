import 'package:flutter/material.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/screens/pdf_from_url_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RoomItemWidget extends StatefulWidget {
  final List<Equipment> equipments;
  final Room room;
  final String planUrl;

  const RoomItemWidget({Key key, this.room, this.equipments, this.planUrl})
      : super(key: key);

  @override
  _RoomItemWidgetState createState() => _RoomItemWidgetState();
}

class _RoomItemWidgetState extends State<RoomItemWidget> {
  AppLocalizations _loc;
  List<String> eqItems = List<String>.empty(growable: true);
  MediaQueryData queryData;

  static const FONT_SIZE_FILTER = 16.0;

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    queryData = MediaQuery.of(context);

    return Stack(
      children: <Widget>[
        // Card with description/content
        Padding(
          padding: const EdgeInsets.only(top: 35.0, left: 10.0, right: 10.0),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 20.0, left: 10.0),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: 100,
                          child: Text(
                            '${_loc.room_item_type}:',
                            style: const TextStyle(
                              fontSize: FONT_SIZE_FILTER,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          widget.room.type,
                          style: const TextStyle(
                            fontSize: FONT_SIZE_FILTER,
                            color: Colors.black87,
                          ),
                        )
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 100,
                          child: Text(
                            '${_loc.room_item_equipment}:',
                            style: const TextStyle(
                              fontSize: FONT_SIZE_FILTER,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Flexible(
                          flex: 3, //only 3 rows of eq possible
                          child: Text(
                            _eqItems(),
                            style: const TextStyle(
                              fontSize: FONT_SIZE_FILTER,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          top: 5, right: 10.0, bottom: 10.0),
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
          padding: const EdgeInsets.only(top: 5.5, left: 10.0, right: 10.0),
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
                  //onTap: () => _openFeedItem(context),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            widget.room.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          widget.planUrl != null
                              ? GestureDetector(
                                  onTap: () => Navigator.pushNamed(
                                        context,
                                        PdfFromUrlScreen.routeName,
                                        arguments: PdfScreenArguments(
                                            title: _loc.room_item_plan,
                                            pdfUrl: widget.planUrl,
                                            errorMessage: _loc.room_item_error),
                                      ),
                                  child: const Icon(Icons.location_on,
                                      size: 25, color: Colors.white))
                              : const SizedBox(),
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

  Widget _timesOfRooms() {
    for (var element in widget.room.times) {
      AppLogger.d(
          widget.room.longName + ': ' + element.start + ' ' + element.end);
    }

    if (widget.room.times[0].start == 'start' &&
        widget.room.times[0].end == 'end') {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            _loc.room_item_free_until_8pm.toUpperCase(),
            style: const TextStyle(fontSize: 17, color: Colors.black),
          ),
        ],
      );
    } else {
      //if(widget.room.times.length>=1)
      return ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: widget.room.times.length,
        itemBuilder: (BuildContext context, int index) {
          return Text(
            '${_loc.room_item_free_from.toUpperCase()} ' +
                (widget.room.times[index].start == 'start'
                    ? _loc.room_item_free_from_now.toUpperCase()
                    : widget.room.times[index].start) +
                (widget.room.times[index].end == 'end'
                    ? ' - 20:00'
                    : ' - ' + widget.room.times[index].end),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 17,
                color: Colors.black,
                fontWeight: FontWeight.normal),
          );
        },
      );
    }
  }

  String _eqItems() {
    int count = 0;
    if (eqItems != null) {
      eqItems.clear();
    }
    for (int eqId in widget.room.equipmentIds) {
      if (count <= 6) {
        // Match the current eqId given in room.equipmentIds with the actual equipment
        Equipment eq = widget.equipments.firstWhere(
            (equipment) => equipment.id == eqId,
            orElse: () => null);

        eqItems.add(eq.name.toString());
        count++;
      } else {
        break;
      }
    }
    return eqItems.isNotEmpty ? eqItems.join(', ') : _loc.room_item_none;
  }
}
