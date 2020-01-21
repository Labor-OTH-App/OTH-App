import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:oth_app/models/event.dart';
import 'package:share/share.dart';

class EventDetailScreen extends StatefulWidget {
  static const routeName = '/event-details';

  final Event event;

  EventDetailScreen({@required this.event});

  @override
  _EventDetailScreenState createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {

  void _showNotificationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return MyDialog(event: widget.event,);
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
//          SliverAppBar(
//            title: Text(widget.event.name),
//            // todo: event put in real name
//            backgroundColor: Theme.of(context).primaryColor,
//            floating: false,
//            pinned: true,
//            snap: false,
//          ),
          SliverPersistentHeader(
            pinned: true,
            floating: false,
            delegate: EventDetailPageHeader(minExtent: 90.0, maxExtent: 260.0, event: widget.event),
          ),
//          SliverList(
//            delegate: SliverChildListDelegate(
//              [
//                Container(
//                  color: Theme.of(context).primaryColor,
//                  child: Column(
//                    children: <Widget>[
//                      Container(
//                        height: 60,
//                        child: ListTile(
//                          leading: Icon(
//                            Icons.access_time,
//                            color: Colors.white,
//                          ),
//                          //todo: event time
//                          title: Text(
//                            widget.event.startDate.toIso8601String(),
//                            style:
//                                TextStyle(color: Colors.white, fontSize: 20.0),
//                          ),
//                          onTap: () {
//                            // Add your onTap code here!
//                          },
//                        ),
//                      ),
//                      Container(
//                        height: 60,
//                        child: ListTile(
//                          leading: Icon(
//                            Icons.location_on,
//                            color: Colors.white,
//                          ),
//                          //todo: event location
//                          title: Text(
//                            widget.event.location,
//                            style:
//                                TextStyle(color: Colors.white, fontSize: 20.0),
//                          ),
//                          onTap: () {
//                            // Add your onTap code here!
//                          },
//                        ),
//                      ),
//                      Container(
//                        height: 60,
//                        child: ListTile(
//                          leading: Icon(
//                            Icons.person_outline,
//                            color: Colors.white,
//                          ),
//                          //todo: event contact
//                          title: Text(
//                            widget.event.organizer.name,
//                            style:
//                                TextStyle(color: Colors.white, fontSize: 20.0),
//                          ),
//
//                          onTap: () {
//                            // Add your onTap code here!
//                          },
//                        ),
//                      ),
//                    ],
//                  ),
//                ),
//              ],
//            ),
//          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                ListTile(
                  title: Text(widget.event.description),
                ),
                ListTile(
                  title: Text(
                      'BeispielText: Du hast deine Veranstaltung über alle möglichen Social Media Kanäle geteilt. Jedem den du kennst davon erzählt und Pressemitteilungen zu deinem Event verschickt. Das heißt, potentiellen Ticketkäufer klicken gerade auf die Links zu deiner Event-Webseite oder gehen auf die Suche nach deinem Event im World Wide Web.Wie das Sprichwort so schön sagt, hat man nur eine Chance für den ersten Eindruck. Und das gilt auch für deinen Online-Auftritt! Wie deine Event-Webseite aussieht, wie intuitiv sie zu bedienen ist und wie einfach potentielle Ticketkäufer die Informationen finden, ist enorm wichtig.Ich habe mich in den tiefen des Internets auf die Suche nach wirklich gelungenen Event-Webseiten gemacht und bin fündig geworden! Hier sind 7 Beispiele wie wunderschöne Event-Webseiten aussehen können und was du mit dem Eventbrite Ticketshop Design alles schönes zaubern kannst!'
                      'Du hast deine Veranstaltung über alle möglichen Social Media Kanäle geteilt. Jedem den du kennst davon erzählt und Pressemitteilungen zu deinem Event verschickt. '),
                ),
                ListTile(
                  title: Text(
                      'Du hast deine Veranstaltung über alle möglichen Social Media Kanäle geteilt. Jedem den du kennst davon erzählt und Pressemitteilungen zu deinem Event verschickt. Das heißt, potentiellen Ticketkäufer klicken gerade auf die Links zu deiner Event-Webseite oder gehen auf die Suche nach deinem Event im World Wide Web.Wie das Sprichwort so schön sagt, hat man nur eine Chance für den ersten Eindruck. Und das gilt auch für deinen Online-Auftritt! Wie deine Event-Webseite aussieht, wie intuitiv sie zu bedienen ist und wie einfach potentielle Ticketkäufer die Informationen finden, ist enorm wichtig.Ich habe mich in den tiefen des Internets auf die Suche nach wirklich gelungenen Event-Webseiten gemacht und bin fündig geworden! Hier sind 7 Beispiele wie wunderschöne Event-Webseiten aussehen können und was du mit dem Eventbrite Ticketshop Design alles schönes zaubern kannst!'
                      'Du hast deine Veranstaltung über alle möglichen Social Media Kanäle geteilt. Jedem den du kennst davon erzählt und Pressemitteilungen zu deinem Event verschickt. '),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNotificationDialog();
        },
        child: Icon(
          Icons.alarm,
          size: 35,
        ),
        backgroundColor: Theme.of(context).accentColor,
      ),
    );
  }
}

