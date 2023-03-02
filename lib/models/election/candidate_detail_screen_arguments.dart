import 'package:flutter/cupertino.dart';
import 'package:oth_app/models/election/candidate.dart';

class CandidateDetailScreenArguments {
  CandidateDetailScreenArguments({
    @required this.candidate,
  });

  final Candidate candidate;
}
