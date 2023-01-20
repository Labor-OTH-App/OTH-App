import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:provider/provider.dart';

class FacultySelectionDialog extends StatefulWidget {
  const FacultySelectionDialog({Key key}) : super(key: key);

  @override
  State<FacultySelectionDialog> createState() => _FacultySelectionDialogState();
}

class _FacultySelectionDialogState extends State<FacultySelectionDialog> {
  String _newFaculty;

  void _setNewFaculty(String newFaculty) {
    setState(() {
      _newFaculty = newFaculty;
    });
  }

  @override
  void initState() {
    super.initState();
    _newFaculty =
        Provider.of<Config>(context, listen: false).getSelectedFaculty();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(loc.faculty_selection_title),
      content: FacultySelection(
        newFaculty: _newFaculty,
        setNewFaculty: _setNewFaculty,
      ),
      actions: <Widget>[
        Consumer<Config>(
          builder: (ctx, config, _) => TextButton(
            child: Text(loc.faculty_selection_okay),
            onPressed: () async {
              await config.storeConfigData(_newFaculty);

              if (!mounted) {
                return;
              }
              BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
              BlocProvider.of<LectureBloc>(context).add(UpdateLecture());
              Navigator.of(context).pop();
            },
          ),
        )
      ],
    );
  }
}
