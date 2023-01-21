import 'package:flutter/material.dart';

class JobDetailScreenArguments {
  JobDetailScreenArguments({@required this.jobId, @required this.pdfUrl});

  JobDetailScreenArguments.fromJson(Map<String, dynamic> data)
      : this(
          jobId:
              data['jobId'] is int ? data['jobId'] : int.parse(data['jobId']),
          pdfUrl: data['pdfUrl'],
        );

  final int jobId;
  final String pdfUrl;
}
