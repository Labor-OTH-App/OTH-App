import 'dart:async';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';
import 'package:oth_app/screens/show_pdf_from_data_screen.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:oth_app/models/job_market/job_item_details.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/job_market/job_detail_screen_arguments.dart';

class JobItemDetailScreen extends StatefulWidget {
  static const routeName = "/job_item_detail_screen";

  const JobItemDetailScreen({Key key}) : super(key: key);

  @override
  _JobItemDetailScreenState createState() => _JobItemDetailScreenState();
}

class _JobItemDetailScreenState extends State<JobItemDetailScreen> {
  final jobMarketRepo = JobMarketRepository.instance;

  JobItemDetails _jobItemDetails;

  Future<PDFDocument> _pdfFuture;
  Future<JobItemDetails> _jobItemDetailFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Start loading the data and the pdf as early as possible
    JobDetailScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;
    _jobItemDetailFuture = jobMarketRepo.getJobById(arguments.jobId);
    _pdfFuture = PDFDocument.fromURL(arguments.pdfUrl);
  }

  Widget _buildPdfButton({@required Widget errorContent}) {
    return FutureBuilder(
      future: _pdfFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData) {
            return ListTile(
              leading: const ImageIcon(AssetImage("assets/icons/job_market/pdf.png"),
                  size: 22, color: Colors.black),
              title: const Text("Weitere Details anzeigen",
                  style: TextStyle(color: Colors.blue)),
              onTap: () => Navigator.of(context).pushNamed(
                  ShowPdfFromDataScreen.routeName,
                  arguments: PdfDataScreenArguments(
                      pdf: snapshot.data, pdfUrl: _jobItemDetails.url)),
            );
          } else {
            return errorContent;
          }
        } else {
          return const SizedBox();
        }
      },
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 8.0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: <Widget>[
                    SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          ListTile(
                            title: Text(
                              _jobItemDetails.title.toUpperCase(),
                              style: const TextStyle(fontSize: 17),
                            ),
                            trailing: Container(
                                height: 85,
                                width: 85,
                                decoration: BoxDecoration(
                                    image: DecorationImage(
                                  image: NetworkImage(_jobItemDetails.logo),
                                ))),
                          ),
                          ListTile(
                            leading: const ImageIcon(
                                AssetImage(
                                    "assets/icons/nav_menu/graduate_cap.png"),
                                size: 22,
                                color: Colors.black),
                            title: Text(
                              _jobItemDetails.faculties.join(", "),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          ListTile(
                            leading: const ImageIcon(
                                AssetImage(
                                    "assets/icons/job_market/hotel-with-three-floors.png"),
                                size: 20,
                                color: Colors.black),
                            title: Text(
                              _jobItemDetails.company,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          ListTile(
                            leading: const ImageIcon(
                                AssetImage(
                                    "assets/icons/job_market/map-placeholder.png"),
                                size: 20,
                                color: Colors.black),
                            title: Text(
                              _jobItemDetails.country,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          ListTile(
                            leading: const ImageIcon(
                                AssetImage(
                                    "assets/icons/job_market/round-account-button-with-user-inside.png"),
                                size: 20,
                                color: Colors.black),
                            title: Text(
                              "${_jobItemDetails.contactForename} ${_jobItemDetails.contactSurname}\n${_jobItemDetails.contactEmail}",
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          ListTile(
                            leading: const ImageIcon(
                                AssetImage(
                                    "assets/icons/job_market/internet.png"),
                                size: 20,
                                color: Colors.black),
                            title: const Text("Website Jobbörse",
                                style: TextStyle(color: Colors.blue)),
                            onTap: () => launchURL(_jobItemDetails.websiteUrl),
                          ),
                          _buildPdfButton(
                            errorContent: ListTile(
                              leading: const ImageIcon(
                                  AssetImage(
                                      "assets/icons/job_market/rounded-info-button.png"),
                                  size: 20,
                                  color: Colors.black),
                              title: Text(
                                _jobItemDetails.text,
                                style: const TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Align(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10.0, bottom: 4.0),
                  child: Text(
                    DateFormat("dd.MM.yyyy")
                        .format(_jobItemDetails.creationDate),
                    style: const TextStyle(color: Colors.black38),
                  ),
                ),
                alignment: Alignment.bottomRight,
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("DETAILS"),
      ),
      body: Center(
          child: FutureBuilder(
        future: _jobItemDetailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (!snapshot.hasError && snapshot.hasData) {
              _jobItemDetails = snapshot.data;
              return _buildContent();
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text(
                      "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              );
            }
          } else {
            return LoadingIndicator(context).get();
          }
        },
      )),
    );
  }
}
