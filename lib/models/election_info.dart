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
        electionStart: data['electionStart'],
        electionEnd: data['electionEnd'],
        startShowElectionInfo: data['startShowElectionInfo'],
        endShowElectionInfo: data['endShowElectionInfo'],
        howToVoteShort: data['howToVoteShort'],
        howToVoteLong: data['howToVoteLong'],
        whatToVoteSenat: data['whatToVoteSenat'],
        whatToVoteKonvent: data['whatToVoteKonvent'],
        whatToVoteFaculty: data['whatToVoteFaculty'],
      );

  final String electionStart;
  final String electionEnd;
  final String startShowElectionInfo;
  final String endShowElectionInfo;
  final String howToVoteShort;
  final String howToVoteLong;
  final String whatToVoteSenat;
  final String whatToVoteKonvent;
  final String whatToVoteFaculty;

  Map<String, dynamic> toMap() => {
        'electionStart': electionStart,
        'electionEnd': electionEnd,
        'startShowElectionInfo': startShowElectionInfo,
        'endShowElectionInfo': endShowElectionInfo,
        'howToVoteShort': howToVoteShort,
        'howToVoteLong': howToVoteLong,
        'whatToVoteSenat': whatToVoteSenat,
        'whatToVoteKonvent': whatToVoteKonvent,
        'whatToVoteFaculty': whatToVoteFaculty
      };
}
