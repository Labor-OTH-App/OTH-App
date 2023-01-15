import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/job_market/job_market_state.dart';
import 'package:oth_app/models/job_market/job_detail_screen_arguments.dart';
import 'package:oth_app/models/job_market/job_item.dart';
import 'package:oth_app/screens/job_market/job_item_detail_screen.dart';

class JobItemWidget extends StatefulWidget {
  final JobItem jobItem;
  final bool isFavorite;
  final bool showDeleteDialog;

  const JobItemWidget({
    Key key,
    @required this.jobItem,
    @required this.isFavorite,
    @required this.showDeleteDialog,
  }) : super(key: key);

  @override
  State<JobItemWidget> createState() => _JobItemWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<JobItem>('jobItem', jobItem));
    properties.add(DiagnosticsProperty<bool>('isFavorite', isFavorite));
    properties
        .add(DiagnosticsProperty<bool>('showDeleteDialog', showDeleteDialog));
  }
}

enum ConfirmAction { cancel, accept }

class _JobItemWidgetState extends State<JobItemWidget> {
  AppLocalizations _loc;
  JobItem jobItem;
  bool _isFavourite;
  bool showDeleteDialog;

  @override
  void initState() {
    jobItem = widget.jobItem;
    _isFavourite = widget.isFavorite;
    showDeleteDialog = widget.showDeleteDialog;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return BlocConsumer(
      bloc: BlocProvider.of<JobMarketBloc>(context),
      listener: (context, state) {
        if (state is JobMarketLoaded) {
          setState(() {
            jobItem.isFavorite = state.jobItems
                .firstWhere((cJobItem) => cJobItem.id == jobItem.id)
                .isFavorite;
            _isFavourite = jobItem.isFavorite;
          });
        }
      },
      builder: (context, state) => _getContent(),
    );
  }

  Widget _getContent() => Padding(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
          child: GestureDetector(
            onTap: () async => Navigator.of(context).pushNamed(
              JobItemDetailScreen.routeName,
              arguments: JobDetailScreenArguments(
                jobId: jobItem.id,
                pdfUrl: jobItem.url,
              ),
            ),
            child: Card(
              elevation: 5,
              margin: const EdgeInsets.fromLTRB(0, 0, 0, 2),
              shadowColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10,
                                top: 7,
                                bottom: 3,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      jobItem.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      _isFavourite
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                    ),
                                    iconSize: 30,
                                    onPressed: () async {
                                      if (_isFavourite && showDeleteDialog) {
                                        final ConfirmAction action =
                                            await _asyncConfirmDialog(context);

                                        setState(() {
                                          if (action == ConfirmAction.accept) {
                                            setState(
                                              () => _isFavourite = false,
                                            );
                                            BlocProvider.of<JobMarketBloc>(
                                              context,
                                            ).add(
                                              UpdateFavouriteStatus(
                                                jobItem,
                                              ),
                                            );
                                          }
                                        });
                                      } else {
                                        setState(() {
                                          _isFavourite = !_isFavourite;
                                          BlocProvider.of<JobMarketBloc>(
                                            context,
                                          ).add(
                                            UpdateFavouriteStatus(
                                              jobItem,
                                            ),
                                          );
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 9),
                              child: Row(
                                children: <Widget>[
                                  const ImageIcon(
                                    AssetImage(
                                      'assets/icons/job_market/hotel-mit-drei-etagen.png',
                                    ),
                                    size: 16,
                                  ),
                                  Flexible(
                                    child: Wrap(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 9,
                                            top: 1,
                                          ),
                                          child: Text(
                                            jobItem.company,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 9),
                              child: Row(
                                children: <Widget>[
                                  const ImageIcon(
                                    AssetImage(
                                      'assets/icons/job_market/platzhalter-zuordnen.png',
                                    ),
                                    size: 16,
                                  ),
                                  Flexible(
                                    child: Wrap(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 9,
                                            top: 6,
                                            bottom: 8,
                                          ),
                                          child: Text(
                                            jobItem.country,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.topRight,
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(right: 15, bottom: 3),
                                child: Text(
                                  DateFormat('dd.MM.yyyy')
                                      .format(jobItem.refreshDate),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Future<ConfirmAction> _asyncConfirmDialog(BuildContext context) async =>
      showDialog<ConfirmAction>(
        context: context,
        barrierDismissible: false, // user must tap button for close dialog!
        builder: (context) => AlertDialog(
          title: Text(_loc.job_market_item_alert_title),
          content: Text(_loc.job_market_item_alert_content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(ConfirmAction.cancel),
              child: Text(_loc.job_market_item_alert_cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(ConfirmAction.accept),
              child: Text(_loc.job_market_item_alert_okay),
            )
          ],
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<JobItem>('jobItem', jobItem));
    properties
        .add(DiagnosticsProperty<bool>('showDeleteDialog', showDeleteDialog));
  }
}
