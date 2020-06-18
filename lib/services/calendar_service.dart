import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/services/base_service.dart';

class CalendarService {
  BaseService _baseService = BaseService();

  Future<List<EventCategory>> getAllCategories({int requestCount : 0}) async {
    try {
      final res = await _baseService.get(APIConfig.CALENDAR_CATEGORY, requestCount: requestCount);
      final data = res.data;

      assert(data is List);


      List<EventCategory> categories = [];
      for (var v in res.data) {
        EventCategory category = EventCategory.fromJson(v);
        categories.add(category);
      }

      return categories;
    } catch (error) {
      return Future.error(error);
    }
  }
}
