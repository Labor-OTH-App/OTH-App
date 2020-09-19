import 'package:oth_app/models/meta/meta_data.dart';
import 'package:oth_app/services/meta_service.dart';


class MetaDataRepository {
  MetaDataService _metaDataService;

  MetaDataRepository._() {
    _metaDataService = MetaDataService();
  }

  static final MetaDataRepository instance = MetaDataRepository._();

  Future<MetaData> getMetaData() async => _metaDataService.getMetaData();
}