import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:oth_app/helpers/election_informations/election_informations_helper.dart';

class ElectionInformationsScreen extends StatefulWidget {
  static const routeName = "/election_informations_screen";

  @override
  State<StatefulWidget> createState() => _ElectionInformationsScreenState();
}

class _ElectionInformationsScreenState
    extends State<ElectionInformationsScreen> {

  int _selectedIndex = 0;
  List<String> _options = ['Senat', 'Konvent', 'Fakultätsrat'];
  String whatTo = "";

  Widget _buildChips() {
    List<Widget> chips = new List();

    for (int i = 0; i < _options.length; i++) {
      ChoiceChip choiceChip = ChoiceChip(
        selected: _selectedIndex == i,
        label: Container(
          width: 83,
          height: 40,
          child: Text(_options[i], style: TextStyle(color: Colors.white), textAlign: TextAlign.center)
        ),
        avatar: null,
        elevation: 10,
        pressElevation: 5,
        backgroundColor: Colors.black54,
        selectedColor: Colors.black,
        onSelected: (bool selected) {
          setState(() {
            if (selected) {
              _selectedIndex = i;
            }
          });
        },
      );

      chips.add(Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: choiceChip
      ));
    }

    ElectionInformationsHelper.getTextFor(_options[_selectedIndex]).then((val) => setState(()
    {
      whatTo = val;
    }));

    return ListView(
      // This next line does the trick.
      scrollDirection: Axis.horizontal,
      children: chips,
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('WAS KÖNNT IHR WÄHLEN?'),
      ),
      body: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: <Widget>[
              Container(
                height: 30,
                child: _buildChips(),
              ),
              Container(
                height: 70,
                padding: EdgeInsets.only(top: 16.0),
                child: Text( whatTo)
              )
            ],
          )
      ),
    );
  }
}

