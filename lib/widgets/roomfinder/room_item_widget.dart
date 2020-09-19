import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:url_launcher/url_launcher.dart';

class RoomItemWidget extends StatefulWidget {
  final List<Equipment> equipments;
  final Room room;
  final String planUrl;
  
  RoomItemWidget(this.room, this.equipments, this.planUrl);

  @override
  _RoomItemWidgetState createState() => _RoomItemWidgetState();
}

class _RoomItemWidgetState extends State<RoomItemWidget> {
  List<String> eqItems = List<String>();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 35.0, left: 10.0, right: 10.0),
          child: Container(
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
                        Container(
                          width: 90,
                          child: Text(
                            "Raumart: ",
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          widget.room.type,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        )
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        Container(
                          height: 50,
                          width: 90,
                          child: Text(
                            "Ausstattung:",
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        Flexible(
                            flex: 3, //only 3 rows of eq possible
                            child: Container(
                                height: 50,
                                child: Text(_eqItems(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                    )))),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10.0, bottom: 10.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          Spacer(),
                          Expanded(child: _timesOfRooms())
                        ],
                      ),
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
          child: Container(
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
                          GestureDetector(
                              onTap: () => {}, // Todo Jonathan: Launch AlertDialog with plans for every floor - _launchURL(widget.room.floor),
                              child: Icon(Icons.location_on, size: 25, color: Colors.white)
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

  Widget _timesOfRooms() {
    //todo
    if(widget.room.times.length==0 || widget.room.times == null){
      return Text("Frei");
    }
    else if(widget.room.times.length>=1){
      return ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: widget.room.times.length,
        itemBuilder: (BuildContext context, int index) {
          return Text(
            //todo
            //if no time available - "frei" or "nicht verfügbar"
            "FREI AB " + widget.room.times[index].start
              + " - " +
                widget.room.times[index].end,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 17,
                color: Colors.black,
                fontWeight: FontWeight.normal),
          );
        },
      );
    }
    else {
      return Text(
        //todo
        //if no time available - "frei" or "nicht verfügbar"
        "FREI AB " +
            widget.room.times[0].start +
            " - " +
            widget.room.times[0].end,
        textAlign: TextAlign.right,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: 17,
            color: Colors.black,
            fontWeight: FontWeight.normal),
      );
    }
  }

  String _eqItems() {
    // Todo Jonathan: BackendChanges - room.eq mit tatsächlichem EQ matchen
    int count = 0;
    if (eqItems != null) {
      eqItems.clear();
    }

    for (int eqId in widget.room.equipmentIds) {
      if (count <= 6) {
        // Match the current eqId given in room.equipmentIds with the actual equipment
        Equipment eq = widget.equipments.firstWhere((equipment) => equipment.id == eqId);
        
        eqItems.add(eq.name.toString());
        count++;
      } else {
        break;
      }
    }
    return eqItems.join(", ");
  }

  _launchURL(String plan) async {
    if (await canLaunch(plan)) {
      await launch(plan);
    } else {
      throw 'Could not launch $plan';
    }
  }
}
