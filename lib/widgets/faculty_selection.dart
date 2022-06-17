import 'package:flutter/material.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../providers/config.dart';
import '../services/languages_service.dart';

class FacultySelection extends StatelessWidget {
  final String newFaculty;
  final ValueChanged<String> setNewFaculty;

  const FacultySelection(
      {Key key, @required this.newFaculty, @required this.setNewFaculty})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    var config = Provider.of<Config>(context, listen: false);
    config.loadFaculties();

    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7 > 250
          ? 250
          : MediaQuery.of(context).size.width * 0.7,
      height: 75,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          Consumer<Config>(
            builder: (ctx, config, _) => config.faculties.isEmpty
                ? Column(
                    children: <Widget>[
                      LoadingIndicator(context).get(),
                      const SizedBox(height: 10),
                      const Text("Lade Fakultäten..", style: TextStyle(fontSize: 18))
                    ],
                  )
                : Card(
                    elevation: 2,
                    color: Theme.of(context).colorScheme.secondary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint:  Text(
                          Provider.of<LanguagesService>(context).isGermanOn ?"FAKULTÄTEN": "FACULTIES",
                        ),
                        items: config.faculties.map((faculty) {
                          return DropdownMenuItem<String>(
                            value: faculty["id"],
                            child: Text(
                              faculty["name"],
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setNewFaculty(value);
                        },
                        value: newFaculty,
                        style: const TextStyle(fontSize: 15, color: Colors.black),
                      ),
                    ),
                  ),
          )
        ],
      ),
    );
  }
}