class MyDialog extends StatefulWidget {
  final Event event;

  MyDialog({@required this.event});

  @override
  _MyDialogState createState() => _MyDialogState();
}

class _MyDialogState extends State<MyDialog> {

  TextEditingController _controller;
  int _radioValue = 1;
  String _earlier = '1';
  DateTime _date;
  bool _isButtonDisabled;
  Event _event;
  final _days = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '1');
    _isButtonDisabled = false;
    _event = widget.event;
  }

  void _handleRadioValueChange(int value) {
    setState(() {
      _radioValue = value;
    });
  }

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> _scheduleNotification() async {
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'oth_app_channel_id', 'oth_app', 'OTH-App lokale Benachrichtigungen bei Events',
        importance: Importance.Max, priority: Priority.High, ticker: 'ticker');
    var iOSPlatformChannelSpecifics = IOSNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
        androidPlatformChannelSpecifics, iOSPlatformChannelSpecifics);
    await _flutterLocalNotificationsPlugin.schedule(
        0,
        _event.name,
        'Beginnt am ${_days[_event.startDate.weekday - 1]}, ${_event.startDate.day}.${_event.startDate.month}.${_event.startDate.year} ${_event.startDate.hour == 0
            ? '(ganztägig)'
            : 'um ${_event.startDate.hour}:${_event.startDate.minute == 0
            ? '00'
            : '${_event.startDate.minute}'}'}',
        _date,
        platformChannelSpecifics,
        androidAllowWhileIdle: true,
        payload: _event.toJsonString());
  }

  void _setNotification() {
    int earlier = int.parse(_earlier);
    Duration duration;
    switch(_radioValue) {
      case 0:
        duration = Duration(seconds: earlier);
        break;
      case 1:
        duration = Duration(hours: earlier);
        break;
      case 2:
        duration = Duration(days: earlier);
        break;
      case 3:
        duration = Duration(days: earlier * 7);
        break;
    }
    _date = _event.startDate.subtract(duration);
    _scheduleNotification();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Benachrichtigung setzen'),
      content: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                cursorColor: Theme.of(context).primaryColor,
                decoration: InputDecoration(icon: Icon(Icons.access_alarm)),
                maxLines: 1,
                onChanged: (text) {
                  _earlier = text;
                  setState(() {
                    _isButtonDisabled = !RegExp(r'^[0-9]*$').hasMatch(_earlier) || _earlier.length == 0;
                  });
                },
                onSubmitted: (text) {
                  _earlier = text;
                  if(!_isButtonDisabled)
                    _setNotification();
                },
              ),
            ),
            SizedBox(height: 10.0,),
            RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _radioValue,
              value: 0,
              onChanged: _handleRadioValueChange,
              title: const Text('Minuten vorher'),
            ),
            RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _radioValue,
              value: 1,
              onChanged: _handleRadioValueChange,
              title: const Text('Stunden'),
            ),
            RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _radioValue,
              value: 2,
              onChanged: _handleRadioValueChange,
              title: const Text('Tage'),
            ),
            RadioListTile(
              activeColor: Theme.of(context).primaryColor,
              groupValue: _radioValue,
              value: 3,
              onChanged: _handleRadioValueChange,
              title: const Text('Wochen'),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        FlatButton(
          child: Text('Abbrechen', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FlatButton(
          child: Text('Ok', style: TextStyle(color: _isButtonDisabled ? Colors.grey : Theme.of(context).primaryColor),),
          onPressed: _isButtonDisabled ? null : _setNotification,
        )
      ],
    );
  }
}


