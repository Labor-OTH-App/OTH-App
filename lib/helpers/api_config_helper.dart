import 'package:flutter/foundation.dart';
import 'package:oth_app/config/api_config.dart';

class ApiConfigHelper {
  static ApiMode currentApiMode = ApiMode.Prod;
  static String getApiUrl() {
    if(kReleaseMode)
      return _getApiUrlForMode(currentApiMode);

    return _getApiUrlForMode(APIConfig.API_MODE);
  }

  static String _getApiUrlForMode(ApiMode apiMode) {
    switch (apiMode) {
      case ApiMode.Prod:
        return APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;
      case ApiMode.Stg:
        return APIConfig.STG_API_URL + APIConfig.API_VERSION_PATH;
      default:
        return APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH;
    }
  }
}
