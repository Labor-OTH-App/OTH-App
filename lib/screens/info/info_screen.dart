import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:package_info/package_info.dart';
import 'package:rating_dialog/rating_dialog.dart';

class InfoScreen extends StatelessWidget {
  static const routeName = "/info-screen";

  const InfoScreen({Key key}) : super(key: key);

  Widget _buildInfosEntry(String title, Color textColor, Color backgroundColor,
      Function onPressed) {
    return Semantics(
      label: title,
      child: Card(
        elevation: 4,
        child: MaterialButton(
          minWidth: double.infinity,
          height: 48,
          onPressed: onPressed,
          color: backgroundColor,
          textColor: textColor,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var boxColor = Theme.of(context).primaryColor;
    var textColor = Theme.of(context).colorScheme.secondary;

    Future<String> getVersionNumber() async {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Infos"),
      ),
      body: Center(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                  "Impressum",
                  textColor,
                  boxColor,
                  () => Navigator.of(context)
                      .pushNamed(CopyrightScreen.routeName)),
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                  "Datenschutzerklärung",
                  textColor,
                  boxColor,
                  () => Navigator.of(context)
                      .pushNamed(DsgvoStatementScreen.routeName)),
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                  "Danksagungen",
                  textColor,
                  boxColor,
                  () => Navigator.of(context)
                      .pushNamed(AcknowledgementsScreen.routeName)),
              //SizedBox(height: 10,),
              const Divider(
                  color: Colors.black54,
                  thickness: 4,
                  indent: 20,
                  endIndent: 20),
              _buildInfosEntry(
                  "App bewerten",
                  textColor,
                  boxColor,
                      () => showRatingDialog(context)),
              _buildInfosEntry(
                  "Feedback geben",
                  textColor,
                  boxColor,
                  () => Navigator.of(context)
                      .pushNamed(FeedbackScreen.routeName)),
              FutureBuilder(
                future: getVersionNumber(),
                builder:
                    (BuildContext context, AsyncSnapshot<String> snapshot) =>
                        Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: MaterialButton(
                      onPressed: () => {},
                      child: Text(
                        snapshot.hasData
                            ? 'Version ${snapshot.data}'
                            : "Loading ...",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black38,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showRatingDialog(BuildContext context) {
    RatingDialog ratingDialog = RatingDialog(
      title: const Text(
        'Bewerte die OTH App',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      message: const Text(
        'Wie findest du die App?',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15),
      ),
      image: Image.asset(
        "assets/images/othr_logo.png",
        height: 100,
        width: 100,
      ),
      commentHint: 'Kommentar',
      submitButtonText: 'Bewerten',
        onSubmitted: (response) {
          print('rating: ${response.rating}, comment: ${response.comment}');

          // TODO redirect to feedback screen
          if (response.rating < 3.0) {


          } else {
            onSubmitRating();
          }
        },
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ratingDialog,
    );
  }

  /// Shows an iOS / Android system dialog where you can directly rate the app
  /// in the App Store / Google Play or redirects to the page if not available
  /// NOTE: - The dialog only appears in RELEASE MODE
  ///       - On Android the dialog only appears if the time limit has not been
  ///         exceeded
  ///         (See Quotas:
  ///         https://developer.android.com/guide/playcore/in-app-review )
  void onSubmitRating() async {
    InAppReview _inAppReview = InAppReview.instance;

    if (await _inAppReview.isAvailable()) {
      _inAppReview.requestReview();
    } else {
      _inAppReview.openStoreListing(
        appStoreId: '1524480890',
      );
    }
  }

}
