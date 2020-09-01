import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/services/base_service.dart';

class JobMarketService {
  BaseService _baseService = BaseService();

  Future<List<JobItem>> getJobs({String faculty : '', List<int> type, List<int> industry, String text : '', String country : '', String company : '', Object location, DateTime since, int max = 20  }) async {
    try {

      Map<String,String> queryParameters = new Map<String,String>();

      if(faculty != '')
        queryParameters.addAll({
          'faculty' : faculty,
        });

      if(type != null && type.length != 0)
      {
        String typeString;

        typeString = type[0].toString();

        for (var i = 1; i < type.length; i++) {
          typeString += "," + type[i].toString();
        }

        queryParameters.addAll({
          'type' : typeString
          });
      }
        
      if(industry != null && industry.length != 0)
      {
        String industryString;

        industryString = industry[0].toString();

        for (var i = 1; i < industry.length; i++) {
          industryString += "," + industry[i].toString();
        }

        queryParameters.addAll({
          'industry' : industryString
          });
      }

      if(text != '')
        queryParameters.addAll({
          'text' : text,
        });

      if(country != '')
        queryParameters.addAll({
          'country' : country,
        });

      if(company != '')
        queryParameters.addAll({
          'company' : company,
        });

      if(location != null)
        queryParameters.addAll({
          'location' : location
        });

      if(since != null)
        queryParameters.addAll({
          'since' : since.toString()
        });
      
      queryParameters.addAll({
        'max' : max.toString()
      });

     // final res = await _baseService.post(APIConfig.JOB_MARKET_PATH + "/job", query: queryParameters);

      List<JobItem> jobItems = new List<JobItem>();

      return jobItems;

    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }

}
