import 'dart:ui' as Img;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/api_config_helper.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/election/candidate_detail_screen.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';

class CandidateWidget extends StatefulWidget {
  final Candidate candidate;
  final bool showDeleteDialog;

  CandidateWidget(
      {Candidate candidate, bool showDeleteDialog})
      : this.candidate = candidate,
        this.showDeleteDialog = showDeleteDialog;


  @override
  _CandidateWidgetState createState() =>
      _CandidateWidgetState(candidate, candidate.isFavorite, showDeleteDialog);
}

class _CandidateWidgetState extends State<CandidateWidget> {
  final electionRepo = ElectionRepository.instance;

  @override
  void initState() {
    _candidate = widget.candidate;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Candidate candidate;
  Candidate _candidate;
  bool _isFavorite;
  bool showDeleteDialog;

  _CandidateWidgetState(this.candidate, this._isFavorite, this.showDeleteDialog);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer(
        bloc: BlocProvider.of<CandidateBloc>(context),
        listener: (BuildContext context, CandidateState state) {
          if (state is CandidateLoaded) {
            setState(() {
              _candidate.isFavorite = state.candidates
                  .firstWhere((itCandidate) => itCandidate.id == _candidate.id)
                  .isFavorite;
              _isFavorite = _candidate.isFavorite;
            });
          }
        },
        builder: (BuildContext context, CandidateState state) => _getContent());
  }

  Widget _getContent() {
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
        child: new GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(
              CandidateDetailScreen.routeName,
              arguments: CandidateDetailScreenArguments(
                  candidateId: _candidate.id, isFavorite: _candidate.isFavorite)),
          child: Card(
            elevation: 5,
            margin: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 2.0),
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                        width: 75.0,
                        height: 75.0,
                        decoration: new BoxDecoration(
                            shape: BoxShape.circle,
                            image: new DecorationImage(
                                fit: BoxFit.fill,
                                image: NetworkImage(ApiConfigHelper.getApiUrl() + APIConfig.ELECTION_CANDIDATES_API + "/" + _candidate.id.toString() + "/image"),
                            )
                        )
            ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 10.0, top: 7.0, bottom: 3.0),
                            child: Row(
                              children: <Widget>[
                                Expanded (
                                  child: Column (
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.max,
                                  children: [
                                    Text(_candidate.firstName + " " + _candidate.lastName, style: TextStyle(fontSize: 16, color: Colors.black)),
                                    Text(_candidate.course, style: TextStyle(fontSize: 14, color: Colors.grey)),
                                    Text("Semester " + _candidate.term.toString(), style: TextStyle(fontSize: 14, color: Colors.grey)),
                                    Text(""),
                                    Text("\"" + _candidate.motto + "\"", style: TextStyle(fontSize: 18, color: Colors.grey)),],
                                ),
                                ),

                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(_isFavorite
                          ? Icons.bookmark
                          : Icons.bookmark_border),
                      iconSize: 30,
                      onPressed: () async {
                        if (_isFavorite && showDeleteDialog) { // TODO
                          final ConfirmAction action =
                          await _asyncConfirmDialog(context);

                          setState(() {
                            if (action == ConfirmAction.ACCEPT) {
                              setState(
                                      () => this._isFavorite = false);
                              BlocProvider.of<CandidateBloc>(
                                  context)
                                  .add(UpdateFavoriteStatus(
                                  _candidate));
                            }
                          });
                        } else {
                          setState(() {
                            _isFavorite = !_isFavorite;
                            BlocProvider.of<CandidateBloc>(context)
                                .add(
                                UpdateFavoriteStatus(_candidate));
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Favorit löschen?'),
          semanticLabel: 'Favorit löschen?',
          content: const Text('Kandidat:in aus Favoriten entfernen?'),
          actions: [
            TextButton(
              child: const Text('ABBRECHEN'),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.ACCEPT);
              },
            )
          ],
        );
      },
    );
  }
}
