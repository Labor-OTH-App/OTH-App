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

  const CandidateWidget({Candidate candidate, bool showDeleteDialog})
      : candidate = candidate,
        showDeleteDialog = showDeleteDialog;

  @override
  _CandidateWidgetState createState() =>
      _CandidateWidgetState(candidate, candidate.isFavorite, showDeleteDialog);
}

class _CandidateWidgetState extends State<CandidateWidget> {
  final electionRepo = ElectionRepository.instance;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Candidate candidate;
  bool _isFavorite;
  bool showDeleteDialog;

  _CandidateWidgetState(
      this.candidate, this._isFavorite, this.showDeleteDialog);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer(
        bloc: BlocProvider.of<CandidateBloc>(context),
        listener: (BuildContext context, CandidateState state) {
          if (state is CandidateLoaded) {
            setState(() {
              candidate = widget.candidate;
              candidate.isFavorite = state.candidates
                  .firstWhere((itCandidate) => itCandidate.id == candidate.id)
                  .isFavorite;
              _isFavorite = candidate.isFavorite;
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
        child: GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(
              CandidateDetailScreen.routeName,
              arguments: CandidateDetailScreenArguments(
                  candidateId: candidate.id, isFavorite: _isFavorite)),
          child: Card(
            elevation: 5,
            margin: const EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 2.0),
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  verticalDirection: VerticalDirection.down,
                  children: <Widget>[
                    Container(
                        width: 80.0,
                        height: 80.0,
                        margin: const EdgeInsets.fromLTRB(8.0, 8.0, 4.0, 4.0),
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              fit: BoxFit.fill,
                              image: NetworkImage(ApiConfigHelper.getApiUrl() +
                                  APIConfig.ELECTION_CANDIDATES_API +
                                  "/" +
                                  candidate.id.toString() +
                                  "/image"),
                            ))),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(
                                left: 10.0, top: 8.0, bottom: 8.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Text(
                                          candidate.firstName +
                                              " " +
                                              candidate.lastName,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.black)),
                                      Text(candidate.course,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54)),
                                      Text(
                                          "Semester " +
                                              candidate.term.toString(),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54)),
                                      const Text(""),
                                      Text(
                                          (candidate.motto != null &&
                                                  candidate.motto != "")
                                              ? "\"" + candidate.motto + "\""
                                              : "",
                                          style: const TextStyle(
                                              fontSize: 17,
                                              color: Colors.black54)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                          _isFavorite ? Icons.bookmark : Icons.bookmark_border),
                      iconSize: 30,
                      tooltip: _isFavorite
                          ? "Von Favoriten entfernen"
                          : "Zu Favoriten hinzufügen",
                      onPressed: () async {
                        if (_isFavorite && showDeleteDialog) {
                          final ConfirmAction action =
                              await _asyncConfirmDialog(context);

                          setState(() {
                            if (action == ConfirmAction.ACCEPT) {
                              setState(() => _isFavorite = false);
                              BlocProvider.of<CandidateBloc>(context)
                                  .add(UpdateFavoriteStatus(candidate));
                            }
                          });
                        } else {
                          setState(() {
                            _isFavorite = !_isFavorite;
                            BlocProvider.of<CandidateBloc>(context)
                                .add(UpdateFavoriteStatus(candidate));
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
          title: const Text('Favorit löschen?'),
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
