import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:http/http.dart' as http;
//import 'package:photo_view/photo_view.dart';


class FeedbackScreen extends StatefulWidget {
  static const routeName = "/feedback-screen";

  const FeedbackScreen({Key key}) : super(key: key);

  @override
  _FeedbackScreenState createState() {
    return _FeedbackScreenState();
  }
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  MediaQueryData queryData;

  final _contactAddressController = TextEditingController();
  final _messageController = TextEditingController();

  static bool _catMissing = false; //initially text shall be normal
  static bool _msgEmpty = false;

  static String _selectedCat;
  final categoryTypes = ['Bug', 'Feedback', 'Idee'];

  List<Uint8List> selectedImages = [];
  AssetImage emptyImg =
      const AssetImage("assets/icons/feedback/img_placeholder.png");

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _contactAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    queryData = MediaQuery.of(context);
    return Scaffold(
        appBar: AppBar(
          title: const Text("Feedback"),
        ),
        body: SizedBox(
            height: 370,
            child: Padding(
                padding:
                    const EdgeInsets.only(top: 10.0, left: 8.0, right: 8.0),
                child: Card(
                    elevation: 4,
                    color: const Color.fromRGBO(196, 196, 196, 1),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 10.0, bottom: 10.0, left: 8.0, right: 8.0),
                      child: Column(children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: _categoryDropDownButton(),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: _textFieldWidget("Kontaktadresse (optional)",
                              _contactAddressController),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: _largeTextFieldWidget(
                              "Gib hier deine Nachricht ein...",
                              _messageController),
                        ),
                        Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Row(children: <Widget>[
                              _buildImageUploadButton(onTap: _uploadImage),
                              _buildSelectedImageButton(
                                  img: selectedImages.isNotEmpty
                                      ? MemoryImage(selectedImages.elementAt(0))
                                      : emptyImg,
                                  iImg: 0),
                              _buildSelectedImageButton(
                                  img: selectedImages.length >= 2
                                      ? MemoryImage(selectedImages.elementAt(1))
                                      : emptyImg,
                                  iImg: 1),
                              // _buildSelectedImageButton(
                              //     img: selectedImages.length == 3
                              //         ? MemoryImage(selectedImages.elementAt(2))
                              //         : emptyImg,
                              //     iImg: 2),
                              Padding(
                                  padding: const EdgeInsets.only(left: 4.0),
                                  child: Text('${selectedImages.length}/3',
                                      style: const TextStyle(
                                          color: Colors.black54))),
                              const Spacer(),
                              _buildSendButton(
                                  text: "Senden", onTap: _sendFeedback),
                            ]))
                      ]),
                    )))));
  }

  Widget _categoryDropDownButton() {
    return Container(
      height: 48,
      width: queryData.size.width,
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8))),
      child: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8.0),
        child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
          value: _selectedCat,
          hint: Text(
            "Bereich",
            style: TextStyle(
              fontSize: 15.0,
              color: _catMissing ? Colors.red : Colors.grey,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          onChanged: (String newCat) {
            setState(() {
              _selectedCat = newCat;
            });
          },
          items: categoryTypes.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
        )),
      ),
    );
  }

  Widget _textFieldWidget(String hintText, TextEditingController controller) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 15.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.grey),
          border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(8.0),
              ),
              borderSide: BorderSide(
                width: 0,
                style: BorderStyle.none,
              )),
        ),
      ),
    );
  }

  Widget _largeTextFieldWidget(
      String hintText, TextEditingController controller) {
    return SizedBox(
      height: 150,
      child: TextField(
        controller: controller,
        maxLines: 8,
        maxLength: 1024,
        style: const TextStyle(
          fontSize: 15.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          hintStyle: TextStyle(color: _msgEmpty ? Colors.red : Colors.grey),
          border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(8.0),
              ),
              borderSide: BorderSide(
                width: 0,
                style: BorderStyle.none,
              )),
        ),
      ),
    );
  }

  Widget _buildImageUploadButton({@required Function onTap}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: 48,
        height: 48,
        decoration:
            const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
        child: const Icon(Icons.upload_file, size: 40, color: Colors.white),
      ),
    );
  }

  Widget _buildSelectedImageButton(
      {@required ImageProvider img, @required int iImg}) {
    return GestureDetector(
      onLongPress: () => [_showImageDeleteDialog(context, iImg)],
      onTap: () => [_showImage(context, img, iImg)],
      child: SizedBox(
          width: 48,
          height: 48,
          child: CircleAvatar(radius: 48, backgroundImage: img)),
    );
  }

  void _showImage(BuildContext context, ImageProvider imageProvider, int iImg) {
    showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          if (selectedImages.length <= iImg) {
            return AlertDialog(
                title: const Text("Hier noch kein Bild hochgeladen!"),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      'Ok',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  )
                ]);
          } else {
            //return selectedImages.clear();
            return AlertDialog(title: const Text("Wollen Sie das Bild löschen?"),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      'Ja',
                      style: TextStyle(color: Theme
                          .of(context)
                          .primaryColor),
                    ),
                    onPressed: () {
                      selectedImages.clear();
                      setState(() {});
                      Navigator.of(context, rootNavigator: true).pop();

                      //(context as Element).reassemble();
                    },
                  )
                ]);
          } else {
            //return selectedImages.clear();
            return AlertDialog(title: const Text("Wollen Sie das Bild löschen?"),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      'Ja',
                      style: TextStyle(color: Theme
                          .of(context)
                          .primaryColor),
                    ),
                    onPressed: () {
                      selectedImages.clear();
                      setState(() {});
                      Navigator.of(context, rootNavigator: true).pop();

                      //(context as Element).reassemble();
                    },
                  ),
                  TextButton(
                    child: Text(
                      'Nein',
                      style: TextStyle(color: Theme
                          .of(context)
                          .primaryColor),
                    ),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  )
                ]);
            // return GestureDetector(onTap: () {
            //   Navigator.of(context, rootNavigator: true).pop();
            // },
            //     child: PhotoView(
            //   imageProvider: MemoryImage(selectedImages.elementAt(iImg)),
            //   minScale: PhotoViewComputedScale.contained,
            //   maxScale: 5.0,
            //     ));
          }
        });
  }

  Widget _buildSendButton({@required String text, @required Function onTap}) {
    //return GestureDetector(
    return FloatingActionButton.extended(
      //onTap: () => onTap(),
      onPressed: onTap,
      label: Text(text),
      icon: const Icon(Icons.forward_to_inbox),
      backgroundColor: Colors.black,
/*      child: Container(
        //width: queryData.size.width * 0.21,
        width: 20,
        height: 48,
        decoration: BoxDecoration(
            color: Colors.black, borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.only(left: 6.0, right: 6.0, top: 12.0),
          child: Text(text,
              style: const TextStyle(color: Colors.white, fontSize: 18.0),
              textAlign: TextAlign.center,
              maxLines: 1),
        ),
      ),*/
    );
  }

  Future<void> _uploadImage() async {
    if (selectedImages.length < 3) {
      XFile img = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (img != null) {
        selectedImages.add(await img.readAsBytes());
        setState(() {});
      }
    } else {
      _showImageMaximumDialog(context);
    }
  }

  void _showImageMaximumDialog(BuildContext context) {
    showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Maximale Anzahl an Bilder bereits erreicht!"),
            //content: Text(message),
            actions: <Widget>[
              TextButton(
                child: Text(
                  'Ok',
                  style: TextStyle(color: Theme.of(context).primaryColor),
                ),
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
              ),
            ],
          );
        });
  }

  void _showImageDeleteDialog(BuildContext context, int iImg) {
    showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          if (selectedImages.length <= iImg) {
            return AlertDialog(
                title: const Text("Hier noch kein Bild hochgeladen!"),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      'Ok',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  )
                ]);
          } else {
            return AlertDialog(
              title: const Text("Dieses Bild wirklich löschen?"),
              //content: Text(message),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    'Ok',
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                  onPressed: () {
                    selectedImages.removeAt(iImg);
                    setState(() {});
                    Navigator.of(context, rootNavigator: true).pop();
                  },
                ),
                TextButton(
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).pop();
                  },
                ),
              ],
            );
          }
        });
  }

  void _showSendingResponseDialog(BuildContext context, String text) {
    showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(text),
            //content: Text(message),
            actions: <Widget>[
              TextButton(
                child: Text(
                  'Ok',
                  style: TextStyle(color: Theme.of(context).primaryColor),
                ),
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus(); //solves a Bug which occurs if a feedback is send and the text field is still open
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          );
        });
  }

  void _sendFeedback() async {
    _msgEmpty = false;
    _catMissing = false;
    print("_sendFeedback");
    if (_selectedCat == null) {
      _catMissing = true;
      print("_catMissing");
    }
    if (_messageController.text.isEmpty) {
      _msgEmpty = true;
      print("_msgEmpty");
    }
    if (_msgEmpty || _catMissing) {
      setState(() {});
      return;
    }
    try {
      print("here");
      Map<String, dynamic> payload = {};
      Map<String, dynamic> ai = {};

      payload["category"] = _selectedCat;
      payload["message"] = _messageController.text;

      if (Platform.isAndroid) {
        ai["OS"] = "Android";
        payload["additionalInfo"] = ai;
      } else if (Platform.isIOS) {
        ai["OS"] = "iOS";
        payload["additionalInfo"] = ai;
      }

      if (_contactAddressController.text.isNotEmpty) {
        payload["contactAddress"] = _contactAddressController.text;
      }

      if (selectedImages.isNotEmpty) {
        var imgArray = List.filled(selectedImages.length, "", growable: false);
        for (var iImg = 0; iImg < selectedImages.length; iImg++) {
          imgArray[iImg] = "data:image/png;base64," +
              base64Encode(selectedImages.elementAt(iImg));
        }
        payload["images"] = imgArray;
      }

      const apiUrl = APIConfig.STG_API_URL + APIConfig.API_VERSION_PATH;
      final response =
          await http.Client().post(Uri.parse(apiUrl + APIConfig.FEEDBACK_PATH),
              headers: <String, String>{
                'Content-Type': 'application/json',
              },
              body: json.encode(payload));
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        //success - do nothing
      } else {
        //print(response.body);
        throw Exception('FeedbackFailed');
      }
      _showSendingResponseDialog(context, "Feedback erfolgreich gesendet!");
      //reset screen
      selectedImages.clear();
      _catMissing = false;
      _msgEmpty = false;
      _selectedCat = null;
      _contactAddressController.clear();
      _messageController.clear();
      setState(() {});
    } catch (error, stacktrace) {
      _showSendingResponseDialog(context,
          "Fehler beim Senden des Feedbacks! Bitte später noch einmal versuchen.");
      AppLogger.e("Error while sending feedback.", error, stacktrace);
      return Future.error(error);
    }
  }
}
