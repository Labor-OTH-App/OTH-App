import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CandidateWidget extends StatefulWidget {
  final Candidate candidate;
  final bool isFavorite;

  const CandidateWidget(
      {Key key, @required this.candidate, @required this.isFavorite})
      : super(key: key);

  @override
  _CandidateWidgetState createState() => _CandidateWidgetState();
}

class _CandidateWidgetState extends State<CandidateWidget> {
  AppLocalizations _loc;
  final electionRepo = ElectionRepository.instance;

  @override
  void initState() {
    candidate = widget.candidate;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Candidate candidate;
  bool showDeleteDialog;

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return BlocConsumer(
        bloc: BlocProvider.of<CandidateBloc>(context),
        listener: (BuildContext context, CandidateState state) {
          if (state is CandidateLoaded) {
            setState(() {
              candidate.isFavorite = state.candidates
                  .firstWhere((itCandidate) => itCandidate.id == candidate.id)
                  .isFavorite;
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
              arguments: CandidateDetailScreenArguments(candidate: candidate)),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 4.0, 4.0),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey,
                        backgroundImage: CachedNetworkImageProvider(
                            ApiConfigHelper.getApiUrl() +
                                APIConfig.ELECTION_CANDIDATES_API +
                                '/' +
                                candidate.id.toString() +
                                '/image'),
                      ),
                    ),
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
                                              ' ' +
                                              candidate.lastName,
                                          style: const TextStyle(
                                              fontSize: 16,
                                              color: Colors.black)),
                                      Text(candidate.course,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54)),
                                      Text(
                                          '${_loc.election_candidate_widget_semester} ' +
                                              candidate.term.toString(),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.black54)),
                                      const Text(''),
                                      Text(
                                          (candidate.motto != null &&
                                                  candidate.motto != '')
                                              ? '\'' + candidate.motto + '\''
                                              : '',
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
                      icon: Icon(candidate.isFavorite
                          ? Icons.bookmark
                          : Icons.bookmark_border),
                      iconSize: 30,
                      tooltip: candidate.isFavorite
                          ? _loc.election_candidate_widget_favorite_delete
                          : _loc.election_candidate_widget_favorite_add,
                      onPressed: () async {
                        BlocProvider.of<CandidateBloc>(context)
                            .add(UpdateFavoriteStatus(candidate));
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
}
