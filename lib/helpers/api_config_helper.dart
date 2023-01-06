import 'package:flutter/foundation.dart';
import 'package:oth_app/config/api_config.dart';

class ApiConfigHelper {
  static ApiMode currentApiMode = ApiMode.prod;

  static String getApiUrl() {
    if (kReleaseMode) return _getApiUrlForMode(currentApiMode);

    return _getApiUrlForMode(APIConfig.apiMode);
  }

  static String _getApiUrlForMode(ApiMode apiMode) {
    switch (apiMode) {
      case ApiMode.prod:
        return APIConfig.prodApiUrl + APIConfig.apiVersionPath;
      case ApiMode.stg:
        return APIConfig.stgApiUrl + APIConfig.apiVersionPath;
      default:
        return APIConfig.prodApiUrl + APIConfig.apiVersionPath;
    }
  }
}
