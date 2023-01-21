import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

class FacultySelection extends StatelessWidget {
  final String newFaculty;
  final ValueChanged<String> setNewFaculty;

  const FacultySelection({
    Key key,
    @required this.newFaculty,
    @required this.setNewFaculty,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    final config = Provider.of<Config>(context, listen: false);
    unawaited(config.loadFaculties(context));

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
                      Text(
                        loc.faculty_selection_loading,
                        style: const TextStyle(fontSize: 18),
                      )
                    ],
                  )
                : Card(
                    elevation: 2,
                    color: Theme.of(context).colorScheme.secondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Text(loc.faculty_selection_hint),
                        items: config.faculties
                            .map(
                              (faculty) => DropdownMenuItem<String>(
                                value: faculty['id'],
                                child: Text(
                                  faculty['name'],
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: setNewFaculty,
                        value: newFaculty,
                        style:
                            const TextStyle(fontSize: 15, color: Colors.black),
                      ),
                    ),
                  ),
          )
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('newFaculty', newFaculty))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'setNewFaculty',
          setNewFaculty,
        ),
      );
  }
}
