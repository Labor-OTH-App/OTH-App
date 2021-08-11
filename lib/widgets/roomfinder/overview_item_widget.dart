import 'package:flutter/material.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/show_pdf_from_url_screen.dart';

class OverviewItemWidget extends StatelessWidget {
  final Building buildings;

  OverviewItemWidget(this.buildings);

  void _openFacultyFreeRooms(BuildContext context) {
    Navigator.pushNamed(context, RoomFinderDetailRoomsScreen.routeName,
        arguments: buildings);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        // Card with description/content
        Padding(
          padding: const EdgeInsets.only(top: 30.0, left: 10.0, right: 10.0),
          child: Container(
            height: 70.0,
            child: Card(
              elevation: 5,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: InkWell(
                onTap: () => _openFacultyFreeRooms(context),
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 30.0, right: 15.0),
                      child: Row(
                        children: <Widget>[
                          Spacer(),
                          Text(
                            //todo
                            buildings.rooms.length.toString() + " freie Räume",
                            textAlign: TextAlign.right,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.normal),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(Icons.arrow_forward_ios,
                                color: Colors.black87, size: 20),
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
          padding: const EdgeInsets.only(top: 5.0, left: 10.0, right: 10.0),
          child: Container(
            width: MediaQuery.of(context).size.width,
            child: Card(
              elevation: 5,
              color: Theme.of(context).primaryColor,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Column(
                  children: <Widget>[
                    Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            buildings.letter + " Gebäude",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20,
                                letterSpacing: 1.2,
                                color: Colors.white),
                          ),
                          buildings.plans.length > 0
                              ? GestureDetector(
                                  onTap: () => showDialog(
                                      context: context,
                                      builder: (context) =>
                                          _buildPlanDialog(context)),
                                  child: Icon(Icons.location_on,
                                      size: 25, color: Colors.white))
                              : SizedBox(),
                        ])
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanDialog(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return AlertDialog(
      title: Text(
        "Gebäudepläne",
        style: TextStyle(fontSize: 20),
      ),
      content: Container(
        height: size.height * 0.21,
        width: size.width * 0.75,
        child: SingleChildScrollView(
          child: Container(
            height: size.height * 0.21,
            width: size.width * 0.75,
            child: ListView.builder(
              itemCount: buildings.plans.length,
              itemBuilder: (context, index) {
                var plan = buildings.plans[index];

                var description = getFloorDescription(plan.floor);

                // Build UI widget
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      description,
                      style: TextStyle(fontSize: 18),
                    ),
                    IconButton(
                      icon: Icon(Icons.picture_as_pdf,
                          size: 30, color: Colors.black),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        ShowPdfFromUrlScreen.routeName,
                        arguments: PdfScreenArguments(
                            title: description,
                            pdfUrl: plan.url,
                            errorMessage:
                                "Ups, der Raumplan konnte leider nicht geladen werden. Bist du mit dem Internet verbunden?"),
                      ),
                    )
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
