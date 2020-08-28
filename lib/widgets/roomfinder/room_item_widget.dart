import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/roomfinder/room.dart';

class RoomItemWidget extends StatelessWidget {
  final Room room;

  RoomItemWidget(this.room);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content and date
        Padding(
          padding: const EdgeInsets.only(top: 35.0, left: 10.0, right: 10.0),
          child: Container(
            height: 105.0,
            width: MediaQuery.of(context).size.width,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 20.0, left: 10.0),
                child:  Column(
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          Text(
                            "Raumart:       " + room.type,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        children: <Widget>[
                          Text(
                            "Ausstattung: ",
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black54,
                            ),
                          ),
                          //todo
                          /*Column(
                            children: <Widget>[
                              _eqItemsListView()
                            ],
                          )*/
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0, right: 10.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          children: <Widget>[
                            Spacer(),
                            Text(
                              //todo
                              //if no time available - "frei" or "nicht verfügbar"
                              "FREI AB " +
                                  DateFormat.Hm("de_DE").format(room.times.start).toString() +
                                  " - "+
                                  DateFormat.Hm("de_DE").format(room.times.end).toString(),
                              textAlign: TextAlign.right,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black,
                                  fontWeight: FontWeight.normal),
                            ),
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
                            room.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          Icon(Icons.location_on,
                              size: 25, color: Colors.white),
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
  Widget _eqItemsListView() {
    //todo
    return ListView.builder(
      primary: false,
      shrinkWrap: true,
      itemCount: room.equipments.length,
      itemBuilder: (BuildContext context, int index) {
        return ListTile(
          title: Text('${room.equipments[index].name}'),
        );
      },
    );
  }
}
