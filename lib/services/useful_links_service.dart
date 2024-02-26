import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/useful_links/useful_link_container.dart';
import 'package:oth_app/services/base_service.dart';

class UsefulLinksService {
  final BaseService _baseService = BaseService();

  Future<UsefulLinkContainer> getUsefulLinksContainer() async {
    final response = await _baseService.get(APIConfig.usefulLinksContainerPath);

    return UsefulLinkContainer.fromJson(response.data);
  }
}
