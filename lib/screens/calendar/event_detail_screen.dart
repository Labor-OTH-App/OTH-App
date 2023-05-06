import 'dart:async';
import 'dart:convert';

import 'package:add_2_calendar/add_2_calendar.dart' as add2;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:html/parser.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/helpers/timezone_helper.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/calendar/organizer.dart';
import 'package:oth_app/screens/calendar/calendar_overview_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:uuid/uuid.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({Key key, @required this.event}) : super(key: key);

  static const routeName = '/event-details-screen';

  final Event event;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Event>('event', event));
  }
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  AppLocalizations _loc;
  List<PendingNotificationRequest> activeNotifications;
  List<String> notificationTitle = [];
  bool _isUpdate = false;

  void _showNotificationDialog() {
    if (_getNotification() != 'keine Benachrichtigung') {
      _isUpdate = true;
    }
    unawaited(
      showDialog(
        context: context,
        builder: (ctx) => NotificationDialog(
          event: widget.event,
          scaffoldState: _scaffoldKey,
          isUpdate: _isUpdate,
          updateNotification: activeNotifications,
        ),
      ),
    );
  }

  Future<void> _share() => Share.share(
        '*${_loc.calendar_event_detail_share_come_by}*\n\n'
        '${_loc.calendar_event_detail_share_what}\n${widget.event.name}\n\n'
        '${_loc.calendar_event_detail_share_when}\n'
        '${getFormattedDateString(context, widget.event)}\n\n'
        '${_loc.calendar_event_detail_share_where}\n${widget.event.location}'
        '\n\n'
        '${_loc.calendar_event_detail_share_who}\n'
        '${widget.event.organizer.name}\n\n\n'
        //'Mehr Infos unter _app deep link_\n'
        '${_loc.calendar_event_detail_share_via}\n'
        'https://play.google.com/store/apps/details?id=oth.oth_app\n'
        'https://apps.apple.com/de/app/oth-app/id1524480890?l=de',
        subject:
            '${_loc.calendar_event_detail_share_subject}: ${widget.event.name}',
      );

  // CURRENTLY UNUSED
  // ignore: unused_element
  void _setOrganizerDescription() {
    var description = 'keine Beschreibung';
    var name = widget.event.organizer.name;
    name = name.toLowerCase().trim();
    switch (name) {
      case 'campus regensburg e.v.':
        description = 'Förderung von Kunst und Kultur sowie des studentischen '
            'Engagements am Campus der Regensburger Hochschulen.\n\n'
            'Organisator des Campusfests mit Bands wie KYTES, COSBY, '
            'TONY CASANOVA, THE HIRSCHEFFEKT, uvm. Wir freuen uns immer über '
            'neue Mitglieder aller Studienrichtungen, die das kulturelle Leben '
            'am Campus bereichern wollen. Vom Bandbooking über die Technik, '
            'PR/Social Media und Sponsoring bis zum Finanzierungsplan '
            'gibt es vielfältige Möglichkeiten sich einzubringen.';
        break;
      case 'uso':
        description =
            'Wir, die USO (Unabhängige Studentenorganisation der Hochschule '
            'Regensburg), sind ein gemeinnütziger Verein, dessen Vereinszweck '
            'die Studentenhilfe ist. Unsere Mitglieder sind Studierende aus '
            'allen Fachbereichen der Hochschule Regensburg, welche euch '
            'während eurer Studienzeit unterstützen und vertreten.\n\n'
            'Mit Anliegen, Wünschen und Ideen könnt ihr jederzeit zu uns '
            'kommen. Unser Hauptziel ist es, EUCH Studenten das Studium so '
            'angenehm wie möglich zu machen und eure Interessen zu vertreten.'
            '\n\n Die USO versucht mit den Aktionen die sie den Studenten'
            ' bietet die Verständigung und Begegnung der Studenten '
            'untereinander zu verbessern. Dass Feiern ein wichtiger Aspekt '
            'ist, bei dem man sich ungezwungen begegnen kann ist ja klar, und '
            'deswegen veranstaltet die USO auch regelmäßig Feste wie:\n\n'
            ' - das berühmt berüchtigte OTH-Fest\n - Mithilfe beim '
            'Campusfest\n - Schafkopfturnier\n - Kneipenrallye\n - uvm.';
        break;
      case 'aiesec':
        description =
            'AIESEC ist eine globale, studentische Non-Profit Organisation mit '
            'dem Ziel, interkulturellen Austausch zwischen jungen Menschen auf '
            'der ganzen Welt zu fördern.\n - 70 Jahre Erfahrung im '
            'interkulturellen Austausch\n - 70.000 aktive Mitglieder in '
            '108 Ländern weltweit\n - 37x in Deutschland\n\n\nWas bieten wir '
            'an?\n\nVermittlung von sozialen Projekten im Ausland im Zeitraum '
            'von 6-8 Wochen. Interessant für jeden, der eine einzigartige'
            ' Auslandserfahrung machen möchte, bei der man eine neue Kultur '
            'kennen lernt und die Möglichkeit hat, sich über sein Studium '
            'hinaus weiter zu entwickeln.\n\n\nMitmachen bei AIESEC\n\nAIESEC '
            'bietet Studenten die Möglichkeit, sich auf lokaler Ebene in einer '
            'internationalen Organisation zu engagieren, und dabei neben seinem'
            ' Studium wichtige Skills und Erfahrung im Bereich Sales, '
            'Projektmanagement, Finance oder HR zu sammeln. Mitgliedschaft bei '
            'AIESEC ist immer am Anfang jedes Semesters möglich.';
        break;
      case 'feb e.v.':
        description =
            'Das Ziel des FEB e.V. ist es, den Studiengang EB Regensburg als '
            'Qualitätssiegel für leistungsbereite und engagierte '
            'Persönlichkeiten zu etablieren sowie daran zu arbeiten den '
            'Studiengang stetig zu verbessern. Zudem soll durch gemeinsame '
            'Events, offene Alumni-Vorträge und ein eigenes Mentoring-Programm '
            'der Zusammenhalt der „EB-Familie“ gestärkt werden und die '
            'Studierenden aus dem ersten Studienabschnitt optimal auf ihre '
            'Auslandsaufenthalte vorbereitet werden.';
        break;
      case 'intouchconsult e.v.':
        description =
            'intouchCONSULT e.V. ist eine studentische Unternehmensberatung '
            'der OTH und Universität Regensburg.\nIn unserem Verein haben '
            'sich mehr als 60 Studierende zusammengeschlossen, um wertvolle '
            'Praxiserfahrung außerhalb des Studiums zu sammeln.\nDies '
            'geschieht vor allem durch Beratungsprojekte, die wir für '
            'Unternehmen durchführen, aber auch durch zahlreiche Kontakte zu '
            'anderen studentischen Initiativen und Verbänden. Die Idee einer '
            'studentischen Unternehmensberatung stellt schon seit Jahrzehnten '
            'in ganz Europa eine Erfolgsgeschichte dar. Interdisziplinarität '
            'wird bei intouchCONSULT e.V. großgeschrieben. Denn bei uns '
            'arbeiten Wirtschaftswissenschaftler, Geisteswissenschaftler '
            'und Naturwissenschaftler zusammen, um so die Stärken jeder '
            'einzelnen Teildisziplin bestmöglich auszuschöpfen. Seit unserer '
            'Gründung im Jahr 1992 haben wir mehr als 150 Projekte für '
            'regionale und internationale Unternehmen erfolgreich '
            'durchgeführt. Dabei stehen wir professionellen '
            'Unternehmensberatungen in Sachen Qualität und Professionalität '
            'in nichts nach.\n\nDu hast Lust Teil des Teams zu werden und dich '
            'zu engagieren?\n\nDann melde dich gerne bei uns oder komm doch '
            'einfach mal vorbei!';
        break;
      case 'irm network e.v.':
        description =
            'Der IRM Network e. V. vernetzt seit seiner Gründung im Jahr 2013 '
            'Studierende, Alumni und Freunde des Studienganges International '
            'Relations and Management (IRM) nachhaltig. Durch regelmäßig '
            'stattfindende Gastvorträge, Symposien, Alumni-Events und weitere '
            'Veranstaltungen festigt das IRM network langjährige Beziehungen '
            'zwischen den IRMlern und bietet Austauschmöglichkeiten mit '
            'international tätigen Unternehmen und Organisationen.';
        break;
      case 'katholische hochschulgemeinde':
        description =
            'In der Katholischen Hochschulgemeinde Regensburg (KHG) sind alle '
            'willkommen, die an den Regensburger Hochschulen studieren, lehren '
            'und arbeiten.\n\nWir sind sind als Hochschulgemeinde gemeinsam '
            'unterwegs im Leben und im Glauben, erfinden uns dabei immer '
            'wieder neu, so manches bleibt aber auch gleich: '
            'Bei uns ist jeder willkommen!';
        break;
      case 'katholischehochschulgemeinde':
        description =
            'In der Katholischen Hochschulgemeinde Regensburg (KHG) sind alle '
            'willkommen, die an den Regensburger Hochschulen studieren, lehren '
            'und arbeiten.\n\nWir sind sind als Hochschulgemeinde gemeinsam '
            'unterwegs im Leben und im Glauben, erfinden uns dabei immer '
            'wieder neu, so manches bleibt aber auch gleich: '
            'Bei uns ist jeder willkommen!';
        break;
      case 'verein der freunde der oth regensburg e.v.':
        description = 'Ein starkes Netzwerk zwischen Hochschule, Wirtschaft, '
            'Studierenden und Alumni\n\nDer Verein der Freunde der OTH '
            'Regensburg e.V. ist eigentlich gar kein „richtiger" '
            'studentischer Verein. Vielmehr versammeln sich hier unter dem '
            'Motto „Fördern. Vernetzen. Mitwirken“ (ehemalige) Studierende, '
            'Freunde und Förderer unserer Hochschule.  Insbesondere bei '
            'abwechslungsreichen Stammtischen mit Firmenexkursionen und '
            'Veranstaltungen zu aktuellen Themen bietet sich die Möglichkeit, '
            'bereits während des Studiums das persönliche Netzwerk für Beruf '
            'und Karriere auf- und auszubauen. Auch wer über das Studienende '
            'hinaus mit der OTH Regensburg in Kontakt bleiben will, findet '
            'hier einen geeigneten Ort.\n\nZiele des Vereins sind neben der '
            'Förderung des Netzwerks zwischen Studierenden, Unternehmen und '
            'Alumni vor allem die vielfältige Unterstützung der Hochschule und '
            'ihrer Studierenden. Realisiert wird dies durch verschiedene '
            'Förderangebote, die insbesondere während des Studiums interessant '
            'sind. So werden zum Beispiel studentische Projekte, wie '
            'Exkursionen und Veranstaltungen, finanziell unterstützt sowie '
            'Preise, wie der (Preis für studentisches Engagement, '
            'Science Award, Diversity-Preis sowie Deutschlandstipendien, '
            'vergeben.';
    }
    widget.event.organizer.description = description;
  }

  Future<void> _openOrganizerPopUp() async => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(widget.event.organizer.name),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(widget.event.organizer.description),
                const SizedBox(
                  height: 18,
                ),
                Text(
                  '${_loc.calendar_event_detail_organizer_contact}: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (widget.event.organizer.email != Organizer.emailNullValue)
                  GestureDetector(
                    child: Text(
                      widget.event.organizer.email,
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    onTap: () async => _launchURL(
                        'mailto:<${widget.event.organizer.email}>?body=\n'
                        '\n\n\n\n'
                        '${_loc.calendar_event_detail_organizer_sent}'),
                  )
                else
                  Text(widget.event.organizer.email),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                _loc.calendar_event_detail_okay,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
            )
          ],
        ),
      );

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch $url');
    }
  }

  Future<bool> _onWillPop() async {
    unawaited(
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const CalendarOverviewScreen(),
        ),
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(widget.event.name),
          backgroundColor: Theme.of(context).primaryColor,
          actions: <Widget>[
            IconButton(
              onPressed: _share,
              icon: const Icon(
                Icons.share,
                color: Colors.white,
              ),
            ),
            IconButton(
              onPressed: () async => add2.Add2Calendar.addEvent2Cal(
                add2.Event(
                  title: widget.event.name,
                  description: _parseDescription(widget.event.description),
                  location: widget.event.location,
                  startDate: widget.event.startTime,
                  endDate: widget.event.endTime,
                  allDay: widget.event.isAllDay,
                ),
              ),
              icon: const Icon(
                Icons.download_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(8),
          child: Card(
            elevation: 8,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: CustomScrollView(
              slivers: <Widget>[
                SliverList(
                  delegate: SliverChildListDelegate(
                    <Widget>[
                      ListTile(
                        leading: const Icon(
                          Icons.label_important,
                          color: Colors.black,
                        ),
                        title: Text(
                          widget.event.name,
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      ListTile(
                        trailing: const Icon(
                          Icons.more_horiz,
                          color: Colors.black,
                        ),
                        leading: const Icon(Icons.person, color: Colors.black),
                        title: Text(
                          widget.event.organizer.name,
                          style: const TextStyle(color: Colors.black),
                        ),
                        onTap: _openOrganizerPopUp,
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.access_time,
                          color: Colors.black,
                        ),
                        title: Text(
                          getFormattedDateString(context, widget.event),
                          style: const TextStyle(color: Colors.black),
                        ),
                        onTap: _openOrganizerPopUp,
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.location_on,
                          color: Colors.black,
                        ),
                        title: Text(
                          widget.event.location,
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.info, color: Colors.black),
                        title: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: CustomHtmlWidget(
                            widget.event.description,
                            onTapUrl: _launchURL,
                          ),
                        ),
                      ),
                      ListTile(
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.black,
                              ),
                              onPressed: _showNotificationDialog,
                            ),
                            _deleteNotificationButton()
                          ],
                        ),
                        leading: const Icon(
                          Icons.access_alarm,
                          color: Colors.black,
                        ),
                        title: Text(
                          _getNotification(),
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 10, bottom: 20),
                        child: Table(
                          columnWidths: const {
                            0: FixedColumnWidth(100),
                            1: FlexColumnWidth(),
                          },
                          children: <TableRow>[
                            TableRow(
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.only(left: 15),
                                  child: Text(
                                    '${_loc.calendar_event_detail_category}:',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        .merge(
                                          const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                  ),
                                ),
                                ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: widget.event.categories.length,
                                  itemBuilder: (context, index) => Text(
                                    widget.event.categories[index],
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        .merge(
                                          TextStyle(
                                            color:
                                                widget.event.faculty != null &&
                                                        widget.event
                                                            .categories[index]
                                                            .contains(
                                                          // Variable name can
                                                          // not be separated
                                                          // ignore: lines_longer_than_80_chars
                                                          _loc.calendar_event_detail_faculty,
                                                        )
                                                    ? widget.event.faculty.color
                                                    : Colors.grey,
                                          ),
                                        ),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _parseDescription(String description) {
    final descriptionParsed = parse(description);
    final parsedString =
        parse(descriptionParsed.body.text).documentElement.text;
    return parsedString;
  }

  String _getNotification() {
    unawaited(_getNotificationNames());
    if (notificationTitle.contains(widget.event.eventId)) {
      try {
        final request = activeNotifications.where((element) {
          final Map<String, dynamic> jsonEvent = jsonDecode(element.payload);
          return (Event.fromJson(jsonEvent['event']).eventId ==
                  widget.event.eventId) &&
              Event.fromJson(jsonEvent['event']).startTime ==
                  widget.event.startTime;
        }).toList();
        final Map<String, String> firstEvent =
            jsonDecode(request.first.payload);
        return firstEvent['time'];
      } on Exception {
        return 'keine Benachrichtigung';
      }
    } else {
      return 'keine Benachrichtigung';
    }
  }

  Widget _deleteNotificationButton() {
    final c = Container();
    final ib = IconButton(
      icon: const Icon(
        Icons.delete,
        color: Colors.black,
      ),
      onPressed: _deleteNotification,
    );
    if (_getNotification() != 'keine Benachrichtigung') {
      return ib;
    } else {
      return c;
    }
  }

  Future<void> _deleteNotification() async {
    if (notificationTitle.contains(widget.event.eventId)) {
      try {
        final request = activeNotifications.where((element) {
          final Map<String, dynamic> jsonEvent = jsonDecode(element.payload);
          return (Event.fromJson(jsonEvent['event']).eventId ==
                  widget.event.eventId) &&
              Event.fromJson(jsonEvent['event']).startTime ==
                  widget.event.startTime;
        }).toList();
        await flutterLocalNotificationsPlugin.cancel(request.first.id);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while deleting notification.', error, stacktrace);
      }
    }
  }

  Future<void> _getPendingNotifications() async {
    activeNotifications =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    //return;
  }

  Future<void> _getNotificationNames() async {
    await _getPendingNotifications().whenComplete(() {
      for (final element in activeNotifications) {
        final Map<String, dynamic> jsonPayload = json.decode(element.payload);
        notificationTitle.add(Event.fromJson(jsonPayload['event']).eventId);
      }
    });
    setState(() {});
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        IterableProperty<PendingNotificationRequest>(
          'activeNotifications',
          activeNotifications,
        ),
      )
      ..add(IterableProperty<String>('notificationTitle', notificationTitle));
  }
}

class NotificationDialog extends StatefulWidget {
  const NotificationDialog({
    Key key,
    @required this.event,
    this.scaffoldState,
    this.isUpdate,
    this.updateNotification,
  }) : super(key: key);

  final Event event;
  final GlobalKey<ScaffoldState> scaffoldState;
  final bool isUpdate;
  final List<PendingNotificationRequest> updateNotification;

  @override
  State<NotificationDialog> createState() => _NotificationDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Event>('event', event))
      ..add(
        DiagnosticsProperty<GlobalKey<ScaffoldState>>(
          'scaffoldState',
          scaffoldState,
        ),
      )
      ..add(DiagnosticsProperty<bool>('isUpdate', isUpdate))
      ..add(
        IterableProperty<PendingNotificationRequest>(
          'updateNotification',
          updateNotification,
        ),
      );
  }
}

class _NotificationDialogState extends State<NotificationDialog> {
  AppLocalizations _loc;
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

  Future<void> _scheduleNotification(Duration duration) async {
    uuid = const Uuid().hashCode;
    var time = '';
    switch (_radioValue) {
      case 0:
        // Variable name can not be separated
        time = '${duration.inMinutes} '
            // ignore: lines_longer_than_80_chars
            '${_loc.calendar_event_detail_notification_dialog_schedule_minutes}';
        break;
      case 1:
        time = '${duration.inHours} '
            '${_loc.calendar_event_detail_notification_dialog_schedule_hours}';
        break;
      case 2:
        time = '${duration.inDays} '
            '${_loc.calendar_event_detail_notification_dialog_schedule_days}';
        break;
      case 3:
        time = '${(duration.inDays / 7).toStringAsFixed(0)} '
            '${_loc.calendar_event_detail_notification_dialog_schedule_weeks}';
        break;
    }
    if (widget.isUpdate == true) {
      try {
        final request = widget.updateNotification.where((element) {
          final jsonPayload =
              Map<String, dynamic>.from(jsonDecode(element.payload));
          return (Event.fromJson(jsonPayload['event']).eventId ==
                  widget.event.eventId) &&
              Event.fromJson(jsonPayload['event']).startTime ==
                  widget.event.startTime;
        }).toList();
        await flutterLocalNotificationsPlugin.cancel(request.first.id);
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while scheduling notification.', error, stacktrace);
      }
    }

    final eventStartTimeText = _event.isAllDay
        ? '(ganztägig)'
        : 'um ${DateFormat.jm("de_DE").format(widget.event.startTime)} Uhr';
    final scheduleBody = 'Beginnt am '
        '${DateFormat.yMMMEd("de_DE").format(_event.startTime)} '
        '$eventStartTimeText';
    await flutterLocalNotificationsPlugin.zonedSchedule(
      uuid,
      _event.name,
      scheduleBody,
      toTZDateTime(_date),
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      payload: jsonEncode({'event': _event.toMap(), 'time': time}),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  void _setNotification() {
    final earlier = int.parse(_earlier);
    Duration duration;
    switch (_radioValue) {
      case 0:
        duration = Duration(minutes: earlier);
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
    _event.isNotificationSet = true;
    unawaited(_scheduleNotification(duration));
    Navigator.of(context).pop();

    ScaffoldMessenger.of(widget.scaffoldState.currentState.context)
        .showSnackBar(
      SnackBar(
        content: Text(
          _loc.calendar_event_detail_notification_dialog_set_snackbar_content,
        ),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          onPressed: () async => flutterLocalNotificationsPlugin.cancel(uuid),
          label:
              _loc.calendar_event_detail_notification_dialog_set_snackbar_undo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.calendar_event_detail_notification_dialog_title),
      content: _eventIsInPast
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(_loc.calendar_event_detail_notification_dialog_past),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: TextField(
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      cursorColor: Theme.of(context).primaryColor,
                      decoration:
                          const InputDecoration(icon: Icon(Icons.access_alarm)),
                      onChanged: (text) {
                        _earlier = text;
                        setState(() {
                          _isButtonDisabled =
                              !RegExp(r'^[0-9]*$').hasMatch(_earlier) ||
                                  _earlier.isEmpty;
                        });
                      },
                      onSubmitted: (text) {
                        _earlier = text;
                        if (!_isButtonDisabled) {
                          _setNotification();
                        }
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  RadioListTile(
                    activeColor: Theme.of(context).primaryColor,
                    groupValue: _radioValue,
                    value: 0,
                    onChanged: _handleRadioValueChange,
                    title: Text(
                      // Variable name can not be separated
                      // ignore: lines_longer_than_80_chars
                      _loc.calendar_event_detail_notification_dialog_minutes_before,
                    ),
                  ),
                  RadioListTile(
                    activeColor: Theme.of(context).primaryColor,
                    groupValue: _radioValue,
                    value: 1,
                    onChanged: _handleRadioValueChange,
                    title: Text(
                      _loc.calendar_event_detail_notification_dialog_hours,
                    ),
                  ),
                  RadioListTile(
                    activeColor: Theme.of(context).primaryColor,
                    groupValue: _radioValue,
                    value: 2,
                    onChanged: _handleRadioValueChange,
                    title: Text(
                      _loc.calendar_event_detail_notification_dialog_days,
                    ),
                  ),
                  RadioListTile(
                    activeColor: Theme.of(context).primaryColor,
                    groupValue: _radioValue,
                    value: 3,
                    onChanged: _handleRadioValueChange,
                    title: Text(
                      _loc.calendar_event_detail_notification_dialog_weeks,
                    ),
                  ),
                ],
              ),
            ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.calendar_event_detail_notification_dialog_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          onPressed: _isButtonDisabled
              ? null
              : _eventIsInPast
                  ? Navigator.of(context).pop
                  : _setNotification,
          child: Text(
            _loc.calendar_event_detail_notification_dialog_okay,
            style: TextStyle(
              color: _isButtonDisabled
                  ? Colors.grey
                  : Theme.of(context).primaryColor,
            ),
          ),
        )
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('uuid', uuid));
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
  CustomHtmlWidget(
    String html, {
    Key key,
    bool buildAsync,
    AsyncWidgetBuilder<Widget> buildAsyncBuilder,
    bool enableCaching,
    WidgetFactory Function() factoryBuilder,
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
          hyperlinkColor: hyperlinkColor = const Color(0xff0000FF),
          onTapUrl: onTapUrl,
          rebuildTriggers: rebuildTriggers,
          textStyle: textStyle,
          key: key,
        );
}
