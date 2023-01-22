import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/election_informations/election_information_helper.dart';

AppLocalizations _loc;

enum ElectionType {
  senate,
  convention,
  facultyCouncil,
}

class ElectionInformationScreen extends StatefulWidget {
  const ElectionInformationScreen({Key key}) : super(key: key);

  static const routeName = '/election_information_screen';

  @override
  State<StatefulWidget> createState() => _ElectionInformationScreenState();
}

class _ElectionInformationScreenState extends State<ElectionInformationScreen> {
  _ElectionInformationScreenState();
  ElectionType _type = ElectionType.senate;
  String _whatTo = '';
  bool _bool = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    if (mounted && _bool == false) {
      unawaited(
        getTextFor(_type).then(
          (val) => setState(() {
            _whatTo = val;
            _bool = true;
          }),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_loc.election_informations_title.toUpperCase()),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: SingleChildScrollView(
          child: SizedBox(
            // Display height - height of the appbar - height of the status bar
            // of the mobile phone. This is done to only allow scrolling
            // when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: _getLoadedContent(_type),
          ),
        ),
      ),
    );
  }

  Widget _getLoadedContent(ElectionType type) => Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 12, left: 6, right: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == ElectionType.senate
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == ElectionType.senate
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == ElectionType.senate
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () => setState(() {
                      _type = ElectionType.senate;
                      _bool = false;
                    }),
                    child: Text(_loc.election_informations_senate),
                  ),
                ),
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == ElectionType.convention
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == ElectionType.convention
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == ElectionType.convention
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () => setState(() {
                      _type = ElectionType.convention;
                      _bool = false;
                    }),
                    child: Text(_loc.election_informations_convention),
                  ),
                ),
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == ElectionType.facultyCouncil
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == ElectionType.facultyCouncil
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == ElectionType.facultyCouncil
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () => setState(() {
                      _type = ElectionType.facultyCouncil;
                      _bool = false;
                    }),
                    child: Text(_loc.election_informations_faculty_council),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              child: Card(
                elevation: 5,
                margin: const EdgeInsets.all(15),
                shadowColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 10,
                                    top: 8,
                                    bottom: 8,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[Text(_whatTo)],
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
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      );
}
