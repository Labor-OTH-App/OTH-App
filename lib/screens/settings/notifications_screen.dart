import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key key}) : super(key: key);

  static const routeName = '/notifications-screen';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.notifications_title.toUpperCase())),
      body: SingleChildScrollView(
        child: BlocBuilder(
          bloc: BlocProvider.of<PushNotificationBloc>(context),
          builder: (context, state) => Column(
            children: <Widget>[
              Visibility(
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                visible: state is PushNotificationLoading,
                child: const LinearProgressIndicator(
                  backgroundColor: Colors.grey,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: state is PushNotificationLoadingError
                      ? const _Error('Push notification failed')
                      : state is PushNotificationLoaded
                          ? _SelectTopicsWidget(
                              state.topics,
                            )
                          : const CircularProgressIndicator(),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectTopicsWidget extends StatelessWidget {
  const _SelectTopicsWidget(this._topics);

  final List<PushNotificationTopic> _topics;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _topics.map((topic) {
        return CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            PushNotificationTopic.getLocalizedTopic(
              context,
              topic.topicEnum,
            ),
          ),
          value: topic.subscribed,
          activeColor: Colors.black,
          checkColor: Colors.white,
          onChanged: (value) {
            BlocProvider.of<PushNotificationBloc>(context).add(
              UpdateTopic(
                PushNotificationTopic.from(topic, subscribed: value),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this._text);

  final String _text;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          loc.notifications_error,
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: Theme.of(context).textTheme.headlineLarge.fontSize,
            fontWeight: Theme.of(context).textTheme.headlineLarge.fontWeight,
          ),
          textAlign: TextAlign.left,
        ),
        Text(
          _text,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
          textAlign: TextAlign.left,
        ),
      ],
    );
  }
}
