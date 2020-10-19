import 'dart:async';

import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/job_market/job_detail_screen_arguments.dart';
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

  Future<PDFDocument> pdfFuture;
  Future<JobItemDetails> jobItemDetailFuture;

  void didChangeDependencies() {
    super.didChangeDependencies();

    // Start loading the data and the pdf as early as possible
    JobDetailScreenArguments arguments = ModalRoute.of(context).settings.arguments;
    this.jobItemDetailFuture = jobMarketRepo.getJobById(arguments.jobId);
    this.pdfFuture = PDFDocument.fromURL(arguments.pdfUrl);
  }

  Widget _buildContent(JobItemDetails jobItemDetails) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 8.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: CustomScrollView(
          slivers: <Widget>[
            // Text(jobItemDetails.title.toUpperCase()),
            // SizedBox(height: 15),
            SliverList(
              delegate: SliverChildListDelegate(
                [
                  ListTile(
                    leading: Icon(Icons.school, color: Colors.black),
                    title: Text(
                      jobItemDetails.faculties.join(", "),
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.business, color: Colors.black),
                    title: Text(
                      jobItemDetails.company,
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.location_on, color: Colors.black),
                    title: Text(
                      jobItemDetails.country,
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.account_circle, color: Colors.black),
                    title: Text(
                      "${jobItemDetails.contactForename} ${jobItemDetails.contactSurname}\n${jobItemDetails.contactEmail}",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.blur_circular, color: Colors.black),
                    title: InkWell(
                      child: Text(jobItemDetails.websiteUrl, style: TextStyle(color: Colors.blue)),
                      onTap: () => launchURL(jobItemDetails.websiteUrl),
                    ),
                  ),
                  _buildPdfButton(),
                  ListTile(
                    leading: Icon(Icons.info, color: Colors.black),
                    title:  Text(
                      jobItemDetails.text,
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfButton() {
    return FutureBuilder(
      future: pdfFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData)
            return ListTile(
              leading: Icon(Icons.picture_as_pdf, color: Colors.black),
              title: InkWell(
                child: Text("Detail PDF", style: TextStyle(color: Colors.blue)),
                onTap: () => print("PDF successfully loaded") // Todo: Implement showing PDF,
              ),
            );
          else
            return SizedBox();
        }
        else
          return SizedBox();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("DETAILS"),
      ),
      body: Center(
          child: FutureBuilder(
            future: this.jobItemDetailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (!snapshot.hasError && snapshot.hasData)
                  //return Text("Loaded");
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