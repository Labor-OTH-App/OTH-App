import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_bloc.dart';
import 'package:oth_app/blocs/push_notification/push_notification_event.dart';
import 'package:oth_app/blocs/push_notification/push_notification_state.dart';
import 'package:oth_app/models/push_notification/push_notification_topic.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class NotificationsScreen extends StatelessWidget {
  static const routeName = "/notifications-screen";

  const NotificationsScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Provider.of<LanguagesService>(context).isGermanOn ? const Text ("Benachrichtigungen") : const Text("Notifications"),
      ),
      body: BlocBuilder(
          bloc: BlocProvider.of<PushNotificationBloc>(context),
          builder: (context, PushNotificationState state) {
            return Column(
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
                        : _SelectTopicsWidget(state.topics),
                  ),
                )
              ],
            );
          }),
    );
  }
}

class _SelectTopicsWidget extends StatelessWidget {
  final List<PushNotificationTopic> _topics;

  const _SelectTopicsWidget(this._topics);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: _topics.map((topic) {
        return CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(topic.name),
          value: topic.subscribed,
          activeColor: Colors.grey,
          checkColor: Colors.white,
          onChanged: (bool value) {
            BlocProvider.of<PushNotificationBloc>(context).add(UpdateTopic(
                PushNotificationTopic.from(topic, subscribed: value)));
          },
        );
      }).toList(),
    );
  }
}

class _Error extends StatelessWidget {
  final String _text;

  const _Error(this._text);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          Provider.of<LanguagesService>(context).isGermanOn ? "Fehler!" : "Error",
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
