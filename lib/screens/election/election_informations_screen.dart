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
  int _selectedIndex = 0;
  List<String> _options = ['Senat', 'Konvent', 'Fakultätsrat'];
  String whatTo = "";

  TextStyle _getColor(bool selected){
    TextStyle textstyle = TextStyle(color: Colors.black54);
    if(selected){
      textstyle = TextStyle(color: Colors.white);
    }
    return textstyle;
  }

  Widget _buildChips() {
    List<Widget> chips = new List();
    TextStyle textStyle = TextStyle(color: Colors.black54);

    for (int i = 0; i < _options.length; i++) {
      ChoiceChip choiceChip = ChoiceChip(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(5.0), bottomLeft: Radius.circular(5.0), topRight: Radius.circular(5.0), bottomRight: Radius.circular(5.0))),
        selected: _selectedIndex == i,
        label: Container(
          width: (MediaQuery.of(context).size.width - 140) / 3,
          child: Text(_options[i], style: _getColor(_selectedIndex == i), textAlign: TextAlign.center)
        ),
        avatar: null,
        elevation: 0,
        pressElevation: 0,
        backgroundColor: Colors.white,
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
          padding: EdgeInsets.symmetric(horizontal: 6),
          child: choiceChip
          )
      );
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
                height: 36,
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

