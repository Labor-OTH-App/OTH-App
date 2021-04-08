import 'dart:async';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_state.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';
import 'package:oth_app/widgets/bus_connection/bus_line_list.dart';
import 'package:oth_app/widgets/bus_connection/bus_start_location_selection.dart';
import 'package:oth_app/widgets/loading_indicator.dart';



class BusConnectionOverviewScreen extends StatefulWidget {
  static const routeName = "/bus-connection-overview-screen";

  @override
  State<StatefulWidget> createState() {
    return _BusConnectionOverviewScreenState();
  }
}

class _BusConnectionOverviewScreenState extends State<BusConnectionOverviewScreen> {
  Completer<void> _refreshCompleter;
  DateFormat dateFormat = DateFormat("HH:mm");

  PageController _pageController = PageController();

  // Made the CanteenSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget busStartLocationSelection =  Container(
    child: BusStartLocationSelection(),
    margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
  );

  final Widget busStartLocationSelection1 =
  Container(
    child: Row(
      children: [
        BusStartLocationSelection(),
      ],
    ),
  );

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
  }

  /*body: new RefreshIndicator(
      color: Theme.of(context).primaryColor,
      child: _feedItemsListView(),
      onRefresh: _refresh,
    ), */



  Future _refresh() async {
    log('refresh');
    BlocProvider.of<BusConnectionPlanBloc>(context).add(InitBusConnectionPlan(
    ));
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
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
          child: Column(
            children: <Widget> [
              busStartLocationSelection,
              Expanded(
                child: new RefreshIndicator(
                  color: Theme.of(context).primaryColor,
                  child: _jobItemsListView(),
                  onRefresh: _refresh,
              ),
              )
            ],
          )
        )
      )
    );
  }

  Widget _jobItemsListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<BusConnectionPlanBloc>(context),
      listener: buildUiOnState,
      builder: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, BusConnectionPlanState state) {
    if (state is BusConnectionPlanUninitialized) {
      log('BusConnectionPlanUninitialized');
      return _getLoadingContent();
    }
    else if (state is BusConnectionPlanLoading) {
      log('BusConnectionPlanLoading');
      return _getLoadingContent();
    }
    else if (state is BusConnectionPlanLoaded) {
      log('BusConnectionPlanLoaded');
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _buildLoadedContent(state.busLine);

    }
    else if (state is BusConnectionPlanLoadingError) {
      log('BusConnectionPlanLoadingError');
      return _getErrorContent();
    }
    else {
      log('LAST _getLoadingContent');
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
          "Ups! Es ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?",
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
        decoration: new BoxDecoration(color: Colors.white),
        child: ListTile(
          dense: true,
          title: Text(
              dateFormat.format(busLine.departure) + "     " + busLine.line,
              style: TextStyle(
                  color: Theme.of(context).primaryColor,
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
                      child: Text('➔ ' + busLine.to,
                          style: TextStyle(fontSize: 15),
                          overflow: TextOverflow.ellipsis),
                      padding: EdgeInsets.only(left: 50),
                    ),
                  )
                ],
              )),
          // subtitle: Padding(padding: EdgeInsets.only(top: 10),  Text("➔ "+busLine.to,  style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal )),
          // contentPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
        ),
      ),
    )));
    return widgetList;
  }



}
