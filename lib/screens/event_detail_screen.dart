import 'package:flutter/material.dart';

class EventDetailScreen extends StatefulWidget {
  static const routeName = '/event-details';
  //todo: change datatyp to eventclass
  final String event;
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
            // todo: event put in real name
            title: Text(widget.event),
              expandedHeight: 300.0,
              floating: false,
              pinned: true,
              snap: false,
              flexibleSpace: FlexibleSpaceBar(
                title: Padding(
                  padding: const EdgeInsets.only(top: 100.0),
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: Icon(Icons.access_time),
                        //todo: event time
                        title: Text(widget.event),
                        onTap: () {
                          // Add your onTap code here!
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.location_on),
                        //todo: event location
                        title: Text(widget.event),
                        onTap: () {
                          // Add your onTap code here!
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.person_outline),
                        //todo: event contact
                        title: Text(widget.event),
                        onTap: () {
                          // Add your onTap code here!
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
              ListTile(title: Text('random'),),
            ]),
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add your onPressed code here!
        },
        child: Icon(Icons.alarm, size: 35,),
        backgroundColor: Theme.of(context).accentColor,
      ),
    );
  }
}
