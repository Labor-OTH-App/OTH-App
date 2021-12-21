import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/election_informations/election_informations_helper.dart';

class ElectionInformationScreen extends StatefulWidget {
  static const routeName = "/election_information_screen";

  @override
  State<StatefulWidget> createState() => _ElectionInformationScreenState();
}

class _ElectionInformationScreenState extends State<ElectionInformationScreen> {
  String _type = "Senat";
  String _whatTo = "";
  bool _bool = false;

  _ElectionInformationScreenState() {
    //
  }

  @override
  void initState() {
    super.initState();
  }

  Widget build(BuildContext context) {
    if (this.mounted && _bool == false) {
      ElectionInformationsHelper.getTextFor(_type).then((val) =>
          setState(() {
            _whatTo = val;
            _bool = true;
          }));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('WAS KÖNNT IHR WÄHLEN?'),
      ),
      body: new GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(new FocusNode());
        },
        child: SingleChildScrollView(
            child: Container(
          // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
          height: MediaQuery.of(context).size.height -
              AppBar().preferredSize.height -
              MediaQuery.of(context).padding.top,
          width: MediaQuery.of(context).size.width,
          child: _getLoadedContent(_type),
        )),
      ),
    );
  }

  Widget _getLoadedContent(String type) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.only(top: 12, left: 6, right: 6, bottom: 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: (MediaQuery.of(context).size.width - 45) / 3,
              child: TextButton(
                style: ButtonStyle(
                  foregroundColor: type == "Senat"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black54),
                  backgroundColor: type == "Senat"
                      ? MaterialStateProperty.all<Color>(Colors.black)
                      : MaterialStateProperty.all<Color>(Colors.white),
                  overlayColor: type == "Senat"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black),
                ),
                onPressed: () {
                  type = "Senat";
                  setState(() {
                    this._type = type;
                    this._bool = false;
                  });
                },
                child: Text('Senat'),
              ),
            ),
            Container(
              width: (MediaQuery.of(context).size.width - 45) / 3,
              child: TextButton(
                style: ButtonStyle(
                  foregroundColor: type == "Konvent"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black54),
                  backgroundColor: type == "Konvent"
                      ? MaterialStateProperty.all<Color>(Colors.black)
                      : MaterialStateProperty.all<Color>(Colors.white),
                  overlayColor: type == "Konvent"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black),
                ),
                onPressed: () {
                  type = "Konvent";
                  setState(() {
                    this._type = type;
                    this._bool = false;
                  });
                },
                child: Text('Konvent'),
              ),
            ),
            Container(
              width: (MediaQuery.of(context).size.width - 45) / 3,
              child: TextButton(
                style: ButtonStyle(
                  foregroundColor: type == "Fakultätsrat"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black54),
                  backgroundColor: type == "Fakultätsrat"
                      ? MaterialStateProperty.all<Color>(Colors.black)
                      : MaterialStateProperty.all<Color>(Colors.white),
                  overlayColor: type == "Fakultätsrat"
                      ? MaterialStateProperty.all<Color>(Colors.white)
                      : MaterialStateProperty.all<Color>(Colors.black),
                ),
                onPressed: () {
                  type = "Fakultätsrat";
                  setState(() {
                    this._type = type;
                    this._bool = false;
                  });
                },
                child: Text('Fakultätsrat'),
              ),
            ),
          ],
        ),
      ),
      Expanded(
          child: new GestureDetector(
              child: Card(
                  elevation: 5,
                  margin: const EdgeInsets.all(15.0),
                  shadowColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0)),
                  child: SingleChildScrollView(
                      child: Column(children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      verticalDirection: VerticalDirection.down,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: EdgeInsets.only(
                                    left: 10.0, top: 8.0, bottom: 8.0),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.max,
                                        children: [Text(_whatTo)],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ])))))
    ]);
  }
}
