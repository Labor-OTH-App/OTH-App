import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';

class NotificationsScreen extends StatelessWidget {
  static const routeName = '/notifications-screen';

  const NotificationsScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.notifications_title.toUpperCase())),
      body: BlocBuilder(
        bloc: BlocProvider.of<PushNotificationBloc>(context),
        builder: (context, state) => Column(
          children: [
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
                    ? _Error(state.message)
                    : _SelectTopicsWidget(
                        (state as PushNotificationState).topics,
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _SelectTopicsWidget extends StatelessWidget {
  final List<PushNotificationTopic> _topics;

  const _SelectTopicsWidget(this._topics);

  @override
  Widget build(BuildContext context) => Column(
        children: _topics
            .map(
              (topic) => CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  PushNotificationTopic.getLocalizedTopicByKey(
                    context,
                    topic.key,
                  ),
                ),
                value: topic.subscribed,
                activeColor: Colors.grey,
                checkColor: Colors.white,
                onChanged: (value) {
                  BlocProvider.of<PushNotificationBloc>(context).add(
                    UpdateTopic(
                      PushNotificationTopic.from(
                        topic,
                        subscribed: value,
                      ),
                    ),
                  );
                },
              ),
            )
            .toList(),
      );
}

class _Error extends StatelessWidget {
  final String _text;

  const _Error(this._text);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
