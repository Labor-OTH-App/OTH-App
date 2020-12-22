import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class FeedbackScreen extends StatefulWidget {
  static const routeName = "/feedback-screen";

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

  static String _selectedCat = null;
  final categoryTypes = ['Bug', 'Feedback', 'Idee'];

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _contactAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('build - cat missing $_catMissing');
    return Scaffold(
        appBar: AppBar(
          title: Text("Feedback"),
        ),
        body: Container(
            height: 350,
            child: Padding(
                padding: EdgeInsets.only(top: 10.0, left: 12.0, right: 12.0),
                child: Card(
                    elevation: 4,
                    color: Color.fromRGBO(196, 196, 196, 1),
                    child: Padding(
                      padding: EdgeInsets.only(
                          top: 10.0, bottom: 10.0, left: 8.0, right: 8.0),
                      child: Column(children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.0),
                          child: _categoryDropDownButton(),
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.0),
                          child: _textFieldWidget("Kontaktadresse (optional)",
                              _contactAddressController),
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: 8.0),
                          child: _largeTextFieldWidget(
                              "Gib hier deine Nachricht ein...",
                              _messageController),
                        ),
                        Padding(
                            padding: EdgeInsets.only(top: 6.0),
                            child: Row(children: <Widget>[
                              _buildImageUploadButton(icon: null, onTap: _uploadImage),
                              Spacer(),
                              _buildSendButton(
                                  text: "Senden", onTap: _sendFeedback),
                            ]))
                      ]),
                    )))));
  }


  Widget _categoryDropDownButton() {
    return Container(
      height: 30,
      width: 360,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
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
            return new DropdownMenuItem<String>(
              value: value,
              child: new Text(value),
            );
          }).toList(),
        )),
      ),
    );
  }

  Widget _textFieldWidget(String hintText, TextEditingController controller) {
    return Container(
      height: 30,
      child: TextField(
        controller: controller,
        maxLines: 1,
        style: TextStyle(
          fontSize: 15.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey),
          border: OutlineInputBorder(
              borderRadius: const BorderRadius.all(
                const Radius.circular(8.0),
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
    return Container(
      height: 150,
      child: TextField(
        controller: controller,
        maxLines: 8,
        maxLength: 1024,
        style: TextStyle(
          fontSize: 15.0,
          color: Colors.black,
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
          filled: true,
          fillColor: Colors.white,
          hintText: hintText,
          hintStyle: TextStyle(color: _msgEmpty ? Colors.red : Colors.grey),
          border: OutlineInputBorder(
              borderRadius: const BorderRadius.all(
                const Radius.circular(8.0),
              ),
              borderSide: BorderSide(
                width: 0,
                style: BorderStyle.none,
              )),
        ),
      ),
    );
  }

  Widget _buildImageUploadButton(
      {@required Icon icon, @required Function onTap}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
        child: Icon(Icons.upload_file, size: 20, color: Colors.white),
      ),
    );
  }

  Widget _buildSendButton({@required String text, @required Function onTap}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: 100, //queryData.size.width * 0.30,
        height: 30,
        decoration: BoxDecoration(
            color: Colors.black, borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 2.0),
          child: Text(text,
              style: TextStyle(color: Colors.white, fontSize: 18.0),
              textAlign: TextAlign.center),
        ),
      ),
    );
  }


  Future<void> _uploadImage() async {
    print('call upload image');
    PickedFile selected = await ImagePicker().getImage(source: ImageSource.gallery);
    //TODO: upload multiple images possible?
  }

  void _sendFeedback() {
    if (_selectedCat == null) {
      print('empty cat');
      _catMissing = true;
    }
    if (_messageController.text == '') {
      print('message empty');
      _msgEmpty = true;
    }

    setState(() {});
    print('send msg');
  }
}
