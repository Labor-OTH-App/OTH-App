import 'base_service.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/meta/meta_data.dart';

class MetaDataService {
  final BaseService _baseService = BaseService();

  Future<MetaData> getMetaData() async {
    final response = await _baseService.get(APIConfig.UNIVERSITY_PATH);
    return MetaData.fromJson(response.data);
  }
}
