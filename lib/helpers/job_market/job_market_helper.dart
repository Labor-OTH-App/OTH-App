import 'package:oth_app/models/job_market/job_filter_options.dart';

class JobMarketHelper {
  static List<int> jobIndustryListToIdList(List<JobIndustry> list) {
    var idList = new List<int>.empty(growable: true);

    for (int i = 0; i < list.length; i++) {
      idList.add(list[i].id);
    }
    //print("industries IDs: "+ idList.toString());
    return idList;
  }

  static List<int> jobIndustryListToKeyList(
      List<JobIndustry> list, List<JobIndustry> allIndustries) {
    var keyList = new List<int>.empty(growable: true);

    for (int i = 0; i < list.length; i++) {
      for (int k = 0; k < allIndustries.length; k++) {
        if (list[i].id == allIndustries[k].id) {
          keyList.add(k);
        }
      }
    }
    //print("industries Keys: "+ keyList.toString());
    return keyList;
  }

  static List<int> jobTypeListToIdList(List<JobType> list) {
    var idList = new List<int>.empty(growable: true);

    for (int i = 0; i < list.length; i++) {
      idList.add(list[i].id);
    }
    return idList;
  }

  static List<int> jobTypeListToKeyList(
      List<JobType> list, List<JobType> allJobTypes) {
    var keyList = new List<int>.empty(growable: true);

    for (int i = 0; i < list.length; i++) {
      for (int k = 0; k < allJobTypes.length; k++) {
        if (list[i].id == allJobTypes[k].id) {
          keyList.add(k);
        }
      }
    }
    //print("industries Keys: "+ keyList.toString());
    return keyList;
  }
}
