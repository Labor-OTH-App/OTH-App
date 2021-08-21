import 'package:flutter/cupertino.dart';

class CandidateDetailScreenArguments {
  final int candidateId;
  final bool isFavorite;

  CandidateDetailScreenArguments(
      {@required this.candidateId, @required this.isFavorite});
}
