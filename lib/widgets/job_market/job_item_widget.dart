import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/data/job_market/job_market_favorite_jobs_store.dart';
import 'package:oth_app/data/job_market/job_market_store.dart';
import 'package:oth_app/models/job_market/job_Item.dart';
import 'package:oth_app/screens/job_market/job_market_webview_screen.dart';

class JobItemWidget extends StatefulWidget {
  final JobItem jobItem;

  JobItemWidget(this.jobItem);

  @override
  _JobItemWidgetState createState() => _JobItemWidgetState(jobItem);
}

class _JobItemWidgetState extends State<JobItemWidget> {
  final JobItem jobItem;
  final JobMarketStore _jobMarketStore = JobMarketStore.instance;
  final JobMarketFavoriteJobsStore _jobMarketFavoriteJobsStore =
      JobMarketFavoriteJobsStore.instance;

  _JobItemWidgetState(this.jobItem);

  void _openJobItem(BuildContext context) {
    Navigator.pushNamed(context, JobItemWebviewScreen.routeName,
        arguments: jobItem);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
        child: new GestureDetector(
          onTap: () => _openJobItem(context),
          child: Card(
            elevation: 5,
            margin: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 2.0),
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 10.0, top: 7.0, bottom: 3.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    jobItem.title,
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(jobItem.isFavorite
                                      ? Icons.bookmark
                                      : Icons.bookmark_border),
                                  iconSize: 30,
                                  onPressed: () async {
                                    setState(() {
                                      jobItem.isFavorite = !jobItem.isFavorite;
                                    });
                                    if (jobItem.isFavorite) {
                                      bool isAlreadyInList = false;
                                      List<JobItem> favoriteJobs = [];
                                      favoriteJobs =
                                          await _jobMarketFavoriteJobsStore
                                              .getAll();

                                      for (int i = 0;
                                          i < favoriteJobs.length;
                                          i++) {
                                        if (jobItem.id == favoriteJobs[i].id) {
                                          isAlreadyInList = true;
                                          break;
                                        }
                                      }
                                      if (!isAlreadyInList) {
                                        favoriteJobs.clear();
                                        favoriteJobs.add(jobItem);
                                        await _jobMarketFavoriteJobsStore
                                            .insert(favoriteJobs);
                                      }
                                    } else {
                                      await _jobMarketFavoriteJobsStore
                                          .delete(jobItem);


                                      List<JobItem> favoriteJobs = [];
                                      favoriteJobs =
                                      await _jobMarketFavoriteJobsStore
                                          .getAll();


                                      // change isFavorite in jobs list for the case in favorite screen job is unmarked
                                      List<JobItem> jobsList = [];
                                      jobsList = await _jobMarketStore.getAll();

                                      for (int i = 0;
                                          i < jobsList.length;
                                          i++) {
                                        if (jobItem.id == jobsList[i].id) {
                                            jobsList[i].isFavorite =
                                                jobItem.isFavorite;
                                          break;
                                        }
                                      }
                                      await _jobMarketStore.update(jobsList);
                                    }
                                    setState(() {
                                      BlocProvider.of<JobMarketBloc>(context)
                                          .add(UpdateJobMarket());
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 7.0),
                            child: Wrap(
                              children: <Widget>[
                                const Icon(
                                  Icons.location_city,
                                  size: 20,
                                ),
                                Padding(
                                  padding: EdgeInsets.only(left: 7.0, top: 3.0),
                                  child: Text(
                                    jobItem.company,
                                  ),
                                )
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                                left: 7.0, top: 3.0, bottom: 0.0),
                            child: Wrap(
                              children: <Widget>[
                                const Icon(
                                  Icons.place,
                                  size: 20,
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      left: 7.0, top: 2.0, bottom: 8.0),
                                  child: Text(
                                    jobItem.country,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          /*Padding(
                          padding: EdgeInsets.only(right: 7.0, bottom: 7.0),
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              DateFormat.yMd("de_DE")
                                  .format(jobItem.date)
                                  .toString(),
                              textAlign: TextAlign.end,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.normal),
                            ),
                          ),
                        ),*/
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
