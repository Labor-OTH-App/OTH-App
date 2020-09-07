import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobMarketSearchWidget extends StatefulWidget {
  @override
  _JobMarketSearchWidgetState createState() => _JobMarketSearchWidgetState();
}

class _JobMarketSearchWidgetState extends State<JobMarketSearchWidget> {
  bool _isExpanded = false;
  String typeOfJob = null;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _saveFilterVisibleState,
      child: _buildFilterWidget(),
    );
  }

  Future<bool> _saveFilterVisibleState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('jobmarketFilterExpanded', _isExpanded);
    return true;
  }

  Widget _buildFilterWidget() {
    return Stack(
      children: <Widget>[
        // Calendar
        _buildFilter(),
        // Calendar title
        _buildFilterTitle(),
      ],
    );
  }

  Widget _buildFilter() {
    return AnimatedCrossFade(
      crossFadeState:
          _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      duration: Duration(milliseconds: 300),
      firstChild: Container(),
      secondChild: Padding(
        padding: EdgeInsets.only(top: 10.0, left: 6.0, right: 6.0),
        child: Card(
          elevation: 4,
          color: Color.fromRGBO(196, 196, 196, 1),
          child: Padding(
            // large padding so it looks like it is placed underneath the title without cutting anything
            padding: const EdgeInsets.only(top: 58.0),
            child: Column(
              children: <Widget>[
                _buildJobSpecificFilterMask(),
                _buildLocationSpecificFilterMask(),
                _buildDateFilterMask(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTitle() {
    return Padding(
      padding: EdgeInsets.only(left: 10.0, right: 10.0, top: 10.0),
      child: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: const BorderRadius.all(Radius.circular(8.0))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            IconButton(
              icon: Icon(Icons.expand_more),
              color: Colors.transparent,
              onPressed: () {},
            ),
            Expanded(
              child: Text(
                "SUCHE",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.normal),
              ),
            ),
            IconButton(
              icon: Icon(
                _isExpanded ? Icons.expand_less : Icons.expand_more,
                size: 32,
              ),
              color: Colors.white,
              onPressed: () {
                setState(() {
                  if (_isExpanded == true) {
                    _isExpanded = false;
                  } else {
                    _isExpanded = true;
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobSpecificFilterMask() {
    return Padding(
      padding: EdgeInsets.only(left: 8.0, right: 10.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.business_center,
                    size: 26,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0),
                        child: _textFieldWidget("Stichwort/Jobtitel"),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0),
                        child:
                            _dropDownButtonWidget("Anstellungsart", null, true),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: 4.0),
                              child: _dropDownButtonWidget(
                                  "Fakultät", null, false),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 4.0),
                              child:
                                  _dropDownButtonWidget("Branche", null, false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: 20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.location_on,
                      size: 26,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0, bottom: 8.0),
                              child: _textFieldWidget("Land"),
                            ),
                          ),
                          Expanded(
                            child: Icon(
                              Icons.book,
                              size: 1,
                              color: Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: _dropDownButtonWidget("Ort", null, false),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: Align(
                                alignment: Alignment.center,
                                child: _textFieldWidget("Umkreis"),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: 20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Icon(
                      Icons.calendar_today,
                      size: 26,
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 10.0),
                        child:
                            _dropDownButtonWidget("Eintragsdatum", null, false),
                      ),
                      Padding(
                        padding: EdgeInsets.only(),
                        child: SizedBox(
                          height: 30,
                          child: FlatButton(
                            color: Colors.black,
                            child: Row(
                              children: [
                                Text(
                                  "FINDEN",
                                  style: TextStyle(
                                      fontSize: 16.0, color: Colors.white),
                                ),
                                Icon(
                                  Icons.hourglass_full,
                                  color: Colors.white,
                                  size: 17,
                                )
                              ],
                            ),
                            shape: OutlineInputBorder(
                                borderSide: BorderSide(
                                    style: BorderStyle.none,
                                    width: 0.0,
                                    color: Colors.black),
                                borderRadius: new BorderRadius.circular(8.0)),
                            onPressed: () {},
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSpecificFilterMask() {
    return Text('');
  }

  Widget _buildDateFilterMask() {
    return Text("");
  }

  Widget _dropDownButtonWidget(
      String hintText, List<DropdownMenuItem<String>> items, bool isExpanded) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            underline: null,
            hint: Text(
              hintText,
              style: TextStyle(
                fontSize: 15.0,
              ),
            ),
            icon: Icon(
              Icons.expand_more,
              color: Colors.black,
            ),
            iconSize: 28,
            isExpanded: isExpanded,
            onChanged: null,
            items: items,
          ),
        ),
      ),
    );
  }

  Widget _textFieldWidget(String hintText) {
    return Container(
      height: 30,
      child: TextField(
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
          border: new OutlineInputBorder(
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
}
