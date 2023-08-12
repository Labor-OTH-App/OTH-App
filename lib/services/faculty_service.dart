import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/services/base_service.dart';

class FacultyService {
  final BaseService _baseService = BaseService();

  Future<List<Faculty>> getAllFaculties({int requestCount = 0}) async {
    try {
      final res = await _baseService.get(
        APIConfig.facultyPath,
        requestCount: requestCount,
      );
      final data = res.data;

      assert(data is List, 'The response data must be a list');

      final faculties = <Faculty>[];
      for (final v in res.data) {
        final faculty = Faculty.fromJson(v);
        await _generateFeedType(faculty.feeds);
        _setFeedAlias(faculty);
        faculties.add(faculty);
      }

      return faculties;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }

  Future<Faculty> getFacultyById(String id, {int requestCount = 0}) async {
    try {
      final path = '${APIConfig.facultyPath}/$id';
      final res = await _baseService.get(path, requestCount: requestCount);
      final data = res.data;

      final faculty = Faculty.fromJson(data);
      await _generateFeedType(faculty.feeds);
      _setFeedAlias(faculty);
      return faculty;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }

  /// Generate the feed types for faculty feeds
  Future<void> _generateFeedType(List<Feed> feeds) async {
    for (final feed in feeds) {
      if (!feedTypes.contains(feed.type)) {
        feed.type = await determineFeedType(feed);
      }
    }
  }

  /// Set Feed alias to faculty id
  void _setFeedAlias(Faculty faculty) {
    for (final feed in faculty.feeds) {
      feed.alias = faculty.identifier;
    }
  }
}
