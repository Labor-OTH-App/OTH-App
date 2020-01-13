import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:oth_app/models/event.dart';
import 'package:share/share.dart';

class EventDetailScreen extends StatefulWidget {
  static const routeName = '/event-details';

  //todo: change datatyp to eventclass
  final Event event;

  EventDetailScreen({this.event});

  @override
  _EventDetailScreenState createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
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
          // Add your onPressed code here!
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
