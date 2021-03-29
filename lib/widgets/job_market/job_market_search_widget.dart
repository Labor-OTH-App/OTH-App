import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_bloc.dart';
import 'package:oth_app/blocs/job_market/job_market_event.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_event.dart';
import 'package:oth_app/helpers/job_market/job_market_helper.dart';
import 'package:oth_app/models/job_market/job_filter.dart';
import 'package:oth_app/models/job_market/job_filter_options.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/multiselect_dialog.dart';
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
  bool _isExpanded = false;
  final _jobTitleController = TextEditingController();
  final _filterCountryController = TextEditingController();
  List<MultiSelectDialogItem<int>> multiItem = List();
  Set<int> multiSelectedJobIndustryKey = Set();
  List<JobIndustry> multiSelectedJobIndustriesValues = new List();
  List<String> filteredCountries = List();

  JobFilterOptions jobFilterOptions;
  JobFilter selectedFilter = new JobFilter(
      jobTypes: new List(),
      jobTitle: "",
      industries: new List(),
      country: "",
      faculty: null);
  JobFilter savedFilter;

  static const TEXT_FIELD_HEIGHT = 48.0;
  static const DROPDOWN_ICON_SIZE = 32.0;
  static const FONT_SIZE_FILTER = 16.0;

  _JobMarketSearchWidgetState(this.jobFilterOptions, this.savedFilter);

  @override
  void initState() {
    jobFilterOptions.countries.sort();
    setSelectedFilterToSavedFilter(savedFilter, jobFilterOptions);
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket(
      jobTitle: selectedFilter.jobTitle == null ? "" : selectedFilter.jobTitle,
      type: selectedFilter.jobTypes == null
          ? null
          : JobMarketHelper.jobTypeListToIdList(selectedFilter.jobTypes),
      faculty: selectedFilter.faculty == null
          ? ""
          : selectedFilter.faculty.identifier,
      industries: selectedFilter.industries == null
          ? null
          : JobMarketHelper.jobIndustryListToIdList(selectedFilter.industries),
      country: selectedFilter.country == null ? "" : selectedFilter.country,
    ));
    super.initState();
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed.
    _jobTitleController.dispose();
    _filterCountryController.dispose();
    super.dispose();
  }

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
      child: GestureDetector(
        onTap: () {
          setState(() {
            if (_isExpanded == true) {
              _isExpanded = false;
            } else {
              _isExpanded = true;
            }
          });
        },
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
                    size: DROPDOWN_ICON_SIZE,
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
                  }),
            ],
          ),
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
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Align(
                    alignment: Alignment.center,
                    child: ImageIcon(
                      AssetImage(
                          "assets/icons/job_market/aktentasche-arbeiten.png"),
                      size: 28,
                    ),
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
                        child: _jobTypeDropDownButtonMulti(), // Anstellungsart
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0),
                        child: _facultyDropDownButton(), // Fakultät
                      ),
                      Padding(
                        padding: EdgeInsets.only(),
                        child: _industryDropDownButtonMulti(), // Branche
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
      padding: EdgeInsets.only(top: 16.0, left: 8.0, right: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: ImageIcon(
                  AssetImage(
                      "assets/icons/job_market/platzhalter-zuordnen.png"),
                  size: 28,
                ),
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
                          padding: EdgeInsets.only(left: 10.0, bottom: 2.0),
                          child: _countryField()),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(
                              top: 12.0, bottom: 10.0, left: 10.0, right: 2.0),
                          child: SizedBox(
                            height: TEXT_FIELD_HEIGHT,
                            width: 115,
                            child: FlatButton(
                              color: Colors.black,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("FINDEN",
                                      style: TextStyle(
                                          fontSize: FONT_SIZE_FILTER,
                                          color: Colors.white)),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6.0),
                                    child: ImageIcon(
                                        AssetImage(
                                            "assets/icons/job_market/lupe-suchen.png"),
                                        color: Colors.white,
                                        size: 17),
                                  ),
                                ],
                              ),
                              shape: OutlineInputBorder(
                                borderSide: BorderSide(
                                    style: BorderStyle.none,
                                    width: 0.0,
                                    color: Colors.black),
                                borderRadius: new BorderRadius.circular(8.0),
                              ),
                              onPressed: () {
                                _updateJobList();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _resetFilter(),
                      child: Container(
                        width: TEXT_FIELD_HEIGHT,
                        height: TEXT_FIELD_HEIGHT,
                        decoration: BoxDecoration(
                            color: Colors.black, shape: BoxShape.circle),
                        child:
                            Icon(Icons.delete, size: 26, color: Colors.white),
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

  Widget _textFieldWidget(String hintText, TextEditingController controller) {
    return Container(
      decoration: _getBoxDecoration(),
      height: TEXT_FIELD_HEIGHT,
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: controller,
            maxLines: 1,
            style: TextStyle(
              fontSize: FONT_SIZE_FILTER,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              contentPadding:
                  EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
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
        ),
        IconButton(
            icon: Icon(
              Icons.clear,
              color: _jobTitleController.value == TextEditingValue.empty
                  ? Colors.black54
                  : Colors.black,
              size: 28,
            ),
            alignment: Alignment.center,
            padding: EdgeInsets.only(left: 4.0),
            onPressed: () {
              setState(() {
                _jobTitleController.clear();
              });
              selectedFilter.jobTitle = "";
            }),
      ]),
    );
  }

  Widget _countryField() {
    return GestureDetector(
      onTap: () {
        _showCountrySingleChoiceAlertDialog(context);
      },
      child: Container(
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: selectedFilter.country == null ||
                          selectedFilter.country.isEmpty
                      ? Text(
                          "Land",
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: FONT_SIZE_FILTER,
                          ),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Text(
                          selectedFilter.country,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: FONT_SIZE_FILTER,
                          ),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                        )),
            ),
            Icon(Icons.keyboard_arrow_down,
                size: DROPDOWN_ICON_SIZE, color: Colors.black),
            selectedFilter.country == null || selectedFilter.country.isEmpty
                ? Padding(
                    padding: EdgeInsets.only(left: 8.0),
                  )
                : IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: Colors.black,
                      size: 28,
                    ),
                    alignment: Alignment.center,
                    padding: EdgeInsets.only(left: 4.0),
                    onPressed: () {
                      setState(() {
                        selectedFilter.country = "";
                        _filterCountryController.text = "";
                      });
                    })
          ],
        ),
      ),
    );
  }

  Widget _facultyDropDownButton() {
    return Container(
      height: TEXT_FIELD_HEIGHT,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      child: Row(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<Faculty>(
                underline: null,
                value: selectedFilter.faculty,
                onChanged: (Faculty value) {
                  setState(() {
                    selectedFilter.faculty = value;
                  });
                },
                hint: Text(
                  "Fakultät",
                  style: TextStyle(
                    fontSize: FONT_SIZE_FILTER,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                icon: Icon(
                  Icons.expand_more,
                  color: Colors.black,
                ),
                iconSize: DROPDOWN_ICON_SIZE,
                isExpanded: true,
                items: jobFilterOptions.faculties.map((Faculty item) {
                  return DropdownMenuItem<Faculty>(
                    value: item,
                    child: Text(
                      item.name,
                      style: TextStyle(
                          color: Colors.black, fontSize: FONT_SIZE_FILTER),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        selectedFilter.faculty != null
            ? IconButton(
                icon: Icon(
                  Icons.clear,
                  color: Colors.black,
                  size: 28,
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.only(left: 4.0),
                onPressed: () {
                  setState(() {
                    selectedFilter.faculty = null;
                  });
                })
            : Padding(
                padding: EdgeInsets.only(left: 8.0),
              ),
      ]),
    );
  }

  Widget _industryDropDownButtonMulti() {
    return GestureDetector(
        onTap: () {
          _showMultiSelect(context, jobFilterOptions.industries, "Branche");
        },
        child: Container(
            height: TEXT_FIELD_HEIGHT,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(8))),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: selectedFilter.industries.length > 0
                        ? Text(
                            selectedFilter.industries.length > 1
                                ? selectedFilter.industries
                                        .sublist(0, 2)
                                        .map((industry) => industry.identifier)
                                        .join(", ") +
                                    "..."
                                : selectedFilter.industries[0].identifier,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                                fontSize: FONT_SIZE_FILTER,
                                color: Colors.black),
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            "Branche",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: FONT_SIZE_FILTER,
                            ),
                            textAlign: TextAlign.left,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down,
                    size: DROPDOWN_ICON_SIZE, color: Colors.black),
                selectedFilter.industries.length > 0
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Colors.black,
                          size: 28,
                        ),
                        alignment: Alignment.center,
                        padding: EdgeInsets.only(left: 4.0),
                        onPressed: () {
                          setState(() {
                            selectedFilter.industries.clear();
                          });
                        })
                    : Padding(
                        padding: EdgeInsets.only(left: 8.0),
                      ),
              ],
            )));
  }

  Widget _jobTypeDropDownButtonMulti() {
    return GestureDetector(
        onTap: () {
          _showMultiSelectJobTypes(
              context, jobFilterOptions.jobTypes, "Anstellungsart");
        },
        child: Container(
            height: TEXT_FIELD_HEIGHT,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(8))),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: selectedFilter.jobTypes.length > 0
                        ? Text(
                            selectedFilter.jobTypes.length > 1
                                ? selectedFilter.jobTypes
                                        .sublist(0, 2)
                                        .map((jobType) => jobType.identifier)
                                        .join(", ") +
                                    "..."
                                : selectedFilter.jobTypes[0].identifier,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: FONT_SIZE_FILTER,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            "Anstellungsart",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: FONT_SIZE_FILTER,
                            ),
                            textAlign: TextAlign.left,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down,
                    size: DROPDOWN_ICON_SIZE, color: Colors.black),
                selectedFilter.jobTypes.length > 0
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: selectedFilter.jobTypes.length == 0
                              ? Colors.black54
                              : Colors.black,
                          size: 28,
                        ),
                        alignment: Alignment.center,
                        padding: EdgeInsets.only(left: 4.0),
                        onPressed: () {
                          setState(() {
                            selectedFilter.jobTypes.clear();
                          });
                        })
                    : Padding(
                        padding: EdgeInsets.only(left: 8.0),
                      ),
              ],
            )));
  }

  _resetFilter() {
    setState(() {
      selectedFilter = new JobFilter(
        jobTitle: "",
        industries: new List(),
        jobTypes: new List(),
        country: "",
        faculty: null,
      );
      _filterCountryController.text = "";
      selectedFilter.country = _filterCountryController.text;
      _jobTitleController.text = "";
      selectedFilter.jobTitle = _jobTitleController.text;
    });
    BlocProvider.of<MetaDataBloc>(context)
        .add(UpdateSelectedJobFilter(selectedFilter));
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket());
  }

  setSelectedFilterToSavedFilter(
      JobFilter savedFilter, JobFilterOptions filterOptions) {
    // set JobTitle
    _jobTitleController.text = savedFilter.jobTitle;
    selectedFilter.jobTitle = savedFilter.jobTitle;

    // set Country
    selectedFilter.country = savedFilter.country;

    // set JobType
    if (savedFilter.jobTypes != null) {
      for (int i = 0; i < filterOptions.jobTypes.length; i++) {
        for (int k = 0; k < savedFilter.jobTypes.length; k++) {
          if (savedFilter.jobTypes[k].id == filterOptions.jobTypes[i].id) {
            selectedFilter.jobTypes.add(filterOptions.jobTypes[i]);
            break;
          }
        }
      }
    }

    // set Faculty
    if (savedFilter.faculty != null) {
      for (int i = 0; i < filterOptions.faculties.length; i++) {
        if (savedFilter.faculty.identifier.toLowerCase() ==
            filterOptions.faculties[i].identifier.toLowerCase()) {
          selectedFilter.faculty = filterOptions.faculties[i];
          break;
        }
      }
    }

    // set Industry
    if (savedFilter.industries != null) {
      for (int i = 0; i < filterOptions.industries.length; i++) {
        for (int k = 0; k < savedFilter.industries.length; k++) {
          if (savedFilter.industries[k].id == filterOptions.industries[i].id) {
            selectedFilter.industries.add(filterOptions.industries[i]);
            break;
          }
        }
      }
    }
  }

  BoxDecoration _getBoxDecoration() {
    return BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(8.0)));
  }

  void _showMultiSelect(BuildContext context,
      List<JobIndustry> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelect(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: JobMarketHelper.jobIndustryListToKeyList(
                  selectedFilter.industries, jobFilterOptions.industries)
              .toSet(),
          title: title,
        );
      },
    );

    if (selectedValues == null) {
      // cancel button in multiSelectDialog was clicked
      return;
    }
    if (selectedValues.isNotEmpty) {
      setState(() {
        getValueFromKey(selectedValues, jobFilterOptions.industries);
      });
    } else {
      if (selectedValues.length == 0 && selectedFilter.industries.length > 0) {
        setState(() {
          selectedFilter.industries = new List();
        });
      }
    }
  }

  void populateMultiSelect(List<JobIndustry> multiSelectItems) {
    for (int v = 0; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].identifier));
    }
  }

  List<JobIndustry> getValueFromKey(
      Set selection, List<JobIndustry> industries) {
    List<JobIndustry> selectedMultiList = new List();
    selectedFilter.industries = new List();

    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(industries[x]);
        selectedFilter.industries.add(industries[x]);
      }
    }
    return selectedMultiList;
  }

  void _showMultiSelectJobTypes(BuildContext context,
      List<JobType> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelectJobTypes(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: JobMarketHelper.jobTypeListToKeyList(
                  selectedFilter.jobTypes, jobFilterOptions.jobTypes)
              .toSet(),
          title: title,
        );
      },
    );

    if (selectedValues == null) {
      // cancel button in multiSelectDialog was clicked
      return;
    }
    if (selectedValues.isNotEmpty) {
      setState(() {
        getValueFromKeyJobTypes(selectedValues, jobFilterOptions.jobTypes);
      });
    } else {
      if (selectedValues.length == 0 && selectedFilter.jobTypes.length > 0) {
        setState(() {
          selectedFilter.jobTypes = new List();
        });
      }
    }
  }

  void populateMultiSelectJobTypes(List<JobType> multiSelectItems) {
    for (int v = 0; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].identifier));
    }
  }

  List<JobType> getValueFromKeyJobTypes(Set selection, List<JobType> jobTypes) {
    List<JobType> selectedMultiList = new List();
    selectedFilter.jobTypes = new List();

    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(jobTypes[x]);
        selectedFilter.jobTypes.add(jobTypes[x]);
      }
    }
    return selectedMultiList;
  }

  Future<void> _updateJobList() async {
    selectedFilter.jobTitle = _jobTitleController.text;

    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket(
      jobTitle: selectedFilter.jobTitle,
      type: selectedFilter.jobTypes == null
          ? null
          : JobMarketHelper.jobTypeListToIdList(selectedFilter.jobTypes),
      faculty: selectedFilter.faculty == null
          ? ""
          : selectedFilter.faculty.identifier,
      industries: selectedFilter.industries == null
          ? null
          : JobMarketHelper.jobIndustryListToIdList(selectedFilter.industries),
      //[selectedFilter.industries.id],
      country: selectedFilter.country,
    ));

    // Close the keyboard and the filter mask
    FocusScope.of(context).unfocus();
    setState(() => _isExpanded = false);

    BlocProvider.of<MetaDataBloc>(context)
        .add(UpdateSelectedJobFilter(selectedFilter));
  }

  void _showCountrySingleChoiceAlertDialog(BuildContext context) {
    filteredCountries = _filterSearchResults(_filterCountryController.text);

    showDialog(
        context: context,
        builder: (BuildContext context) {
          return StatefulBuilder(builder: (context, setState) {
            return AlertDialog(
              title: Container(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Wähle ein Land...",
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            fontWeight: FontWeight.normal),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 10.0),
                      child: Container(
                        height: 50,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _filterCountryController,
                                onChanged: (value) {
                                  setState(() {
                                    filteredCountries =
                                        _filterSearchResults(value);
                                  });
                                },
                                decoration: InputDecoration(
                                    labelText: "Suche",
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(8.0)))),
                              ),
                            ),
                            _filterCountryController.text.length > 0
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: Colors.black,
                                      size: 24,
                                    ),
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.only(left: 4.0),
                                    onPressed: () {
                                      setState(() {
                                        _filterCountryController.text = "";
                                        filteredCountries =
                                            _filterSearchResults(
                                                _filterCountryController.text);
                                      });
                                    })
                                : new Container()
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FlatButton(
                    child: Text(
                      "ABBRECHEN",
                      textAlign: TextAlign.left,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                )
              ],
              content: Container(
                width: MediaQuery.of(context).size.width,
                child: ListView.builder(
                  itemExtent: 50,
                  shrinkWrap: false,
                  itemCount:
                      filteredCountries == null ? 0 : filteredCountries.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Ink(
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _setSelectedCountry(filteredCountries[index]);
                            Navigator.pop(context);
                          });
                        },
                        child: ListTile(
                          title: Text(filteredCountries[index]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          });
        });
  }

  void _setSelectedCountry(String country) {
    setState(() {
      selectedFilter.country = country;
    });
  }

  List<String> _filterSearchResults(String query) {
    List<String> matches = List();

    for (String item in jobFilterOptions.countries) {
      item == "Deutschland" ? matches.insert(0, item) : matches.add(item);
    }

    matches.retainWhere((s) => s.toLowerCase().startsWith(query.toLowerCase()));
    return matches;
  }

  void _showMultiSelect(BuildContext context,
      List<JobIndustry> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelect(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: JobMarketHelper.jobIndustryListToKeyList(
                  selectedFilter.industries, jobFilterOptions.industries)
              .toSet(),
          title: title,
        );
      },
    );

    if (selectedValues == null) {
      // cancel button in multiSelectDialog was clicked
      return;
    }
    if (selectedValues.isNotEmpty) {
      setState(() {
        getValueFromKey(selectedValues, jobFilterOptions.industries);
      });
    } else {
      if (selectedValues.length == 0 && selectedFilter.industries.length > 0) {
        setState(() {
          selectedFilter.industries = new List();
        });
      }
    }
  }

  void populateMultiSelect(List<JobIndustry> multiSelectItems) {
    for (int v = 0; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].identifier));
    }
  }

  List<JobIndustry> getValueFromKey(
      Set selection, List<JobIndustry> industries) {
    List<JobIndustry> selectedMultiList = new List();
    selectedFilter.industries = new List();

    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(industries[x]);
        selectedFilter.industries.add(industries[x]);
      }
    }
    return selectedMultiList;
  }

  void _showMultiSelectJobTypes(BuildContext context,
      List<JobType> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelectJobTypes(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: JobMarketHelper.jobTypeListToKeyList(
                  selectedFilter.jobTypes, jobFilterOptions.jobTypes)
              .toSet(),
          title: title,
        );
      },
    );

    if (selectedValues == null) {
      // cancel button in multiSelectDialog was clicked
      return;
    }
    if (selectedValues.isNotEmpty) {
      setState(() {
        getValueFromKeyJobTypes(selectedValues, jobFilterOptions.jobTypes);
      });
    } else {
      if (selectedValues.length == 0 && selectedFilter.jobTypes.length > 0) {
        setState(() {
          selectedFilter.jobTypes = new List();
        });
      }
    }
  }

  void populateMultiSelectJobTypes(List<JobType> multiSelectItems) {
    for (int v = 0; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].identifier));
    }
  }

  List<JobType> getValueFromKeyJobTypes(Set selection, List<JobType> jobTypes) {
    List<JobType> selectedMultiList = new List();
    selectedFilter.jobTypes = new List();

    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(jobTypes[x]);
        selectedFilter.jobTypes.add(jobTypes[x]);
      }
    }
    return selectedMultiList;
  }
}
