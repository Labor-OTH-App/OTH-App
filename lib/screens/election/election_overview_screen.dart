import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
      body: new GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(new FocusNode());
        },
        child: SingleChildScrollView(//
          child: Container(
            // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: <Widget>[
                  Container(
                    child: _electionOverviewGeneralInfoWidget()
                  ),
              ]
            )
          )
        )
      )
    );
  }

  int _getCurrentYear() {
    DateTime now = DateTime.now();
    return now.year;
  }

  Widget _appBarView() => AppBar(
    title: Text("HOCHSCHULWAHLEN " + _getCurrentYear().toString()),
    centerTitle: true,
  );

  Widget _buildTitle(String text, double height, double paddingTop, double paddingBottom, [StatelessWidget leftIcon, StatelessWidget rightIcon]) {
    return Padding(
      padding: EdgeInsets.only(top: paddingTop, left: 14.0, right: 14.0, bottom: paddingBottom),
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
            //_buildCalendarTitleArrow(Icons.arrow_back_ios, "Einen Monat zurück"),
            _getPaddingForIcon(10, 0, leftIcon),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    letterSpacing: 1.2)
              ),
            ),
            _getPaddingForIcon(0, 10, rightIcon),
          ],
        ),
      ),
    );
  }

  Widget _getPaddingForIcon(double leftPadding, double rightPadding, [StatelessWidget icon]) {
    return Padding(
      padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
      child: icon
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.only(top: 130.0, left: 12.0, right: 12.0),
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
      child:Card(
        elevation:4,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Column(
                    children: <Widget>[
                      _buildText("Zeitraum: __ bis __"),
                      _buildText("Briefwahlen"),
                      _buildDivider(),
                      Row(
                          children: <Widget>[
                            _buildText("Verfügbare Stimmen:", const EdgeInsets.only(bottom: 5.0, left: 30.0),),
                            Expanded(
                                child: Text("")
                            )
                          ],
                          mainAxisAlignment: MainAxisAlignment.center
                      ),
                      _buildBoxComponent(),
                      _buildDivider(),
                    ]
                ),

              ),
                _buildForwardingButton("Wie könnt ihr wählen?", () => {}),
                _buildForwardingButton("Was könnt ihr wählen?", () => {}),
                _buildForwardingButton("Org. Stud. Mitbestimmung", () => {}),
                Divider(
                    height: 15,
                    thickness: 3,
                    indent: 8,
                    endIndent: 8,
                    color: Colors.transparent
                ),
              ],
          )
      ),
      ),
    );
  }

  Widget _buildColumn(var widgets) {
    var rows = <Row>[];
    for (var widget in widgets) {
        rows.add(Row(
          children: <Widget>[
            widget
          ],
          crossAxisAlignment: CrossAxisAlignment.start,
        ));
    }
    return Column(
      children: rows,
      crossAxisAlignment: CrossAxisAlignment.start,
    );
  }

  Widget _buildBoxComponent() { // Ticking box for "Stimmen"

    // Todo: Load election data from backend
    var electionEntries = Map();
    electionEntries.putIfAbsent("Senat", () => 2);
    electionEntries.putIfAbsent("Fakultätsrat", () => 4);
    electionEntries.putIfAbsent("Konvent", () => 16);
    return Row(
      children: <Widget>[
            Expanded(child: Row(
              children: <Widget>[
                _buildColumn(electionEntries.entries.map((e) => _buildText(e.value.toString())).toList()),
                _buildColumn(electionEntries.entries.map((e) => _buildText(" x")).toList()),
                _buildColumn(electionEntries.entries.map((e) => Container(
                  padding: const EdgeInsets.only(bottom: 6.0, left: 5.0),
                  child: ImageIcon(AssetImage("assets/icons/election/check_box.png"), size:15.0)
                  ))),
                _buildColumn(electionEntries.entries.map((e) => _buildText(e.key, const EdgeInsets.only(bottom: 5.0, left: 5.0))).toList())
              ],
                mainAxisAlignment: MainAxisAlignment.center
            )),
            Expanded(child: Text(""))
            ],
        );
  }

  Widget _buildDivider() {
    return Divider(
        height: 5,
        thickness: 3,
        indent: 8,
        endIndent: 8,
        color: Colors.grey
    );
  }

  Widget _buildText(String text, [EdgeInsetsGeometry padding]) { // Text used in Allgemeine Informationen
    return Padding(
      padding: padding != null ? padding : const EdgeInsets.only(bottom: 5.0),
      child: Text(
          text,
          //overflow: TextOverflow.ellipsis,
          //textAlign: TextAlign.center
    ));
  }

  Widget _buildForwardingButton(String buttonText, Function onPressed) {
    return Row(
      children: <Widget>[
        Expanded(
          flex: 2,
          child:  Padding(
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
                  height: 40,
                  child: Padding(
                    padding: const EdgeInsets.all(2.5),
                    child: Row(
                      children: <Widget>[
                        IconButton(icon:  Icon(Icons.arrow_forward_ios), color:Colors.transparent, onPressed: () => {}), //TODO: Tooltip check
                        Expanded(
                          child: Text(
                            buttonText,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                letterSpacing: 1.0,
                                fontSize: 16,
                                fontWeight: FontWeight.normal
                            ),
                          ),
                        ),
                        IconButton(
                            icon:  Icon(Icons.arrow_forward_ios),
                            padding: EdgeInsets.only(top: 2, left:20, bottom: 2),
                            color:Colors.white,
                            tooltip: buttonText, //TODO: Tooltip check
                            onPressed: () => onPressed
                        )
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

  Widget _electionOverviewGeneralInfoWidget() {
    return Stack(
      children: <Widget>[
        _buildBody(),
        _buildTitle("Kandidat:innen für die Gremien", 53.0, 20.0, 0.0,
            Icon(Icons.info,
                size: 30.0,
                color:Colors.white),
            IconButton(
                icon:  Icon(Icons.arrow_forward_ios),
                padding: EdgeInsets.only(top: 2, left:20, bottom: 2),
                color:Colors.white,
                tooltip: "Kandidat:innen für die Gremien", //TODO: Tooltip check
                onPressed: () => {})),
        _buildTitle("Allgemeine Informationen", 45.0, 90.0, 0.0,
            Icon(Icons.info, size: 30.0, color:Colors.white),
            Icon(Icons.info, size: 30.0, color:Colors.transparent))
      ],
    );
  }

}