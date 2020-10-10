import 'package:flutter/material.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class JobItemDetailScreen extends StatelessWidget {
  static const routeName = "/job_item_detail_screen";

  final jobMarketRepo = JobMarketRepository.instance;

  Widget _buildContent(JobItemDetails jobItemDetails) {
    // Todo: Implement showing the actual details using a proper design
    return Column(
      children: [
        Text("Title: " + jobItemDetails.title,),
        SizedBox(height: 15),
        Text("URL: " + jobItemDetails.url),
        SizedBox(height: 15),
        Text("Text: " + jobItemDetails.text),
        SizedBox(height: 15),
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
                if (!snapshot.hasError && snapshot.hasData)
                  return _buildContent(snapshot.data);
                else
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Ups, es ist ein Fehler beim Laden der Jobdetails aufgetreten. Bitte versuche es später erneut.", textAlign: TextAlign.center, style: TextStyle(fontSize: 18,),),
                      ],
                    ),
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