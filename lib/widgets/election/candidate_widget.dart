import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/api_config_helper.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/election/candidate_detail_screen.dart';

class CandidateWidget extends StatefulWidget {
  const CandidateWidget({
    Key key,
    @required this.candidate,
    @required this.isFavorite,
  }) : super(key: key);

  final Candidate candidate;
  final bool isFavorite;

  @override
  State<CandidateWidget> createState() => _CandidateWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Candidate>('candidate', candidate))
      ..add(DiagnosticsProperty<bool>('isFavorite', isFavorite));
  }
}

class _CandidateWidgetState extends State<CandidateWidget> {
  final electionRepo = ElectionRepository.instance;

  AppLocalizations _loc;
  Candidate candidate;
  bool showDeleteDialog;

  @override
  void initState() {
    candidate = widget.candidate;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget _getContent() => Padding(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
          child: GestureDetector(
            onTap: () async => Navigator.of(context).pushNamed(
              CandidateDetailScreen.routeName,
              arguments: CandidateDetailScreenArguments(candidate: candidate),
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
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 4, 4),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey,
                          backgroundImage: CachedNetworkImageProvider(
                            '${getApiUrl()}${APIConfig.electionCandidatesApi}/${candidate.id}/image',
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10,
                                top: 8,
                                bottom: 8,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          '${candidate.firstName} '
                                          '${candidate.lastName}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            color: Colors.black,
                                          ),
                                        ),
                                        Text(
                                          candidate.course,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        Text(
                                          // Variable name can not be separated
                                          // ignore: lines_longer_than_80_chars
                                          '${_loc.election_candidate_widget_semester} '
                                          '${candidate.term}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const Text(''),
                                        Text(
                                          (candidate.motto != null &&
                                                  candidate.motto != '')
                                              ? '\'${candidate.motto}\''
                                              : '',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            color: Colors.black54,
                                          ),
                                        ),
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
                          candidate.isFavorite
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                        ),
                        iconSize: 30,
                        tooltip: candidate.isFavorite
                            ? _loc.election_candidate_widget_favorite_delete
                            : _loc.election_candidate_widget_favorite_add,
                        onPressed: () => BlocProvider.of<CandidateBloc>(context)
                            .add(UpdateFavoriteStatus(candidate)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return BlocConsumer(
      bloc: BlocProvider.of<CandidateBloc>(context),
      listener: (context, state) {
        if (state is CandidateLoaded) {
          setState(() {
            candidate.isFavorite = state.candidates
                .firstWhere((itCandidate) => itCandidate.id == candidate.id)
                .isFavorite;
          });
        }
      },
      builder: (context, state) => _getContent(),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ElectionRepository>('electionRepo', electionRepo),
      )
      ..add(DiagnosticsProperty<Candidate>('candidate', candidate))
      ..add(DiagnosticsProperty<bool>('showDeleteDialog', showDeleteDialog));
  }
}
