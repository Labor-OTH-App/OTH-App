library job_market_helper;

import 'package:oth_app/models/job_market/job_filter_options.dart';

List<int> jobIndustryListToIdList(List<JobIndustry> list) {
  final idList = List<int>.empty(growable: true);

  for (int i = 0; i < list.length; i++) {
    idList.add(list[i].id);
  }
  //print("industries IDs: "+ idList.toString());
  return idList;
}

List<int> jobIndustryListToKeyList(
  List<JobIndustry> list,
  List<JobIndustry> allIndustries,
) {
  final keyList = List<int>.empty(growable: true);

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

List<int> jobTypeListToIdList(List<JobType> list) {
  final idList = List<int>.empty(growable: true);

  for (int i = 0; i < list.length; i++) {
    idList.add(list[i].id);
  }
  return idList;
}

List<int> jobTypeListToKeyList(List<JobType> list, List<JobType> allJobTypes) {
  final keyList = List<int>.empty(growable: true);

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
