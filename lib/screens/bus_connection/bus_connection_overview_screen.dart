import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_state.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_line_info.dart';
import 'package:oth_app/services/bus_connection_service.dart';
import 'package:oth_app/widgets/bus_connection/bus_start_location_selection.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class BusConnectionOverviewScreen extends StatefulWidget {
  static const routeName = "/bus-connection-overview-screen";

  @override
  _BusConnectionOverviewScreenState createState() {
    return _BusConnectionOverviewScreenState();
  }
}

class _BusConnectionOverviewScreenState
    extends State<BusConnectionOverviewScreen> {

  Completer<void> _refreshCompleter;
  DateFormat dateFormat = DateFormat("HH:mm");

  // Made the BusStartSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget busStartLocationSelection = Container(
    child: BusStartLocationSelection(),
    margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
  );

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
  }

  Future _refresh() async {
    BlocProvider.of<BusConnectionPlanBloc>(context)
        .add(InitBusConnectionPlan());
    return _refreshCompleter.future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text("BUSVERBINDUNGEN"),
        ),
        body: SingleChildScrollView(
            child: Container(
                height: MediaQuery
                    .of(context)
                    .size
                    .height -
                    AppBar().preferredSize.height -
                    MediaQuery
                        .of(context)
                        .padding
                        .top,
                width: MediaQuery
                    .of(context)
                    .size
                    .width,
                child: Column(
                  children: <Widget>[
                    busStartLocationSelection,
                    Expanded(
                      child: new RefreshIndicator(
                        color: Theme
                            .of(context)
                            .primaryColor,
                        child: _busConnectionTimetableList(),
                        onRefresh: _refresh,
                      ),
                    )
                  ],
                ))));
  }

  Widget _busConnectionTimetableList() {
    return BlocConsumer(
      bloc: BlocProvider.of<BusConnectionPlanBloc>(context),
      listener: buildUiOnState,
      builder: buildUiOnState,
    );
  }

  void didChangeDependencies() {
    super.didChangeDependencies();
    BlocProvider.of<BusConnectionPlanBloc>(context)
        .add(InitBusConnectionPlan());
  }

  Widget buildUiOnState(BuildContext context, BusConnectionPlanState state) {
    if (state is BusConnectionPlanUninitialized) {
      return _getLoadingContent();
    } else if (state is BusConnectionPlanLoading) {
      return _getLoadingContent();
    } else if (state is BusConnectionPlanLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _buildLoadedContent(state.busLine);
    } else if (state is BusConnectionPlanLoadingError) {
      return _getErrorContent();
    } else {
      return _getLoadingContent();
    }
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _buildLoadedContent(List<BusLine> busLine) {
    if (busLine.isNotEmpty)
      return Container(
          margin: EdgeInsets.only(left: 10, right: 10),
          child: ListView(
            children: _buildBusLineListWidgets(busLine),
          ));
    else
      return Center(child: Text("Busverbindungen nicht verfügbar"));
  }

  Widget _getErrorContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  List<Widget> _buildBusLineListWidgets(List<BusLine> busLineItems) {
    var widgetList = <Widget>[];
    widgetList.addAll(_buildBusLineGroup(busLineItems));
    return widgetList;
  }

/*  Widget setupAlertDialoadContainer1(context, List<BusLineInfo> busLineInfo) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: MediaQuery
              .of(context)
              .size
              .height - 300, // Change as per your requirement
          width: MediaQuery
              .of(context)
              .size
              .width - 100, // Change as per your requirement
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: busLineInfo.length,
            itemBuilder: (BuildContext context, int index) {
              return ListTile(
                  title: Text(
                      '${busLineInfo[index].station} | ${busLineInfo[index]
                          .arrival} |'
                          ' ${busLineInfo[index]
                          .departure} | ${busLineInfo[index].platform}',
                      style: TextStyle(
                          color: Theme
                              .of(context)
                              .primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.normal))
              );
            },
          ),
        ),
      ],
    );
  }*/

  Widget setupAlertDialoadContainer(context, List<BusLineInfo> busLineInfo) {
    return DataTable(
      columnSpacing: 0,
      columns: [
        DataColumn(label: Container( width: 100,
            child: Text('Haltestelle'))),
        DataColumn(label: Text('Ankunft')),
        DataColumn(label: Text('Abfahrt')),
        DataColumn(label: Text('Gleis')),
      ],
      rows: busLineInfo
          .map(
            (element) => DataRow(
            cells: [
              DataCell(
                Text(element.station),
              ),
              DataCell(
                Text(element.arrival),
              ),
              DataCell(
                Text('${element.departure}'),
              ),
              DataCell(
                Text('${element.platform}'),
              ),
            ]),
      ) .toList(),
    );
  }

  Future<Widget> _buildPopupDialog(BuildContext context,
      BusLine busLine) async {
    List<BusLineInfo> busLineInfo = await BusConnectionService.fetchBusLineInfo(busLine.data);
    showDialog(
        context: context,
        builder: (context) =>
        new AlertDialog(
          title: const Text('Fahrtauskunft'),
          insetPadding: EdgeInsets.symmetric(horizontal: 25, vertical: 25),
          content: Container(
            // await BusConnectionService.fetchBusLineInfo(busLine.data)
              child: setupAlertDialoadContainer(context, busLineInfo)),
          actions: <Widget>[
            new TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Schließen'),
            ),
          ],
        ));
  }

  List<Widget> _buildBusLineGroup(List<BusLine> busLineList) {
    var widgetList = <Widget>[];
    widgetList.add(Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4.0, 4.0, 4.0, 0.0),
          child: Container(
            height: 0,
            color: Colors.white,
          ),
        ),
        Card(
          elevation: 4,
          child: Row(
            mainAxisSize: MainAxisSize.max,
          ),
        ),
      ],
    ));

    widgetList.addAll(busLineList.map((busLine) =>
        Card(
          margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
          elevation: 2.0,
          child: Container(
            decoration: new BoxDecoration(color: Colors.white),
            child: ListTile(
              onTap: () => _buildPopupDialog(context, busLine),
              dense: true,
              title: Text(
                  dateFormat.format(busLine.departure) + "     " + busLine.line,
                  style: TextStyle(
                      color: Theme
                          .of(context)
                          .primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)),
              subtitle: Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Row(
                    children: [
                      Padding(
                        child: Text(
                            ((busLine.delay > 0) ? " +" : "") +
                                ((busLine.delay < 0) ? " -" : "") +
                                ((busLine.delay != 0)
                                    ? busLine.delay.toString()
                                    : "     "),
                            style: TextStyle(
                                fontSize: 13,
                                color: ((busLine.delay > 0)
                                    ? Colors.red
                                    : Colors.green)),
                            overflow: TextOverflow.ellipsis),
                        padding: EdgeInsets.only(left: 0),
                      ),
                      Flexible(
                        child: Padding(
                          child: Row(children: <Widget>[
                            Icon(
                              Icons.arrow_right_alt,
                              color: Colors.black38,
                            ),
                            Text(' ' + busLine.to,
                                style: TextStyle(fontSize: 15),
                                overflow: TextOverflow.ellipsis),
                          ]),
                          padding: EdgeInsets.only(left: 46),
                        ),
                      )
                    ],
                  )),
            ),
          ),
        )));
    return widgetList;
  }
}
