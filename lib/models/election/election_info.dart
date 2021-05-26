class ElectionInfo {
  DateTime startDate;
  DateTime endDate;
  String whatToVoteSenat;

  ElectionInfo(this.startDate, this.endDate, this.whatToVoteSenat);

  ElectionInfo.fromJson(Map<String, dynamic> data) {
    this.startDate = DateTime.parse(data["electionStart"]);
    this.endDate = DateTime.parse(data["electionEnd"]);
    this.whatToVoteSenat = data["whatToVoteSenat"];
  }
}