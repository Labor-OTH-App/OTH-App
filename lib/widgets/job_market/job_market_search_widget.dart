import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/repositories/job_market_repository.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JobMarketSearchWidget extends StatefulWidget {
  final JobFilterOptions filterOptions;
  final JobFilter selectedFilter;

  JobMarketSearchWidget(
      {JobFilterOptions filterOptions, JobFilter selectedFilter})
      : this.filterOptions = filterOptions,
        this.selectedFilter = selectedFilter;

  @override
  _JobMarketSearchWidgetState createState() =>
      _JobMarketSearchWidgetState(filterOptions, selectedFilter);
}

class _JobMarketSearchWidgetState extends State<JobMarketSearchWidget> {
  JobMarketRepository _jobMarketRepository = JobMarketRepository.instance;
  bool _isExpanded = false;
  final _jobTitleController = TextEditingController();
  final _countryController = TextEditingController();

  JobFilterOptions jobFilterOptions;
  JobFilter selectedFilter;

  _JobMarketSearchWidgetState(this.jobFilterOptions, this.selectedFilter);

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _jobTitleController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _saveFilterVisibleState,
      child: _buildFilterWidget(),
    );
  }

  Future<JobFilterOptions> _getFilterOptions() async {
    var filterOptions = await _jobMarketRepository.getJobMarketInformation();
    return filterOptions;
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
    var config = Provider.of<Config>(context, listen: false);
    config.loadFaculties();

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
                  child: ImageIcon(
                    AssetImage(
                        "assets/icons/job_market/aktentasche-arbeiten.png"),
                    size: 24,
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
                        child: _textFieldWidget(
                            "Stichwort/Jobtitel", _jobTitleController),
                      ),
                      Padding(
                          padding: EdgeInsets.only(bottom: 8.0),
                          child: _jobTypeDropDownButton() // Anstellungsart
                          ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0),
                        child: _facultyDropDownButton(), // Fakultät
                      ),
                      Padding(
                        padding: EdgeInsets.only(),
                        child: _industryDropDownButton(), // Branche
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSpecificFilterMask() {
    return Padding(
      padding: EdgeInsets.only(top: 20.0, left: 8.0, right: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            child: Align(
              alignment: Alignment.topCenter,
              child: ImageIcon(
                AssetImage("assets/icons/job_market/platzhalter-zuordnen.png"),
                size: 24,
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
                        child: _textFieldWidget("Land", _countryController),
                      ),
                    ),
/*                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: 10.0, bottom: 8.0),
                        child: _dropDownButtonWidget("Ort", null, false),
                      ),
                    ),*/
                  ],
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _resetFilter(),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                            color: Colors.black, shape: BoxShape.circle),
                        child:
                            Icon(Icons.delete, size: 20, color: Colors.white),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: EdgeInsets.only(
                              top: 12.0, bottom: 10.0, left: 4.0, right: 2.0),
                          child: SizedBox(
                            height: 30,
                            width: 115,
                            child: FlatButton(
                              color: Colors.black,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "FINDEN",
                                    style: TextStyle(
                                        fontSize: 16.0, color: Colors.white),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6.0),
                                    child: ImageIcon(
                                      AssetImage(
                                          "assets/icons/job_market/lupe-suchen.png"),
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ),
                                ],
                              ),
                              shape: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      style: BorderStyle.none,
                                      width: 0.0,
                                      color: Colors.black),
                                  borderRadius: new BorderRadius.circular(8.0)),
                              onPressed: () {
                                BlocProvider.of<JobMarketBloc>(context)
                                    .add(UpdateJobMarket(
                                  text: _jobTitleController.text,
                                  type: selectedFilter.jobType == null
                                      ? null
                                      : [selectedFilter.jobType.id],
                                  faculty: selectedFilter.faculty == null
                                      ? ""
                                      : selectedFilter.faculty.identifier,
                                  industry: selectedFilter.industry == null
                                      ? null
                                      : [selectedFilter.industry.id],
                                  country: _countryController.text,
                                ));
                              },
                            ),
                          ),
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
    );
  }

  /*Widget _buildDateSpecificFilterMask() {
    return Padding(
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
                  child: _dropDownButtonWidget("Eintragsdatum", null, false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/

  /*Widget _dropDownButtonWidget(
      String hintText, List<String> items, bool isExpanded) {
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
            value: lastSelected == null ? null : lastSelected,
            onChanged: (String Value) {
              setState(() {
                lastSelected = Value;
              });
            },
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
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: TextStyle(color: Colors.black),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }*/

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

  Widget _jobTypeDropDownButton() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<JobType>(
            underline: null,
            value: selectedFilter.jobType,
            onChanged: (JobType value) {
              setState(() {
                selectedFilter.jobType = value;
              });
              BlocProvider.of<JobMarketBloc>(context)
                  .add((UpdateSelectedJobFilter(selectedFilter)));
            },
            hint: Text(
              "Anstellungsart",
              style: TextStyle(
                fontSize: 15.0,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            icon: Icon(
              Icons.expand_more,
              color: Colors.black,
            ),
            iconSize: 28,
            isExpanded: true,
            items: jobFilterOptions.jobTypes.map((JobType item) {
              return DropdownMenuItem<JobType>(
                value: item,
                child: Text(
                  item.identifier,
                  style: TextStyle(color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _facultyDropDownButton() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Faculty>(
            underline: null,
            value: selectedFilter.faculty,
            onChanged: (Faculty value) {
              setState(() {
                selectedFilter.faculty = value;
              });
              BlocProvider.of<JobMarketBloc>(context)
                  .add((UpdateSelectedJobFilter(selectedFilter)));
            },
            hint: Text(
              "Fakultät",
              style: TextStyle(
                fontSize: 15.0,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            icon: Icon(
              Icons.expand_more,
              color: Colors.black,
            ),
            iconSize: 28,
            isExpanded: true,
            items: jobFilterOptions.faculties.map((Faculty item) {
              return DropdownMenuItem<Faculty>(
                value: item,
                child: Text(
                  item.name,
                  style: TextStyle(color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _industryDropDownButton() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Padding(
        padding: const EdgeInsets.only(left: 8.0, right: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<JobIndustry>(
            underline: null,
            value: selectedFilter.industry,
            onChanged: (JobIndustry value) {
              setState(() {
                selectedFilter.industry = value;
              });
              BlocProvider.of<JobMarketBloc>(context)
                  .add((UpdateSelectedJobFilter(selectedFilter)));
            },
            hint: Text(
              "Branche",
              style: TextStyle(
                fontSize: 15.0,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            icon: Icon(
              Icons.expand_more,
              color: Colors.black,
            ),
            iconSize: 28,
            isExpanded: true,
            items: jobFilterOptions.industries.map((JobIndustry item) {
              return DropdownMenuItem<JobIndustry>(
                value: item,
                child: Text(
                  item.identifier,
                  style: TextStyle(color: Colors.black),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  _resetFilter() {
    setState(() {
      selectedFilter = new JobFilter(
        industry: null,
        jobType: null,
        country: null,
        company: null,
        faculty: null,
      );
      _countryController.text="";
      _jobTitleController.text="";
    });
  }
}
