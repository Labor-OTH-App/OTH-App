import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/calendar/calendar_bloc.dart';
import 'package:oth_app/blocs/calendar/calendar_event.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_bloc.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_event.dart';
import 'package:oth_app/blocs/calendar_event/calendar_event_state.dart';
import 'package:oth_app/data/calendar_category_store.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class EventCategoryDialog extends StatefulWidget {
  const EventCategoryDialog({Key key, @required this.selectedDate})
      : super(key: key);

  final DateTime selectedDate;

  @override
  State<EventCategoryDialog> createState() => _EventCategoryDialogState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate));
  }
}

class _EventCategoryDialogState extends State<EventCategoryDialog> {
  final List<EventCategory> _eventCategories = [];

  AppLocalizations _loc;

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _getErrorContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _loc.event_category_loading_error,
          textAlign: TextAlign.center,
        ),
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.event_category_title),
      content: BlocBuilder(
        bloc: BlocProvider.of<CalendarEventBloc>(context),
        builder: (context, state) {
          if (state is CalendarEventUninitialized) {
            return _getLoadingContent();
          } else if (state is CalendarEventLoading) {
            return _getLoadingContent();
          } else if (state is CalendarEventLoaded) {
            for (final category in state.eventCategories) {
              _eventCategories.add(EventCategory.fromJson(category.toMap()));
            }
            return FilterList(eventCategories: _eventCategories);
          } else if (state is CalendarEventLoadingError) {
            return _getErrorContent();
          }

          return _getErrorContent();
        },
      ),
      actions: <Widget>[
        TextButton(
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.event_category_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          onPressed: () async {
            if (_eventCategories.isNotEmpty) {
              await CalendarCategoriesStore.instance
                  .update(_eventCategories, saveSelection: false);

              if (mounted) {
                BlocProvider.of<CalendarEventBloc>(context)
                    .add(UpdateCalendarEvent());
                BlocProvider.of<CalendarBloc>(context).add(UpdateCalendar());
              }
            }

            if (mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Text(
            _loc.event_category_okay,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        )
      ],
    );
  }
}

class FilterList extends StatefulWidget {
  const FilterList({Key key, @required this.eventCategories}) : super(key: key);

  final List<EventCategory> eventCategories;

  @override
  State<FilterList> createState() => _FilterListState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<EventCategory>('eventCategories', eventCategories),
    );
  }
}

class _FilterListState extends State<FilterList> {
  AppLocalizations _loc;
  List<EventCategory> _eventCategories;

  @override
  void initState() {
    super.initState();
    _eventCategories = widget.eventCategories;
  }

  void _handleAllSelected(bool allSelected) {
    if (allSelected) {
      for (var i = 0; i < _eventCategories.length; i++) {
        setState(() {
          _eventCategories[i].isSelected = true;
        });
      }
    } else {
      for (var i = 0; i < _eventCategories.length; i++) {
        setState(() {
          _eventCategories[i].isSelected = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    _eventCategories.sort((c1, c2) => c1.name.compareTo(c2.name));
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.9,
      child: Scrollbar(
        thumbVisibility: true,
        child: ListView.builder(
          shrinkWrap: true,
          primary: true,
          itemCount: _eventCategories.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return CheckboxListTile(
                activeColor: Theme.of(context).primaryColor,
                value:
                    _eventCategories.every((value) => value.isSelected == true),
                onChanged: _handleAllSelected,
                title: Text(_loc.filter_list_select_all),
              );
            } else {
              return CheckboxListTile(
                activeColor: _eventCategories[index - 1].color ??
                    Theme.of(context).primaryColor,
                value: _eventCategories[index - 1].isSelected,
                onChanged: (changedValue) {
                  setState(() {
                    _eventCategories[index - 1].isSelected = changedValue;
                  });
                },
                title: Text(_eventCategories[index - 1].name),
              );
            }
          },
        ),
      ),
    );
  }
}
