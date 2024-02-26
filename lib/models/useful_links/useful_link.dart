/// A useful link
class UsefulLink {
  UsefulLink({
    this.id,
    this.nameDe,
    this.nameEn,
    this.url,
    this.seqNr,
    this.symbolId,
    this.seqGroup,
  });

  /// Create the useful link from JSON
  factory UsefulLink.fromJson(Map<String, dynamic> data) => UsefulLink(
        id: data['id'],
        nameDe: data['name_de'],
        nameEn: data['name_en'],
        url: data['url'],
        seqNr: data['seq_nr'],
        symbolId: data['symbol_id'],
        seqGroup: data['seq_group'],
      );

  /// Backend unique id
  final int id;

  /// The display name in german
  final String nameDe;

  /// The display name in english
  final String nameEn;

  /// The url of the link
  final String url;

  /// The sequence number (unique for each group)
  final int seqNr;

  /// An optional symbol id (material icons)
  final String symbolId;

  /// The foreign key to the group
  final int seqGroup;

  /// Get the JSON representation
  Map<String, dynamic> toMap() => {
        'id': id,
        'name_de': nameDe,
        'name_en': nameEn,
        'url': url,
        'seq_nr': seqNr,
        'symbol_id': symbolId,
        'seq_group': seqGroup,
      };
}
