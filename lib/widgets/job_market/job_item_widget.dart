import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:oth_app/models/job_market/job_Item.dart';

class JobItemWidget extends StatefulWidget {
  final JobItem jobItem;

  JobItemWidget(this.jobItem);

  @override
  _JobItemWidgetState createState() => _JobItemWidgetState(jobItem);
}

class _JobItemWidgetState extends State<JobItemWidget> {
  final JobItem jobItem;

  _JobItemWidgetState(this.jobItem);

/*  void _openjobItem(BuildContext context) {
    Navigator.pushNamed(context, JobItemWebviewScreen.routeName,
        arguments: jobItem);
  }*/

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
        child: Card(
          elevation: 5,
          margin: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 16.0),
          shadowColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding:
                          EdgeInsets.only(left: 10.0, top: 7.0, bottom: 10.0),
                      child: Text(jobItem.title,
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                            fontWeight: FontWeight.normal),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 7.0),
                      child: Wrap(
                        children: <Widget>[
                          const Icon(Icons.location_city,
                          size: 20,),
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
                      padding:
                          EdgeInsets.only(left: 7.0, top: 3.0, bottom: 3.0),
                      child: Wrap(
                        children: <Widget>[
                          const Icon(
                            Icons.place,
                            size: 20,
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 7.0, top: 2.0),
                            child: Text(
                              jobItem.country,
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  IconButton(
                    icon: Icon(Icons.bookmark_border),
                    iconSize: 30,
                    onPressed: () {
                      setState(() {});
                    },
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 7.0, bottom: 7.0, top: 30.0),
                    child: Text(
                      DateFormat.yMd("de_DE").format(jobItem.date).toString(),
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                          fontWeight: FontWeight.normal),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
