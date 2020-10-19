import 'dart:async';

import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/job_market/job_detail_screen_arguments.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/screens/show_pdf_from_data_screen.dart';
import 'package:oth_app/widgets/loading_indicator.dart';


class JobItemDetailScreen extends StatefulWidget {
  static const routeName = "/job_item_detail_screen";

  @override
  _JobItemDetailScreenState createState() => _JobItemDetailScreenState();
}

class _JobItemDetailScreenState extends State<JobItemDetailScreen> {
  final jobMarketRepo = JobMarketRepository.instance;

  JobItemDetails _jobItemDetails;

  Future<PDFDocument> _pdfFuture;
  Future<JobItemDetails> _jobItemDetailFuture;

  void didChangeDependencies() {
    super.didChangeDependencies();

    // Start loading the data and the pdf as early as possible
    JobDetailScreenArguments arguments = ModalRoute.of(context).settings.arguments;
    this._jobItemDetailFuture = jobMarketRepo.getJobById(arguments.jobId);
    this._pdfFuture = PDFDocument.fromURL(arguments.pdfUrl);
  }

  Widget _buildPdfButton({@required Widget errorContent}) {
    return FutureBuilder(
      future: _pdfFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData)
            return ListTile(
                leading: Icon(Icons.picture_as_pdf, color: Colors.black),
                title: Text("Detail PDF anzeigen", style: TextStyle(color: Colors.blue)),
                onTap: () => Navigator.of(context).pushNamed(ShowPdfFromDataScreen.routeName, arguments: snapshot.data),
            );
          else
            return errorContent;
        }
        else
          return SizedBox();
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 15, right: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: MediaQuery.of(context).size.width * 0.6,
            child: Text(_jobItemDetails.title.toUpperCase(), style: TextStyle(fontSize: 17),),
          ),
          Align(
            alignment: Alignment.topRight,
            child: Container(
                height: 75,
                width: 75,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(_jobItemDetails.logo),
                    )
                )
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Expanded(
      child: CustomScrollView(
        slivers: <Widget>[
          SliverList(
            delegate: SliverChildListDelegate(
              [
                ListTile(
                  leading: Icon(Icons.school, color: Colors.black),
                  title: Text(
                    _jobItemDetails.faculties.join(", "),
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.business, color: Colors.black),
                  title: Text(
                    _jobItemDetails.company,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.location_on, color: Colors.black),
                  title: Text(
                    _jobItemDetails.country,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.account_circle, color: Colors.black),
                  title: Text(
                    "${_jobItemDetails.contactForename} ${_jobItemDetails.contactSurname}\n${_jobItemDetails.contactEmail}",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.blur_circular, color: Colors.black),
                  title: Text("Website Jobbörse", style: TextStyle(color: Colors.blue)),
                  onTap: () => launchURL(_jobItemDetails.websiteUrl),
                ),
                _buildPdfButton(
                  errorContent: ListTile(
                    leading: Icon(Icons.info, color: Colors.black),
                    title:  Text(
                      _jobItemDetails.text,
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 8.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Column(
          children: [
            _buildHeader(),
            _buildBody()
          ]
        ),
      ),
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
            future: this._jobItemDetailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                if (!snapshot.hasError && snapshot.hasData) {
                  _jobItemDetails = snapshot.data;
                  return _buildContent();
                }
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