class EventDetailPageHeader implements SliverPersistentHeaderDelegate {

  EventDetailPageHeader({this.minExtent, @required this.maxExtent, @required this.event});

  final double minExtent;
  final double maxExtent;
  final Event event;
  final _days = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.black,
      child: ListView(
        children: <Widget>[
          ListTile(
            title: Text(event.name, style: TextStyle(color: Colors.white),),
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.arrow_back, color: Colors.white,),
            ),
            trailing: IconButton(
              onPressed: () => _share(),
              icon: Icon(Icons.share, color: Colors.white,),
            ),
          ),
          ListTile(
            title: Text(_getEventTimespanFormatted(), style: TextStyle(color: Colors.white.withOpacity(titleOpacity(shrinkOffset))),
            ),
            leading: Icon(
              Icons.access_time,
              color: Colors.white.withOpacity(titleOpacity(shrinkOffset)),
            ),
          ),
          ListTile(
            title: Text(event.location, style: TextStyle(color: Colors.white.withOpacity(titleOpacity(shrinkOffset))),),
            leading: Icon(
              Icons.location_on,
              color: Colors.white.withOpacity(titleOpacity(shrinkOffset)),
            ),
          ),
          ListTile(
            title: Text(event.organizer.name, style: TextStyle(color: Colors.white.withOpacity(titleOpacity(shrinkOffset))),),
            leading: Icon(
              Icons.person_outline,
              color: Colors.white.withOpacity(titleOpacity(shrinkOffset)),
            ),
          ),
        ],
      ),
    );
  }

  String _getEventTimespanFormatted() {
    return '${_days[event.startDate.weekday - 1]}, '
        '${event.startDate.day}.'
        '${event.startDate.month}.'
        '${event.startDate.year} '
        '${event.startDate.hour}:'
        '${event.startDate.minute < 10 ? '0' + event.startDate.minute.toString() : event.startDate.minute} - '
        '${event.startDate.day == event.endDate.day ? event.endDate.hour
        : '${event.endDate.day}.${event.endDate.month}. ${event.endDate.hour}'}:'
        '${event.endDate.minute < 10 ? '0' + event.endDate.minute.toString() : event.endDate.minute} Uhr';
  }

  double titleOpacity(double shrinkOffset) {
    return 1.0 - max(0.0, shrinkOffset) / maxExtent;
  }

  Future<void> _share() {
    return Share.share(''
        '*Komm vorbei!*\n\n'
        'Was?\n${event.name}\n\n'
        'Wann?\n${_getEventTimespanFormatted()}\n\n'
        'Wo?\n${event.location}\n\n'
        'Wer?\n${event.organizer.name}\n\n\n'
        'Mehr Infos unter _app deep link_\n'
        'Geteilt über die OTH-App\n'
        'https://play.google.com/store?hl=de', subject: 'OTH-Veranstaltung: ${event.name}');
  }

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }

  @override
  FloatingHeaderSnapConfiguration get snapConfiguration => null;

  @override
  OverScrollHeaderStretchConfiguration get stretchConfiguration => null;
}
