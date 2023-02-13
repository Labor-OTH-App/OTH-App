import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/campus.dart';
import 'package:oth_app/models/roomfinder/plan.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/pdf_from_url_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_detail_rooms_screen.dart';
import 'package:oth_app/screens/roomfinder/roomfinder_nearest_rooms_screen.dart';

class OverviewItemWidget extends StatelessWidget {
  const OverviewItemWidget({Key key, this.building, this.campus})
      : super(key: key);

  final Building building;
  final Campus campus;

  void _openFacultyFreeRooms(BuildContext context) {
    // if no building is given open nearest room screen
    if (building == null) {
      unawaited(
        Navigator.pushNamed(
          context,
          RoomFinderNearestRoomsScreen.routeName,
          arguments: campus,
        ),
      );
    } else {
      unawaited(
        Navigator.pushNamed(
          context,
          RoomFinderDetailRoomsScreen.routeName,
          arguments: building,
        ),
      );
    }
  }

  String _getTextToDisplay(
    String overviewItemFreeRooms,
    String overviewItemNearest,
  ) {
    final textToDisplay = StringBuffer();

    building == null
        ? textToDisplay.write(overviewItemNearest)
        : textToDisplay.write(building.rooms.length.toString());

    textToDisplay.write(' $overviewItemFreeRooms');

    return textToDisplay.toString();
  }

  Widget _buildPlanDialog(BuildContext context, AppLocalizations loc) {
    final size = MediaQuery.of(context).size;

    return AlertDialog(
      title: Text(
        loc.overview_item_house_plan,
        style: const TextStyle(fontSize: 20),
      ),
      content: SizedBox(
        height: size.height * 0.21,
        width: size.width * 0.75,
        child: SingleChildScrollView(
          child: SizedBox(
            height: size.height * 0.21,
            width: size.width * 0.75,
            child: ListView.builder(
              itemCount: building.plans.length,
              itemBuilder: (context, index) {
                final plan = building.plans[index];

                final description = getFloorDescription(plan.floor);

                // Build UI widget
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      description,
                      style: const TextStyle(fontSize: 18),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.picture_as_pdf,
                        size: 30,
                        color: Colors.black,
                      ),
                      onPressed: () async => Navigator.pushNamed(
                        context,
                        PdfFromUrlScreen.routeName,
                        arguments: PdfScreenArguments(
                          title: description,
                          pdfUrl: plan.url,
                          errorMessage: loc.overview_item_house_plan_error,
                        ),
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Stack(
      children: <Widget>[
        // Card with description/content
        Padding(
          padding: const EdgeInsets.only(top: 30, left: 10, right: 10),
          child: SizedBox(
            height: 70,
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
                      padding: const EdgeInsets.only(top: 30, right: 15),
                      child: Row(
                        children: <Widget>[
                          const Spacer(),
                          Text(
                            _getTextToDisplay(
                              loc.overview_item_free_rooms,
                              loc.overview_item_nearest,
                            ),
                            textAlign: TextAlign.right,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.black,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.black87,
                              size: 20,
                            ),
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
          padding: const EdgeInsets.only(top: 5, left: 10, right: 10),
          child: SizedBox(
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          building == null
                              ? loc.overview_item_nearest_rooms
                              : '${building.letter} ${loc.overview_item_house}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                        if (building != null && building.plans.isNotEmpty)
                          GestureDetector(
                            onTap: () async => showDialog(
                              context: context,
                              builder: (context) =>
                                  _buildPlanDialog(context, loc),
                            ),
                            child: const Icon(
                              Icons.map,
                              size: 25,
                              color: Colors.white,
                            ),
                          )
                        else
                          const SizedBox(),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanDialog(BuildContext context, AppLocalizations loc) {
    var size = MediaQuery.of(context).size;
    List<Plan> plans = building.plans.where((e) => e.url.isNotEmpty);

    return AlertDialog(
      title: Text(
        loc.overview_item_house_plan,
        style: const TextStyle(fontSize: 20),
      ),
      content: SizedBox(
        height: size.height * 0.21,
        width: size.width * 0.75,
        child: SingleChildScrollView(
          child: SizedBox(
            height: size.height * 0.21,
            width: size.width * 0.75,
            child: ListView.builder(
              itemCount: plans.length,
              itemBuilder: (context, index) {
                var plan = plans[index];

                var description = getFloorDescription(plan.floor);

                // Build UI widget
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      description,
                      style: const TextStyle(fontSize: 18),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.picture_as_pdf,
                        size: 30,
                        color: Colors.black,
                      ),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        PdfFromUrlScreen.routeName,
                        arguments: PdfScreenArguments(
                          title: description,
                          pdfUrl: plan.url,
                          errorMessage: loc.overview_item_house_plan_error,
                        ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Building>('building', building))
      ..add(DiagnosticsProperty<Campus>('campus', campus));
  }
}
