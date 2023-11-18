import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/faculty/faculty_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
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
  String _oldFaculty;

  @override
  void initState() {
    super.initState();
    _newFaculty = Provider.of<Config>(context, listen: false).selectedFaculty;
    _oldFaculty = _newFaculty;
  }

  void _setNewFaculty(String newFaculty) {
    setState(() {
      _newFaculty = newFaculty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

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
              await config.storeFacultyConfigData(_newFaculty);

              if (mounted) {
                BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
                BlocProvider.of<FacultyBloc>(context).add(UpdateFaculty());
                // Update the faculty-specific push notifications
                BlocProvider.of<PushNotificationBloc>(context).add(
                  UpdateAllTopics(
                    List.of({
                      PushNotificationTopic.forKey(
                        _newFaculty,
                        subscribed: true,
                      ),
                      PushNotificationTopic.forKey(
                        _oldFaculty,
                        subscribed: false,
                      ),
                    }),
                  ),
                );
                _oldFaculty = _newFaculty;
                Navigator.of(context).pop();
              }
            },
          ),
        )
      ],
    );
  }
}
