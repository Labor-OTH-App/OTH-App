import 'dart:io';

import 'package:add_2_calendar/add_2_calendar.dart' as add2;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:share/share.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

class EventDetailScreen extends StatefulWidget {
  static const routeName = '/event-details-screen';

  final Event event;

  EventDetailScreen({@required this.event});

  @override
  _EventDetailScreenState createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showNotificationDialog() {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return NotificationDialog(event: widget.event, scaffoldState: _scaffoldKey,);
        }
    );
  }

  Future<void> _share() {
    return Share.share(''
        '*Komm vorbei!*\n\n'
        'Was?\n${widget.event.name}\n\n'
        'Wann?\n${DateHelper.getFormattedDateString(widget.event)}\n\n'
        'Wo?\n${widget.event.location}\n\n'
        'Wer?\n${widget.event.organizer.name}\n\n\n'
    //'Mehr Infos unter _app deep link_\n'
        'Geteilt über die OTH-App\n'
        'https://play.google.com/store/apps/details?id=oth.oth_app\n'
        'https://apps.apple.com/de/app/oth-app/id1524480890?l=de', subject: 'OTH-Veranstaltung: ${widget.event.name}');
  }

  void _openOrganizerPopUp() {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(widget.event.organizer.name),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(widget.event.organizer.description.replaceAll("\\n", "\n")),
                  SizedBox(height: 18.0,),
                  Text('Kontakt:', style: TextStyle(fontWeight: FontWeight.bold),),
                  SizedBox(height: 4.0,),
                  widget.event.organizer.email != "keine E-Mail angegeben" ? GestureDetector(
                    child: Text(widget.event.organizer.email, style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),),
                    onTap: () => _launchURL("mailto:<${widget.event.organizer.email}>?body=\n\n\n\n\nVersendet über die OTH-App"),
                  )
                      : Text(widget.event.organizer.email),
                ],
              ),
            ),
            actions: <Widget>[
              FlatButton(
                child: Text('Ok', style: TextStyle(color: Theme.of(context).primaryColor),),
                onPressed: () => Navigator.of(context).pop(),
              )
            ],
          );
        });
  }

  _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(widget.event.name),
        backgroundColor: Theme.of(context).primaryColor,
        actions: <Widget>[
          IconButton(
            onPressed: _share,
            icon: Icon(Icons.share, color: Colors.white,),
          ),
          IconButton(
            onPressed: () {
              add2.Add2Calendar.addEvent2Cal(add2.Event(
                  title: widget.event.name,
                  description: widget.event.description,
                  location: widget.event.location,
                  startDate: widget.event.startTime,
                  endDate: widget.event.endTime,
                  allDay: widget.event.isAllDay
              ));
            },
            icon: Icon(Icons.add, color: Colors.white,),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Card(
          elevation: 8.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          child: CustomScrollView(
            slivers: <Widget>[
              SliverList(
                delegate: SliverChildListDelegate(
                  [
                    ListTile(
                      leading: Icon(Icons.label_important, color: Colors.black),
                      title: Text(
                        widget.event.name,
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    ListTile(
                      trailing: Icon(Icons.more_horiz, color: Colors.black,),
                      leading: Icon(Icons.person, color: Colors.black),
                      title: Text(
                        widget.event.organizer.name,
                        style: TextStyle(color: Colors.black),
                      ),
                      onTap: _openOrganizerPopUp,
                    ),
                    ListTile(
                      leading: Icon(Icons.access_time, color: Colors.black),
                      title: Text(
                        DateHelper.getFormattedDateString(widget.event),
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.location_on, color: Colors.black),
                      title: Text(
                        widget.event.location,
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.info, color: Colors.black),
                      title: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: CustomHtmlWidget(
                          "${widget.event.description}",
                          onTapUrl: _launchURL,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 8.0, right: 8.0),
        child: FloatingActionButton(
          onPressed: () {
            Platform.isIOS ? showDialog(context: context, builder: (context) {
              return AlertDialog(
                title: Text('iOS Unterstützung'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('Dieses Feature wird für iOS noch nicht unterstützt, aber folgt in der nächsten Version.')
                  ],
                ),
                actions: <Widget>[
                  FlatButton(
                    child: Text('Ok'),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              );
            })
                : _showNotificationDialog();
          },
          child: Icon(
            Icons.alarm,
            size: 35,
          ),
          backgroundColor: Theme.of(context).accentColor,
        ),
      ),
    );
  }
}

class NotificationDialog extends StatefulWidget {
  final Event event;
  final GlobalKey<ScaffoldState> scaffoldState;

  NotificationDialog({@required this.event, this.scaffoldState});

  @override
  _NotificationDialogState createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<NotificationDialog> {

  TextEditingController _controller;
  int _radioValue = 1;
  String _earlier = '1';
  DateTime _date;
  bool _isButtonDisabled;
  Event _event;
  int uuid;
  bool _eventIsInPast;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '1');
    _isButtonDisabled = false;
    _event = widget.event;
    _eventIsInPast = _event.startTime.compareTo(DateTime.now()) < 0;
  }

  void _handleRadioValueChange(int value) {
    setState(() {
      _radioValue = value;
    });
  }

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> _scheduleNotification() async {
    uuid = Uuid().hashCode;
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'oth_app_channel_id', 'oth_app', 'OTH-App lokale Benachrichtigungen bei Events',
        importance: Importance.Max, priority: Priority.High, ticker: 'ticker', icon: 'notification_icon');
    var iOSPlatformChannelSpecifics = IOSNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
        androidPlatformChannelSpecifics, iOSPlatformChannelSpecifics);
    await _flutterLocalNotificationsPlugin.schedule(
        uuid,
        _event.name,
        'Beginnt am ${DateFormat.yMMMEd("de_DE")
            .format(_event.startTime)
            .toString()} ${_event.isAllDay
            ? '(ganztägig)'
            : 'um ${DateFormat.jm("de_DE").format(widget.event.startTime).toString()} Uhr'}',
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
    _date = _event.startTime.subtract(duration);
    _scheduleNotification();
    Navigator.of(context).pop();
    widget.scaffoldState.currentState.showSnackBar(
        SnackBar(
          content: Text('Benachrichtigung gesetzt'),
          duration: Duration(seconds: 3),
          action: SnackBarAction(
            onPressed: () => _flutterLocalNotificationsPlugin.cancel(uuid),
            label: 'Rückgängig',
          ),
        )
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Benachrichtigung setzen'),
      content: _eventIsInPast
          ? Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text('Die Veranstaltung liegt in der Vergangenheit.\n\Du kannst Erinnerungen nur für zukünftige Events setzen.',),
        ],
      )
          : SingleChildScrollView(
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
          onPressed: _isButtonDisabled ? null : _eventIsInPast ? Navigator.of(context).pop : _setNotification,
        )
      ],
    );
  }
}

class CustomWidgetFactory extends WidgetFactory {
  @override
  void parseStyle(BuildMetadata meta, String key, String value) {
    if (key == 'font-family') {
      // prevent built-in font support from running
      return;
    }

    super.parseStyle(meta, key, value);
  }
}

class CustomHtmlWidget extends HtmlWidget {
  CustomHtmlWidget(String html, {
    bool buildAsync,
    AsyncWidgetBuilder<Widget> buildAsyncBuilder,
    bool enableCaching,
    WidgetFactory Function() factoryBuilder,
    Key key,
    Uri baseUrl,
    CustomStylesBuilder customStylesBuilder,
    CustomWidgetBuilder customWidgetBuilder,
    Color hyperlinkColor,
    void Function(String) onTapUrl,
    RebuildTriggers rebuildTriggers,
    TextStyle textStyle,
  }) : super(
    html,
    baseUrl: baseUrl,
    buildAsync: buildAsync,
    buildAsyncBuilder: buildAsyncBuilder,
    customStylesBuilder: customStylesBuilder,
    customWidgetBuilder: customWidgetBuilder,
    enableCaching: enableCaching,
    factoryBuilder: factoryBuilder ?? () => CustomWidgetFactory(),
    hyperlinkColor: hyperlinkColor = Color(0xff0000FF),
    onTapUrl: onTapUrl,
    rebuildTriggers: rebuildTriggers,
    textStyle: textStyle,
    key: key,
  );
}