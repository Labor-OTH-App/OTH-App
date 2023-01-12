import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:photo_view/photo_view.dart';

class FeedbackScreen extends StatefulWidget {
  static const routeName = '/feedback-screen';

  const FeedbackScreen({Key key}) : super(key: key);

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  AppLocalizations _loc;
  MediaQueryData queryData;

  final _contactAddressController = TextEditingController();
  final _messageController = TextEditingController();

  static bool _catMissing = false; //initially text shall be normal
  static bool _msgEmpty = false;

  static String _selectedCat;
  final categoryTypes = ['Bug', 'Feedback', 'Idea'];

  List<Uint8List> selectedImages = [];
  AssetImage emptyImg =
      const AssetImage('assets/icons/feedback/img_placeholder.png');

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _contactAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    queryData = MediaQuery.of(context);
    return Scaffold(
        appBar: AppBar(
          title: Text(_loc.feedback_title.toUpperCase()),
        ),
        body: SizedBox(
            //height: 370,
            height: 440,
            child: Padding(
                padding: const EdgeInsets.only(top: 10, left: 8, right: 8),
                child: Card(
                    elevation: 4,
                    color: const Color.fromRGBO(196, 196, 196, 1),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 10, bottom: 10, left: 8, right: 8),
                      child: Column(children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _categoryDropDownButton(),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _textFieldWidget(
                              _loc.feedback_input_contact_mail,
                              _contactAddressController),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _largeTextFieldWidget(
                              _loc.feedback_input_message, _messageController),
                        ),
                        Padding(
                            padding: const EdgeInsets.only(top: 6),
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
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text('${selectedImages.length}/3',
                                      style: const TextStyle(
                                          color: Colors.black54))),
                              const Spacer(),
                              _buildSendButton(
                                  text: _loc.feedback_btn_send,
                                  onTap: _sendFeedback),
                            ]))
                      ]),
                    )))));
  }

  Widget _categoryDropDownButton() => Container(
      //height: 48,
      width: queryData.size.width,
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8))),
      child: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8),
          child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
            value: _selectedCat,
            hint: Text(
              _loc.feedback_dropdown_area,
              style: TextStyle(
                fontSize: 15,
                color: _catMissing ? Colors.red : Colors.grey,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            onChanged: (String newCat) {
              setState(() => _selectedCat = newCat);
            },
            items: categoryTypes
                .map((String value) => DropdownMenuItem<String>(
                      value: value,
                      child: Text(value,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ))
                .toList(),
          )),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 8),
          child: Text(
              //_selectedCat.toString(),
              giveTextback(_selectedCat),
              style: const TextStyle(fontSize: 12)),
        )
      ]));

  String giveTextback(String selectedCat) {
    if (selectedCat == 'Bug') {
      return _loc.feedback_form_hint_type_bug;
    } else if (selectedCat == 'Feedback') {
      return _loc.feedback_form_hint_type_feedback;
    } else if (selectedCat == 'Idee') {
      return _loc.feedback_form_hint_type_idea;
    }

    return 'Tipp';
  }

  Widget _textFieldWidget(String hintText, TextEditingController controller) =>
      SizedBox(
        height: 48,
        child: TextField(
          controller: controller,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 2, horizontal: 6),
            filled: true,
            fillColor: Colors.white,
            hintText: hintText,
            hintStyle: const TextStyle(color: Colors.grey),
            border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(8),
                ),
                borderSide: BorderSide(
                  width: 0,
                  style: BorderStyle.none,
                )),
          ),
        ),
      );

  Widget _largeTextFieldWidget(
          String hintText, TextEditingController controller) =>
      SizedBox(
        height: 150,
        child: TextField(
          controller: controller,
          maxLines: 8,
          maxLength: 1024,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 2, horizontal: 6),
            filled: true,
            fillColor: Colors.white,
            hintText: hintText,
            hintStyle: TextStyle(color: _msgEmpty ? Colors.red : Colors.grey),
            border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(8),
                ),
                borderSide: BorderSide(
                  width: 0,
                  style: BorderStyle.none,
                )),
          ),
        ),
      );

  Widget _buildImageUploadButton({@required Function onTap}) => GestureDetector(
        onTap: () => onTap(),
        child: Container(
          width: 48,
          height: 48,
          decoration:
              const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          child: const Icon(Icons.upload_file, size: 40, color: Colors.white),
        ),
      );

  Widget _buildSelectedImageButton(
          {@required ImageProvider img, @required int iImg}) =>
      GestureDetector(
        onLongPress: () async {
          await _showImageDeleteDialog(context, iImg);
        },
        onTap: () async {
          await _showImage(context, img, iImg);
        },
        child: SizedBox(
            width: 48,
            height: 48,
            child: CircleAvatar(radius: 48, backgroundImage: img)),
      );

  Future<void> _showImage(
      BuildContext context, ImageProvider imageProvider, int iImg) async {
    await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          if (selectedImages.length <= iImg) {
            return AlertDialog(
                title: Text(_loc.feedback_alert_show_image_title),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      _loc.feedback_dialog_show_image_maximum_action_ok,
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  )
                ]);
          } else {
            return GestureDetector(
                onTap: () {
                  Navigator.of(context, rootNavigator: true).pop();
                },
                child: PhotoView(
                  imageProvider: MemoryImage(selectedImages.elementAt(iImg)),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: 5.0,
                ));
          }
        });
  }

  Widget _buildSendButton({@required String text, @required Function onTap}) =>
      //return GestureDetector(
      FloatingActionButton.extended(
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

  Future<void> _uploadImage() async {
    if (selectedImages.length < 3) {
      final XFile img =
          await ImagePicker().pickImage(source: ImageSource.gallery);
      if (img != null) {
        selectedImages.add(await img.readAsBytes());
        setState(() {});
      }
    } else {
      await _showImageMaximumDialog(context);
    }
  }

  Future<void> _showImageMaximumDialog(BuildContext context) async {
    await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              title: Text(_loc.feedback_dialog_show_image_maximum_title),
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
            ));
  }

  Future<void> _showImageDeleteDialog(BuildContext context, int iImg) async {
    await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          if (selectedImages.length <= iImg) {
            return AlertDialog(
                title:
                    Text(_loc.feedback_dialog_show_image_delete_title_no_image),
                //content: Text(message),
                actions: <Widget>[
                  TextButton(
                    child: Text(
                      _loc.feedback_dialog_show_image_delete_action_ok,
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).pop();
                    },
                  )
                ]);
          } else {
            return AlertDialog(
              title: Text(_loc.feedback_dialog_show_image_delete_title),
              //content: Text(message),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    _loc.feedback_dialog_show_image_delete_action_ok,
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
                    _loc.feedback_dialog_show_image_delete_action_cancel,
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

  Future<void> _showSendingResponseDialog(
      BuildContext context, String text) async {
    await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              title: Text(text),
              //content: Text(message),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    _loc.feedback_dialog_sending_response_ok,
                    style: TextStyle(color: Theme.of(context).primaryColor),
                  ),
                  onPressed: () {
                    FocusManager.instance.primaryFocus
                        ?.unfocus(); //solves a Bug which occurs if a feedback is send and the text field is still open
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ],
            ));
  }

  Future<void> _sendFeedback() async {
    _msgEmpty = false;
    _catMissing = false;
    if (_selectedCat == null) {
      _catMissing = true;
    }
    if (_messageController.text.isEmpty) {
      _msgEmpty = true;
    }
    if (_msgEmpty || _catMissing) {
      setState(() {});
      return;
    }
    try {
      final Map<String, dynamic> payload = {};
      final Map<String, dynamic> ai = {};

      payload['category'] = _selectedCat;
      payload['message'] = _messageController.text;

      if (Platform.isAndroid) {
        ai['OS'] = 'Android';
        payload['additionalInfo'] = ai;
      } else if (Platform.isIOS) {
        ai['OS'] = 'iOS';
        payload['additionalInfo'] = ai;
      }

      if (_contactAddressController.text.isNotEmpty) {
        payload['contactAddress'] = _contactAddressController.text;
      }

      if (selectedImages.isNotEmpty) {
        final imgArray =
            List.filled(selectedImages.length, '', growable: false);
        for (var iImg = 0; iImg < selectedImages.length; iImg++) {
          imgArray[iImg] =
              'data:image/png;base64,${base64Encode(selectedImages.elementAt(iImg))}';
        }
        payload['images'] = imgArray;
      }

      const apiUrl = APIConfig.stgApiUrl + APIConfig.apiVersionPath;
      final response =
          await http.Client().post(Uri.parse(apiUrl + APIConfig.feedbackPath),
              headers: <String, String>{
                'Content-Type': 'application/json',
              },
              body: json.encode(payload));
      if (response.statusCode >= 200 && response.statusCode <= 299) {
        //success - do nothing
      } else {
        throw Exception('FeedbackFailed');
      }
      await _showSendingResponseDialog(
          context, _loc.feedback_dialog_sending_response_success);
      //reset screen
      selectedImages.clear();
      _catMissing = false;
      _msgEmpty = false;
      _selectedCat = null;
      _contactAddressController.clear();
      _messageController.clear();
      setState(() {});
    } on Exception catch (error, stacktrace) {
      await _showSendingResponseDialog(
          context, _loc.feedback_dialog_sending_response_error);
      AppLogger.e('Error while sending feedback.', error, stacktrace);
      return Future.error(error);
    }
  }
}
