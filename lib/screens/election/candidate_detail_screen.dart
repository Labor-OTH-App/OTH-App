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

class CandidateDetailScreen extends StatefulWidget {
  const CandidateDetailScreen({Key key}) : super(key: key);

  static const routeName = '/candidate_detail_screen';

  @override
  State<CandidateDetailScreen> createState() => _CandidateDetailScreenState();
}

class _CandidateDetailScreenState extends State<CandidateDetailScreen> {
  _CandidateDetailScreenState();
  final electionRepo = ElectionRepository.instance;

  AppLocalizations _loc;
  Candidate candidate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context).settings.arguments
        as CandidateDetailScreenArguments;
    candidate = args.candidate;
  }

  Widget _buildContent() => SingleChildScrollView(
        physics: const ScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 8,
                    bottom: 10,
                    right: 4,
                    top: 4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Column(
                            children: <Widget>[
                              CircleAvatar(
                                radius: 40,
                                backgroundColor: Colors.grey,
                                backgroundImage: CachedNetworkImageProvider(
                                  '${getApiUrl()}${APIConfig.electionCandidatesApi}/${candidate.id}/image',
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                      fontSize: 15,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  Text(
                                    '${_loc.election_candidate_semester} '
                                    '${candidate.term.toString()}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const Text(''),
                                  Text(
                                    (candidate.motto != null &&
                                            candidate.motto != '')
                                        ? '"${candidate.motto}"'
                                        : '',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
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
                                ? _loc.election_candidate_favorite_delete
                                : _loc.election_candidate_favorite_add,
                            onPressed: () =>
                                BlocProvider.of<CandidateBloc>(context)
                                    .add(UpdateFavoriteStatus(candidate)),
                          ),
                        ],
                      ),
                      const Divider(
                        color: Colors.grey,
                        thickness: 2,
                        indent: 5,
                        endIndent: 10,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(''),
                          Text(
                            '  ${_loc.election_candidate_election_targets}: \n',
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: candidate.goals != null
                                ? candidate.goals.length
                                : 0,
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                '\u2022 ${candidate.goals[index]}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildErrorContent() =>
      const Center(child: Text('Error while displaying candidate'));

  Widget _appBarView() => AppBar(
        title: Text(_loc.election_candidate_title.toUpperCase()),
        centerTitle: true,
        actions: const <Widget>[],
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
      builder: (context, state) => Scaffold(
        appBar: _appBarView(),
        body: state is CandidateLoaded ? _buildContent() : _buildErrorContent(),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ElectionRepository>('electionRepo', electionRepo),
      )
      ..add(DiagnosticsProperty<Candidate>('candidate', candidate));
  }
}
