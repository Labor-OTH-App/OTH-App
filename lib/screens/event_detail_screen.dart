import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';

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
          SliverAppBar(
            title: Text(widget.event.name),
            // todo: event put in real name
            backgroundColor: Theme.of(context).primaryColor,
            floating: false,
            pinned: true,
            snap: false,
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Container(
                  color: Theme.of(context).primaryColor,
                  child: Column(
                    children: <Widget>[
                      Container(
                        height: 60,
                        child: ListTile(
                          leading: Icon(
                            Icons.access_time,
                            color: Colors.white,
                          ),
                          //todo: event time
                          title: Text(
                            widget.event.startDate.toIso8601String(),
                            style:
                                TextStyle(color: Colors.white, fontSize: 20.0),
                          ),
                          onTap: () {
                            // Add your onTap code here!
                          },
                        ),
                      ),
                      Container(
                        height: 60,
                        child: ListTile(
                          leading: Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                          //todo: event location
                          title: Text(
                            widget.event.location,
                            style:
                                TextStyle(color: Colors.white, fontSize: 20.0),
                          ),
                          onTap: () {
                            // Add your onTap code here!
                          },
                        ),
                      ),
                      Container(
                        height: 60,
                        child: ListTile(
                          leading: Icon(
                            Icons.person_outline,
                            color: Colors.white,
                          ),
                          //todo: event contact
                          title: Text(
                            widget.event.organizer.name,
                            style:
                                TextStyle(color: Colors.white, fontSize: 20.0),
                          ),

                          onTap: () {
                            // Add your onTap code here!
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
