import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/meta/meta_data.dart';

import 'package:oth_app/services/base_service.dart';

class MetaDataService {
  final BaseService _baseService = BaseService();

  Future<MetaData> getMetaData() async {
    final response = await _baseService.get(APIConfig.universityPath);
    return MetaData.fromJson(response.data);
  }
}
