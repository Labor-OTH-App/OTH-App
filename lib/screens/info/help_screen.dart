import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HelpScreen extends StatelessWidget {
  static const routeName = '/help-screen';

  const HelpScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.help_title.toUpperCase()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                '${loc.help_header}\n',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                '${loc.help_description}\n',
                style: const TextStyle(fontSize: 16),
              ),
              _buildHelpEntry(
                loc.help_entry_bus_connection_title,
                loc.help_entry_bus_connection_description,
              ),
              _buildHelpEntry(
                loc.help_entry_calendar_title,
                loc.help_entry_calendar_description,
              ),
              _buildHelpEntry(
                loc.help_entry_canteen_title,
                loc.help_entry_canteen_description,
              ),
              _buildHelpEntry(
                loc.help_entry_job_board_title,
                loc.help_entry_job_board_description,
              ),
              _buildHelpEntry(
                loc.help_entry_news_title,
                loc.help_entry_news_description,
              ),
              _buildHelpEntry(
                loc.help_entry_learning_space_search_title,
                loc.help_entry_learning_space_search_description,
              ),
              _buildHelpEntry(
                loc.help_entry_timetable_title,
                loc.help_entry_timetable_description,
              ),
              _buildHelpEntry(
                loc.help_entry_useful_links_title,
                loc.help_entry_useful_links_description,
              ),
              _buildHelpEntry(
                loc.help_entry_campus_navigation_title,
                loc.help_entry_campus_navigation_description,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHelpEntry(String title, String description) {
    return Column(
      children: [
        Text(
          '$title\n',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$description\n',
          style: const TextStyle(fontSize: 16),
        )
      ],
    );
  }
}
