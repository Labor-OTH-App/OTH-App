import 'package:oth_app/models/useful_links/useful_link.dart';

/// A group of useful links
class UsefulLinkGroup {
  UsefulLinkGroup({
    this.id,
    this.nameDe,
    this.nameEn,
    this.seqNr,
    this.symbolId,
    this.links,
  });

  /// Get the group from the JSON representation
  factory UsefulLinkGroup.fromJson(Map<String, dynamic> data) =>
      UsefulLinkGroup(
        id: data['id'],
        nameDe: data['name_de'],
        nameEn: data['name_en'],
        seqNr: data['seq_nr'],
        symbolId: data['symbol_id'],
        links: data['links'] != null
            ? List<dynamic>.from(data['links'])
                .map<UsefulLink>((link) => UsefulLink.fromJson(link))
                .toList()
            : null,
      );

  /// Backend unique id
  final int id;

  /// The display name in german
  final String nameDe;

  /// The display name in english
  final String nameEn;

  /// The unique sequence number
  final int seqNr;

  /// An optional symbol id (material icons)
  final String symbolId;

  /// An optional list of links contained in this group
  final List<UsefulLink> links;

  /// Get the JSON representation
  Map<String, dynamic> toMap() => {
        'id': id,
        'name_de': nameDe,
        'name_en': nameEn,
        'seq_nr': seqNr,
        'symbol_id': symbolId,
        'links': links?.map((link) => link.toMap())?.toList(),
      };
}
