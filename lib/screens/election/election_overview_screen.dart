import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/election/election_state.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class ElectionOverviewScreen extends StatefulWidget {
  static const routeName = "/election_overview_screen";

  @override
  State<StatefulWidget> createState() {
    return _ElectionOverviewScreenState();
  }
}

class _ElectionOverviewScreenState extends State<ElectionOverviewScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: _appBarView(),
        body: Container(
            // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: Column(children: <Widget>[
              Container(child: _electionOverviewGeneralInfoWidget()),
            ])));
  }

  int _getCurrentYear() {
    DateTime now = DateTime.now();
    return now.year;
  }

  Widget _appBarView() => AppBar(
        title: Text("HOCHSCHULWAHLEN " + _getCurrentYear().toString()),
        centerTitle: true,
      );

  Widget _buildTitle(
      String text, double height, double paddingTop, double paddingBottom,
      [Widget leftIcon, Widget rightIcon]) {
    return Padding(
      padding: EdgeInsets.only(
          top: paddingTop, left: 14.0, right: 14.0, bottom: paddingBottom),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              offset: new Offset(0.0, 5.0),
              blurRadius: 5.0,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            leftIcon,
            Expanded(
                child: Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: Text(text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.normal,
                      letterSpacing: 1.2)),
            )),
            rightIcon,
          ],
        ),
      ),
    );
  }

  Widget _buildBody2() {
    return BlocBuilder(
        bloc: BlocProvider.of<ElectionBloc>(context),
        // ignore: missing_return
        builder: (BuildContext context, ElectionState state) {
          if (state is ElectionUninitialized) {
            return _getLoadingContent();
          } else if (state is ElectionLoading) {
            return _getLoadingContent();
          } else if (state is ElectionLoaded) {
            return _getLoadedContent(state.info);
          } else {
            return _getErrorContent();
          }
        });
  }

  Widget _buildBody() {
    return BlocConsumer(
        bloc: BlocProvider.of<ElectionBloc>(context),
        builder: buildUionState,
        listener: buildUionState);
  }

  Widget buildUionState(BuildContext context, ElectionState state) {
    if (state is ElectionUninitialized) {
      return _getLoadingContent();
    } else if (state is ElectionLoading) {
      return _getLoadingContent();
    } else if (state is ElectionLoaded) {
      return _getLoadedContent(state.info);
    } else {
      return _getErrorContent();
    }
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          "Ups! Es ist leider ein Fehler aufgetreten.\nProbier's später nochmal.",
          textAlign: TextAlign.center),
    );
  }

  Widget _getLoadedContent(ElectionInfo info) {
    return Padding(
        padding: const EdgeInsets.only(top: 126.0, left: 12.0, right: 12.0),
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: new Offset(0.0, 5.0),
                blurRadius: 5.0,
              ),
            ],
          ),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Column(
                  children: <Widget>[
                    _buildText("Zeitraum: 02. Mai bis 16. Mai"),
                    //_buildText("Zeitraum: " + _dateToString(info.startDate) + " bis " + _dateToString(info.endDate)),
                    _buildText("Briefwahlen"),
                    _buildDivider(),
                    Row(children: <Widget>[
                      _buildText(
                        "Verfügbare Stimmen:",
                        const EdgeInsets.only(
                            top: 8.0, bottom: 8.0, left: 30.0),
                      ),
                      Expanded(child: Text(""))
                    ], mainAxisAlignment: MainAxisAlignment.center),
                    _buildBoxComponent(),
                    _buildDivider(),
                    _buildForwardingButton("Wie könnt ihr wählen?", () => {}),
                    _buildForwardingButton("Was könnt ihr wählen?", () => {}),
                    _buildForwardingButton(
                        "Org. Stud. Mitbestimmung", () => {}),
                    Divider(
                        height: 15,
                        thickness: 3,
                        indent: 8,
                        endIndent: 8,
                        color: Colors.transparent),
                  ],
                )),
          ),
        ));
  }

  String _dateToString(DateTime date) {
    DateFormat formatter = DateFormat("dd. LLLL");
    return formatter.format(date);
  }

  Widget _buildColumn(Iterable<Widget> widgets) {
    List<Row> rows = <Row>[];
    for (Widget widget in widgets) {
      rows.add(Row(
        children: <Widget>[widget],
        crossAxisAlignment: CrossAxisAlignment.start,
      ));
    }
    return Column(
      children: rows,
      crossAxisAlignment: CrossAxisAlignment.start,
    );
  }

  // TODO: ggf. rework mit fertiger API
  Widget _buildBoxComponent() {
    // Todo: Load election data from backend
    Map<String, int> electionEntries = Map();
    electionEntries.putIfAbsent("Senat", () => 2);
    electionEntries.putIfAbsent("Fakultätsrat", () => 4);
    electionEntries.putIfAbsent("Konvent", () => 16);
    return Row(
      children: <Widget>[
        Expanded(
            child: Row(children: <Widget>[
          _buildColumn(electionEntries.entries
              .map(
                (e) => _buildText(e.value.toString(),
                    const EdgeInsets.only(bottom: 5.0, left: 13.0)),
              )
              .toList()),
          _buildColumn(
              electionEntries.entries.map((e) => _buildText(" x")).toList()),
          _buildColumn(electionEntries.entries.map((e) => Container(
              padding:
                  const EdgeInsets.only(bottom: 5.0, left: 5.0, right: 5.0),
              child: ImageIcon(
                  AssetImage("assets/icons/election/vote_checkbox.png"),
                  size: 18.0)))),
          _buildColumn(electionEntries.entries
              .map((e) => _buildText(
                  e.key, const EdgeInsets.only(bottom: 5.0, left: 5.0)))
              .toList())
        ], mainAxisAlignment: MainAxisAlignment.center)),
        Expanded(child: Text(""))
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
        padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
        child: Divider(
            height: 5,
            thickness: 3,
            indent: 8,
            endIndent: 8,
            color: Colors.grey));
  }

  Widget _buildText(String text, [EdgeInsetsGeometry padding]) {
    // Text used in Allgemeine Informationen
    return Padding(
        padding: padding != null ? padding : const EdgeInsets.only(bottom: 5.0),
        child: Text(text));
  }

  Widget _buildForwardingButton(String buttonText, Function onPressed) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(top: 10, left: 8, right: 8),
            child: InkWell(
              onTap: () => onPressed,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      offset: new Offset(0.0, 5.0),
                      blurRadius: 5.0,
                    ),
                  ],
                ),
                height: 48,
                child: Row(
                  children: <Widget>[
                    IconButton(
                        icon: Icon(Icons.arrow_forward_ios),
                        color: Colors.transparent,
                        onPressed: () => {},
                        tooltip: buttonText),
                    Expanded(
                      child: Text(
                        buttonText,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1.0,
                            fontSize: 15,
                            fontWeight: FontWeight.normal),
                      ),
                    ),
                    IconButton(
                        icon: Icon(Icons.arrow_forward_ios),
                        //padding: EdgeInsets.only(top: 2, left:20, bottom: 2),
                        padding: EdgeInsets.only(left: 20),
                        color: Colors.white,
                        tooltip: buttonText,
                        onPressed: () => onPressed)
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _getPaddingForIcon(double leftPadding, double rightPadding,
      [StatelessWidget icon]) {
    return Padding(
        padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
        child: icon);
  }

  Widget _electionOverviewGeneralInfoWidget() {
    return Stack(
      children: <Widget>[
        _buildBody(),
        //_getLoadedContent(new ElectionInfo(DateTime.now(), DateTime.now())),
        _buildTitle(
            "Kandidat:Innen für die Gremien",
            53.0,
            20.0,
            0.0,
            _getPaddingForIcon(
                10,
                0,
                ImageIcon(AssetImage("assets/icons/election/candidates.png"),
                    size: 27.0, color: Colors.white)),
            _getPaddingForIcon(
                0,
                0,
                IconButton(
                    icon: Icon(Icons.arrow_forward_ios),
                    padding: EdgeInsets.only(top: 2, left: 20, bottom: 2),
                    color: Colors.white,
                    tooltip: "Kandidat:Innen für die Gremien",
                    //TODO: Tooltip check
                    onPressed: () => {}))),
        _buildTitle(
            "Allgemeine Informationen",
            45.0,
            90.0,
            0.0,
            _getPaddingForIcon(
                10, 0, Icon(Icons.info, size: 30.0, color: Colors.white)),
            _getPaddingForIcon(
                0, 10, Icon(Icons.info, size: 30.0, color: Colors.transparent)))
      ],
    );
  }
}
