import 'package:oth_app/models/job_market/job_filter_options.dart';

class JobMarketHelper{

  static List<int> jobIndustryListToIdList(List<JobIndustry> list){
    var idList = new List<int>();

    for(int i = 0; i < list.length; i++){
      idList.add(list[i].id);
    }
    return idList;
  }

  static List<int> jobTypeListToIdList(List<JobType> list){
    var idList = new List<int>();

    for(int i = 0; i < list.length; i++){
      idList.add(list[i].id);
    }
    return idList;
  }
}