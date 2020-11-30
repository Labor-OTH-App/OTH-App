import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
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
  final _countryController = TextEditingController();
  List<MultiSelectDialogItem<int>> multiItem = List();
  Set<int> multiSelectedJobIndustryKey = Set();
  List<JobIndustry> multiSelectedJobIndustriesValues = new List();

  JobFilterOptions jobFilterOptions;
  JobFilter selectedFilter = new JobFilter(
      jobType: null, jobTitle: "", industries: new List(), country: "", faculty: null);
  JobFilter savedFilter;

  _JobMarketSearchWidgetState(this.jobFilterOptions, this.savedFilter);

  @override
  void initState() {
    setSelectedFilterToSavedFilter(savedFilter, jobFilterOptions);
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket(
      jobTitle: selectedFilter.jobTitle == null ? "" : selectedFilter.jobTitle,
      type: selectedFilter.jobType == null ? null : [selectedFilter.jobType.id],
      faculty: selectedFilter.faculty == null
          ? ""
          : selectedFilter.faculty.identifier,
      industries:
          selectedFilter.industries == null ? null : JobMarketHelper.jobIndustryListToIdList(selectedFilter.industries), //[selectedFilter.industries.id],
      country: selectedFilter.country == null ? "" : selectedFilter.country,
    ));
    super.initState();
  }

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
                padding: const EdgeInsets.only(top: 3.0),
                child: ImageIcon(
                  AssetImage(
                      "assets/icons/job_market/platzhalter-zuordnen.png"),
                  size: 24,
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
                        child:
                            _typeAheadFormFieldCountry(), //_textFieldWidget("Land", _countryController),
                      ),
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
                            height: 30,
                            width: 115,
                            child: FlatButton(
                              color: Colors.black,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text("FINDEN",
                                      style: TextStyle(
                                          fontSize: 16.0, color: Colors.white)),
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
                                selectedFilter.jobTitle =
                                    _jobTitleController.text;
                                selectedFilter.country =
                                    _countryController.text;

                                BlocProvider.of<JobMarketBloc>(context)
                                    .add(UpdateJobMarket(
                                  jobTitle: selectedFilter.jobTitle,
                                  type: selectedFilter.jobType == null
                                      ? null
                                      : [selectedFilter.jobType.id],
                                  faculty: selectedFilter.faculty == null
                                      ? ""
                                      : selectedFilter.faculty.identifier,
                                  industries: selectedFilter.industries == null
                                      ? null
                                      : JobMarketHelper.jobIndustryListToIdList(selectedFilter.industries), //[selectedFilter.industries.id],
                                  country: selectedFilter.country,
                                ));

                                // Close the keyboard and the filter mask
                                FocusScope.of(context).unfocus();
                                setState(() => _isExpanded = false);

                                BlocProvider.of<MetaDataBloc>(context).add(
                                    UpdateSelectedJobFilter(selectedFilter));
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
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

  Widget _typeAheadFormFieldCountry() {
    return Container(
      height: 32.0,
      decoration: _getBoxDecoration(),
      child: TypeAheadFormField(
        itemBuilder: (context, suggestion) {
          return ListTile(
            title: Text(suggestion),
          );
        },
        suggestionsCallback: _getCountrySuggestions,
        noItemsFoundBuilder: _getNoItemsFoundWidget,
        onSuggestionSelected: (suggestion) {
          _countryController.text = suggestion;
        },
        textFieldConfiguration: TextFieldConfiguration(
          decoration: InputDecoration(
            contentPadding:
                EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
            filled: true,
            fillColor: Colors.white,
            hintText: "Land",
            border: new OutlineInputBorder(
                borderRadius: const BorderRadius.all(
                  const Radius.circular(8.0),
                ),
                borderSide: BorderSide(
                  width: 0,
                  style: BorderStyle.none,
                )),
          ),
          /*decoration: _getInputDecoration("Professor"),
        onChanged: (text) {
          widget.onChanged(text);
        },
        */
          controller: _countryController,
          //focusNode: _professorFocus,
          textInputAction: TextInputAction.next,
          /*onSubmitted: (_) {
          _changeFieldFocus(context, _professorFocus, _informationFocus);
        },
        */
        ),
        //validator: _validateProfessorAndColor,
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

  // Widget _industryDropDownButton() {
  //   return Container(
  //     height: 30,
  //     decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: const BorderRadius.all(Radius.circular(8))),
  //     child: Padding(
  //       padding: const EdgeInsets.only(left: 8.0, right: 8.0),
  //       child: DropdownButtonHideUnderline(
  //         child: DropdownButton<JobIndustry>(
  //           underline: null,
  //           //value: selectedFilter.industries,
  //           onChanged: (JobIndustry value) {
  //             setState(() {
  //             //  selectedFilter.industries = value;
  //             });
  //           },
  //           hint: Text(
  //             "Branche",
  //             style: TextStyle(
  //               fontSize: 15.0,
  //             ),
  //             overflow: TextOverflow.ellipsis,
  //           ),
  //           icon: Icon(
  //             Icons.expand_more,
  //             color: Colors.black,
  //           ),
  //           iconSize: 28,
  //           isExpanded: true,
  //           items: jobFilterOptions.industries.map((JobIndustry item) {
  //             return DropdownMenuItem<JobIndustry>(
  //               value: item,
  //               child: Text(
  //                 item.identifier,
  //                 style: TextStyle(color: Colors.black),
  //                 overflow: TextOverflow.ellipsis,
  //               ),
  //             );
  //           }).toList(),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _industryDropDownButtonMulti() {
    return GestureDetector(
        onTap: () {
          _showMultiSelect(context, jobFilterOptions.industries, "Branche");
        },
        child: Container(
            height: 30,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.all(Radius.circular(8))),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: multiSelectedJobIndustriesValues.length > 0
                        ? Text(
                            multiSelectedJobIndustriesValues.length > 1
                                ? multiSelectedJobIndustriesValues
                                        .sublist(0, 2)
                                        .map((industry) => industry.identifier)
                                        .join(", ") +
                                    "..."
                                : multiSelectedJobIndustriesValues[0]
                                    .identifier,
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 15.0,
                            ),
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            "Branche",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 15.0,
                            ),
                            textAlign: TextAlign.left,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Icon(Icons.keyboard_arrow_down,
                      size: 28, color: Colors.black),
                ),
              ],
            )));
  }

  _resetFilter() {
    setState(() {
      selectedFilter = new JobFilter(
        jobTitle: "",
        industries: new List(),
        jobType: null,
        country: "",
        faculty: null,
      );
      _countryController.text = "";
      selectedFilter.country = _countryController.text;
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
    _countryController.text = savedFilter.country;
    selectedFilter.country = savedFilter.country;

    // set JobType
    if (savedFilter != null) {
      if (savedFilter.jobType != null) {
        for (int i = 0; i < filterOptions.jobTypes.length; i++) {
          if (savedFilter.jobType.id == filterOptions.jobTypes[i].id) {
            selectedFilter.jobType = filterOptions.jobTypes[i];
            break;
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
          for (int k = 0; k < savedFilter.industries.length; k++){
            if (savedFilter.industries[k].id == filterOptions.industries[i].id) {
              selectedFilter.industries.add(filterOptions.industries[i]);
              break;
            }
          }
        }
      }
    }
  }

  List<String> _getCountrySuggestions(String query) {
    List<String> matches = List();

    for (String country in jobFilterOptions.countries) {
      matches.add(country);
    }

    matches.retainWhere((s) => s.toLowerCase().contains(query.toLowerCase()));
    return matches;
  }

  Widget _getNoItemsFoundWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        "Keine Vorschläge gefunden...",
        style:
            TextStyle(color: Theme.of(context).disabledColor, fontSize: 16.0),
      ),
    );
  }

  BoxDecoration _getBoxDecoration() {
    return BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(8.0)));
  }

  void _showMultiSelect(BuildContext context,
      List<JobIndustry> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiselect(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: JobMarketHelper.jobIndustryListToIdList(selectedFilter.industries).toSet(), // das funktioniert ned weil key immer auf was anderes dann zeigt
          title: title,
        );
      },
    );

    print(selectedValues);

    if (selectedValues != null && selectedValues.isNotEmpty) {
      multiSelectedJobIndustryKey = selectedValues;
      setState(() {
        multiSelectedJobIndustriesValues =
            getvaluefromkey(multiSelectedJobIndustryKey, jobFilterOptions.industries);
      });
    } else {
      setState(() {
        multiSelectedJobIndustryKey = Set<int>();
        multiSelectedJobIndustriesValues = [];
      });
    }
  }

  void populateMultiselect(List<JobIndustry> multiSelectItems) {
    for (int v = 0; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].identifier));
    }
  }

  List<JobIndustry> getvaluefromkey(Set selection, List<JobIndustry> industries){
    List<JobIndustry> selectedMultiList = new List();
    selectedFilter.industries = new List();

    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(industries[x]);
        selectedFilter.industries.add(industries[x]);
        print(industries[x].identifier);
      }
    }
    return selectedMultiList;
  }


}
