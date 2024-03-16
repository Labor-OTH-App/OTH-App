import 'package:oth_app/models/useful_links/useful_link.dart';
import 'package:oth_app/models/useful_links/useful_link_group.dart';

/// A container for ungrouped useful links as well as groups with their
/// respective links. Backend delivery container.
class UsefulLinkContainer {
  UsefulLinkContainer({this.ungrouped, this.groups});

  /// Get the container from JSON
  factory UsefulLinkContainer.fromJson(Map<String, dynamic> data) =>
      UsefulLinkContainer(
        ungrouped: data['ungrouped'] != null
            ? List<dynamic>.from(data['ungrouped'])
                .map<UsefulLink>((link) => UsefulLink.fromJson(link))
                .toList()
            : null,
        groups: data['groups'] != null
            ? List<dynamic>.from(data['groups'])
                .map<UsefulLinkGroup>(
                  (group) => UsefulLinkGroup.fromJson(group),
                )
                .toList()
            : null,
      );

  /// An optional list of ungrouped links
  final List<UsefulLink> ungrouped;

  /// an optional list of groups
  final List<UsefulLinkGroup> groups;

  /// Get the JSON representation
  Map<String, dynamic> toMap() => {
        'ungrouped': ungrouped?.map((link) => link.toMap())?.toList(),
        'groups': groups?.map((group) => group.toMap())?.toList(),
      };
}
