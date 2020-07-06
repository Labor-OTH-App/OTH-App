import 'package:flutter/material.dart';

class TimetableScreen extends StatefulWidget {
  static const routeName = '/timetable-screen';

  @override
  _TimetableScreenState createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Container(),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('Stundenplan')),
    );
  }
}