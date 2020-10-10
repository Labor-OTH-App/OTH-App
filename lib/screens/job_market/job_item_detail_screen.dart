import 'package:flutter/material.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class JobItemDetailScreen extends StatefulWidget {
  static const routeName = "/job_item_detail_screen";

  @override
  _JobItemDetailScreenState createState() => _JobItemDetailScreenState();
}

class _JobItemDetailScreenState extends State<JobItemDetailScreen> {
  final jobMarketRepo = JobMarketRepository.instance;

  JobItemDetails _jobItemDetails;

  Widget _buildContent() {
    // Todo: Implement showing the actual details using a proper design
    return Column(
      children: [
        Text(_jobItemDetails.id.toString()),
        Text(_jobItemDetails.title),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    int jobId = ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text("DETAILS"),
      ),
      body: Center(
        child: FutureBuilder(
          future: jobMarketRepo.getJobById(jobId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (!snapshot.hasError && snapshot.hasData) {
                _jobItemDetails = snapshot.data;

                return _buildContent();
              }
              else
                return Center(
                  child: Text("Ups, es ist ein Fehler beim Laden der Jobdetails aufgetreten. Bitte versuche es später erneut."),
                );
            }
            else
              return LoadingIndicator(context).get();
          },
        )
      ),
    );
  }
}