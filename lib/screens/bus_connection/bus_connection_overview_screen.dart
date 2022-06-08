import 'dart:async';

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
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class BusConnectionOverviewScreen extends StatefulWidget {
  static const routeName = "/bus-connection-overview-screen";

  const BusConnectionOverviewScreen({Key key}) : super(key: key);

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
    child: const BusStartLocationSelection(),
    margin: const EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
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
          title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("BUSVERBINDUNGEN") : const Text("BUS CONNECTIONS"),
        ),
        body: SingleChildScrollView(
            child: SizedBox(
                height: MediaQuery.of(context).size.height -
                    AppBar().preferredSize.height -
                    MediaQuery.of(context).padding.top,
                width: MediaQuery.of(context).size.width,
                child: Column(
                  children: <Widget>[
                    busStartLocationSelection,
                    Expanded(
                      child: RefreshIndicator(
                        color: Theme.of(context).primaryColor,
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

  @override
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
    if (busLine.isNotEmpty) {
      return Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: ListView(
            children: _buildBusLineListWidgets(busLine),
          ));
    } else {
      return Center(child: Provider.of<LanguagesService>(context).isGermanOn ?  const Text("Busverbindungen nicht verfügbar"): const Text("Bus connections not available"));
    }
  }

  Widget _getErrorContent() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Provider.of<LanguagesService>(context).isGermanOn ?  const Text(
          "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
          textAlign: TextAlign.center,
        ) : const Text(
    "Ups! Unfortunately, an error occurred while loading the data. \nAre you connected to the Internet?\nOtherwise please try again later.",
    textAlign: TextAlign.center,
      ),),
    );
  }

  List<Widget> _buildBusLineListWidgets(List<BusLine> busLineItems) {
    var widgetList = <Widget>[];
    widgetList.addAll(_buildBusLineGroup(busLineItems));
    return widgetList;
  }

  Widget setupAlertDialogContainer(context, List<BusLineInfo> busLineInfo) {
    return SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: FittedBox(
            child: DataTable(
          columnSpacing: 10,
          horizontalMargin: 5,
          columns: [
            DataColumn(
                label: Provider.of<LanguagesService>(context).isGermanOn ? const Text('Haltestelle',
                    style: TextStyle(fontWeight: FontWeight.bold)) : const Text('Station',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Provider.of<LanguagesService>(context).isGermanOn ? const Text('Ankunft',
                    style: TextStyle(fontWeight: FontWeight.bold)): const Text('Arrival',
                    style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(
                label: Provider.of<LanguagesService>(context).isGermanOn ? const Text('Abfahrt',
                    style: TextStyle(fontWeight: FontWeight.bold)): const Text('Departure',
                    style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: busLineInfo
              .map(
                (element) => DataRow(cells: [
                  DataCell(
                    Text(element.station),
                  ),
                  DataCell(
                    Text(element.arrival, textAlign: TextAlign.right),
                  ),
                  DataCell(
                    Text(element.departure, textAlign: TextAlign.right),
                  ),
                ]),
              )
              .toList(),
        )));
  }

  Future<Widget> _buildPopupDialog(
      BuildContext context, BusLine busLine) async {
    List<BusLineInfo> busLineInfo =
        await BusConnectionService.fetchBusLineInfo(busLine.data);
    if (busLineInfo != null && busLineInfo.isNotEmpty) {
      return showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(
                    Provider.of<LanguagesService>(context).isGermanOn ? 'Fahrtauskunft - ${busLine.line} (${dateFormat.format(busLine.departure)})' : 'Travel information - ${busLine.line} (${dateFormat.format(busLine.departure)})',
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                content: Container(
                    child: setupAlertDialogContainer(context, busLineInfo)),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Provider.of<LanguagesService>(context).isGermanOn ? const Text('Schließen'): const Text('Close'),
                  ),
                ],
              ));
    } else {
      return showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(
                    Provider.of<LanguagesService>(context).isGermanOn ? 'Fahrtauskunft - ${busLine.line} (${dateFormat.format(busLine.departure)})' : 'Travel information - ${busLine.line} (${dateFormat.format(busLine.departure)})',
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                content: Provider.of<LanguagesService>(context).isGermanOn ? const Text(
                    'Es sind keine Fahrtauskunft Informationen zu dieser Linie verfügbar') : const Text('There is no travel information available for this line'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Provider.of<LanguagesService>(context).isGermanOn ? const Text('Schließen'): const Text('Close'),
                  ),
                ],
              ));
    }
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

    widgetList.addAll(busLineList.map((busLine) => Card(
          margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
          elevation: 2.0,
          child: Container(
            decoration: const BoxDecoration(color: Colors.white),
            child: ListTile(
              dense: true,
              trailing: IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () => _buildPopupDialog(context, busLine),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 0),
              ),
              title: Text(
                  dateFormat.format(busLine.departure) + "     " + busLine.line,
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)),
              subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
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
                        padding: const EdgeInsets.only(left: 0),
                      ),
                      Flexible(
                        child: Container(
                          child: const Icon(
                            Icons.arrow_right_alt,
                            color: Colors.black38,
                          ),
                          padding: const EdgeInsets.only(left: 46),
                        ),
                      ),
                      Flexible(
                        child: Container(
                          child: Text(' ${busLine.to} ',
                              style: const TextStyle(fontSize: 15),
                              overflow: TextOverflow.visible,
                              softWrap: false),
                          padding: const EdgeInsets.only(left: 0),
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
