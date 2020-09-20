import 'package:url_launcher/url_launcher.dart';


/// Function to open the given url in the browser
launchURL(String url) async {
  if (await canLaunch(url)) {
    await launch(url);
  } else {
    throw Exception("Could not launch $url");
  }
}