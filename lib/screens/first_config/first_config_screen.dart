import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/faculty/faculty_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/helpers/data_helper.dart';
import 'package:oth_app/main.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection.dart';
import 'package:provider/provider.dart';

class FirstConfigScreen extends StatefulWidget {
  const FirstConfigScreen({Key key}) : super(key: key);

  static const routeName = '/first-config-screen';

  @override
  State<FirstConfigScreen> createState() => _FirstConfigScreenState();
}

class _FirstConfigScreenState extends State<FirstConfigScreen> {
  AppLocalizations _loc;
  String _newFaculty;

  void _setNewFaculty(String newFaculty) {
    setState(() {
      _newFaculty = newFaculty;
    });
  }

  Future<void> _showAlertDialog(
    BuildContext context,
    String title,
    String description,
  ) async =>
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(
            description,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(_loc.first_config_dialog_okay),
            )
          ],
        ),
      );

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), () {
      final title = _loc.first_config_title;
      final description = _loc.first_config_description;

      unawaited(_showAlertDialog(context, title, description));
    });
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      body: Container(
        margin: const EdgeInsets.only(top: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/images/othr_logo.png',
              height: 250,
              width: 250,
              semanticLabel: 'OTH Logo',
            ),
            FacultySelection(
              newFaculty: _newFaculty,
              setNewFaculty: _setNewFaculty,
            ),
            const SizedBox(height: 45),
            Consumer<Config>(
              builder: (ctx, config, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Colors.black26,
                          offset: Offset(0, 5),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    height: 65,
                    width: 65,
                    child: IconButton(
                      icon: Image.asset('assets/icons/enter.png'),
                      iconSize: 35,
                      tooltip: _loc.first_config_btn_tooltip_next,
                      onPressed: () async {
                        if (_newFaculty == null) {
                          final title = _loc.first_config_error;
                          final description = _loc.first_config_dropdown_hint;
                          unawaited(
                            _showAlertDialog(context, title, description),
                          );
                        } else {
                          await config.storeFacultyConfigData(_newFaculty);

                          if (mounted) {
                            BlocProvider.of<FacultyBloc>(context)
                                .add(UpdateFaculty());

                            //Select the new faculty topic for
                            //push notifications
                            BlocProvider.of<PushNotificationBloc>(context).add(
                              UpdateTopic(
                                PushNotificationTopic.forKey(
                                  _newFaculty,
                                  subscribed: true,
                                ),
                              ),
                            );
                            unawaited(loadSelectedFacultyDetails(context));
                            unawaited(
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                HomeScreen.routeName,
                                (route) => false,
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
