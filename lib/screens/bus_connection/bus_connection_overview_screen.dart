import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
  static const routeName = '/bus-connection-overview-screen';

  const BusConnectionOverviewScreen({Key key}) : super(key: key);

  @override
  _BusConnectionOverviewScreenState createState() =>
      _BusConnectionOverviewScreenState();
}

class _BusConnectionOverviewScreenState
    extends State<BusConnectionOverviewScreen> {
  AppLocalizations _loc;

  Completer<void> _refreshCompleter;
  DateFormat dateFormat = DateFormat('HH:mm');

  // Made the BusStartSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget busStartLocationSelection = Container(
    margin: const EdgeInsets.only(top: 10, right: 10, left: 10),
    child: const BusStartLocationSelection(),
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
    _loc = AppLocalizations.of(context);

    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(_loc.bus_connection_title.toUpperCase()),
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
                        onRefresh: _refresh,
                        child: _busConnectionTimetableList(),
                      ),
                    )
                  ],
                ))));
  }

  Widget _busConnectionTimetableList() => BlocConsumer(
        bloc: BlocProvider.of<BusConnectionPlanBloc>(context),
        listener: buildUiOnState,
        builder: buildUiOnState,
      );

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

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _buildLoadedContent(List<BusLine> busLine) {
    if (busLine.isNotEmpty) {
      return Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: ListView(
            children: _buildBusLineListWidgets(busLine),
          ));
    } else {
      return Center(
        child: Text(_loc.bus_connection_bus_connections_not_available),
      );
    }
  }

  Widget _getErrorContent() => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _loc.bus_connection_loading_error,
            textAlign: TextAlign.center,
          ),
        ),
      );

  List<Widget> _buildBusLineListWidgets(List<BusLine> busLineItems) {
    final widgetList = <Widget>[];
    widgetList.addAll(_buildBusLineGroup(busLineItems));
    return widgetList;
  }

  Widget setupAlertDialogContainer(
          BuildContext context, List<BusLineInfo> busLineInfo) =>
      SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: FittedBox(
              child: DataTable(
            columnSpacing: 10,
            horizontalMargin: 5,
            columns: [
              DataColumn(
                label: Text(
                  _loc.bus_connection_station,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  _loc.bus_connection_arrival,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  _loc.bus_connection_departure,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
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

  Future<Widget> _buildPopupDialog(
      BuildContext context, BusLine busLine) async {
    final List<BusLineInfo> busLineInfo =
        await BusConnectionService.fetchBusLineInfo(busLine.data);
    if (busLineInfo != null && busLineInfo.isNotEmpty) {
      return showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(
                  '${_loc.bus_connection_dialog_travel_information} - ${busLine.line} (${dateFormat.format(busLine.departure)})',
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                content: Container(
                    child: setupAlertDialogContainer(context, busLineInfo)),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      _loc.bus_connection_dialog_travel_information_close,
                    ),
                  ),
                ],
              ));
    } else {
      return showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(
                    '${_loc.bus_connection_dialog_travel_information} - ${busLine.line} (${dateFormat.format(busLine.departure)})',
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                content: Text(
                  _loc.bus_connection_dialog_travel_information_no_data,
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      _loc.bus_connection_dialog_travel_information_close,
                    ),
                  ),
                ],
              ));
    }
  }

  List<Widget> _buildBusLineGroup(List<BusLine> busLineList) {
    final widgetList = <Widget>[];
    widgetList.add(Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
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
          margin: const EdgeInsets.only(left: 4, right: 4, bottom: 1),
          elevation: 2,
          child: Container(
            decoration: const BoxDecoration(color: Colors.white),
            child: ListTile(
              dense: true,
              trailing: IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: () async {
                  await _buildPopupDialog(context, busLine);
                },
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 0),
              ),
              title: Text(
                  '${dateFormat.format(busLine.departure)}     ${busLine.line}',
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)),
              subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 0),
                        child: Text(
                            ((busLine.delay > 0) ? ' +' : '') +
                                ((busLine.delay < 0) ? ' -' : '') +
                                ((busLine.delay != 0)
                                    ? busLine.delay.toString()
                                    : '     '),
                            style: TextStyle(
                                fontSize: 13,
                                color: (busLine.delay > 0)
                                    ? Colors.red
                                    : Colors.green),
                            overflow: TextOverflow.ellipsis),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.only(left: 46),
                          child: const Icon(
                            Icons.arrow_right_alt,
                            color: Colors.black38,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.only(left: 0),
                          child: Text(' ${busLine.to} ',
                              style: const TextStyle(fontSize: 15),
                              overflow: TextOverflow.visible,
                              softWrap: false),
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
