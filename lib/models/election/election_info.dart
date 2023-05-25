import 'package:intl/intl.dart';

class ElectionInfo {
  ElectionInfo({
    this.electionStart,
    this.electionEnd,
    this.startShowElectionInfo,
    this.endShowElectionInfo,
    this.howToVoteShort,
    this.howToVoteLong,
    this.whatToVoteSenat,
    this.whatToVoteKonvent,
    this.whatToVoteFaculty,
  });

  factory ElectionInfo.fromJson(Map<String, dynamic> data) => ElectionInfo(
        electionStart: DateTime.parse(data['electionStart']),
        electionEnd: DateTime.parse(data['electionEnd']),
        startShowElectionInfo: DateTime.parse(data['startShowElectionInfo']),
        endShowElectionInfo: DateTime.parse(data['endShowElectionInfo']),
        howToVoteShort: data['howToVoteShort'],
        howToVoteLong: data['howToVoteLong'],
        whatToVoteSenat: data['whatToVoteSenat'],
        whatToVoteKonvent: data['whatToVoteKonvent'],
        whatToVoteFaculty: data['whatToVoteFaculty'],
      );

  final DateFormat _formatter = DateFormat('yyyy-MM-dd');

  final DateTime electionStart;
  DateTime electionEnd;
  DateTime startShowElectionInfo;
  DateTime endShowElectionInfo;

  String howToVoteShort;
  String howToVoteLong;

  String whatToVoteSenat;
  String whatToVoteKonvent;
  String whatToVoteFaculty;

  Map<String, dynamic> toMap() => {
        'electionStart': _formatter.format(electionStart),
        'electionEnd': _formatter.format(electionEnd),
        'startShowElectionInfo': _formatter.format(startShowElectionInfo),
        'endShowElectionInfo': _formatter.format(endShowElectionInfo),
        'howToVoteShort': howToVoteShort,
        'howToVoteLong': howToVoteLong,
        'whatToVoteSenat': whatToVoteSenat,
        'whatToVoteKonvent': whatToVoteKonvent,
        'whatToVoteFaculty': whatToVoteFaculty
      };
}
