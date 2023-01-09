import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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

  const JobMarketSearchWidget(
      {Key key, @required this.filterOptions, @required this.selectedFilter})
      : super(key: key);

  @override
  _JobMarketSearchWidgetState createState() => _JobMarketSearchWidgetState();
}

class _JobMarketSearchWidgetState extends State<JobMarketSearchWidget> {
  AppLocalizations _loc;
  bool _isExpanded = false;
  final _jobTitleController = TextEditingController();
  final _filterCountryController = TextEditingController();
  List<MultiSelectDialogItem<int>> multiItem = List.empty(growable: true);
  Set<int> multiSelectedJobIndustryKey = Set();
  List<JobIndustry> multiSelectedJobIndustriesValues =
      List.empty(growable: true);
  List<String> filteredCountries = List.empty(growable: true);

  JobFilterOptions jobFilterOptions;
  JobFilter selectedFilter = JobFilter(
      jobTypes: List.empty(growable: true),
      jobTitle: '',
      industries: List.empty(growable: true),
      country: '',
      faculty: null);
  JobFilter savedFilter;

  static const textFieldHeight = 48.0;
  static const dropdownIconSize = 32.0;
  static const foodSizeFilter = 16.0;

  @override
  void initState() {
    jobFilterOptions = widget.filterOptions;
    savedFilter = widget.selectedFilter;
    jobFilterOptions.countries.sort();
    setSelectedFilterToSavedFilter(savedFilter, jobFilterOptions);
    BlocProvider.of<JobMarketBloc>(context).add(UpdateJobMarket(
      jobTitle: selectedFilter.jobTitle ?? '',
      type: selectedFilter.jobTypes == null
          ? null
          : jobTypeListToIdList(selectedFilter.jobTypes),
      faculty: selectedFilter.faculty == null
          ? ''
          : selectedFilter.faculty.identifier,
      industries: selectedFilter.industries == null
          ? null
          : jobIndustryListToIdList(selectedFilter.industries),
      country: selectedFilter.country ?? '',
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
    _loc = AppLocalizations.of(context);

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

  Widget _buildFilterWidget() => Stack(
        children: <Widget>[
          // Calendar
          _buildFilter(),
          // Calendar title
          _buildFilterTitle(),
        ],
      );

  Widget _buildFilter() => AnimatedCrossFade(
        crossFadeState:
            _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
        duration: const Duration(milliseconds: 300),
        firstChild: Container(),
        secondChild: Padding(
          padding: const EdgeInsets.only(top: 10.0, left: 6.0, right: 6.0),
          child: Card(
            elevation: 4,
            color: const Color.fromRGBO(196, 196, 196, 1),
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

  Widget _buildFilterTitle() => Padding(
        padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 10.0),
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
                  icon: const Icon(Icons.expand_more),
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
                    _loc.job_market_search_search.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.normal),
                  ),
                ),
                IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: dropdownIconSize,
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

  Widget _buildJobSpecificFilterMask() {
    final config = Provider.of<Config>(context, listen: false);
    config.loadFaculties(context);

    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 10.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Align(
                  alignment: Alignment.center,
                  child: ImageIcon(
                    AssetImage(
                        'assets/icons/job_market/aktentasche-arbeiten.png'),
                    size: 28,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _textFieldWidget(
                          _loc.job_market_search_keyword,
                          _jobTitleController,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _jobTypeDropDownButtonMulti(), // Anstellungsart
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _facultyDropDownButton(), // Fakultät
                      ),
                      Padding(
                        padding: const EdgeInsets.only(),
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

  Widget _buildLocationSpecificFilterMask() => Padding(
        padding: const EdgeInsets.only(top: 16.0, left: 8.0, right: 10.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: 10.0),
                child: ImageIcon(
                  AssetImage(
                      'assets/icons/job_market/platzhalter-zuordnen.png'),
                  size: 28,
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
                            padding:
                                const EdgeInsets.only(left: 10.0, bottom: 2.0),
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
                            padding: const EdgeInsets.only(
                                top: 12.0,
                                bottom: 10.0,
                                left: 10.0,
                                right: 2.0),
                            child: SizedBox(
                              height: textFieldHeight,
                              width: 115,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(8.0))),
                                //color: Colors.black,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        _loc.job_market_search_find
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            fontSize: foodSizeFilter,
                                            color: Colors.white)),
                                    const Padding(
                                      padding: EdgeInsets.only(left: 6.0),
                                      child: ImageIcon(
                                          AssetImage(
                                            'assets/icons/job_market/lupe-suchen.png',
                                          ),
                                          color: Colors.white,
                                          size: 17),
                                    ),
                                  ],
                                ),
                                /*
                              shape: OutlineInputBorder(
                                borderSide: BorderSide(
                                    style: BorderStyle.none,
                                    width: 0.0,
                                    color: Colors.black),
                                borderRadius: new BorderRadius.circular(8.0),
                              )
                              ,
                               */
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
                          width: textFieldHeight,
                          height: textFieldHeight,
                          decoration: const BoxDecoration(
                              color: Colors.black, shape: BoxShape.circle),
                          child: const Icon(Icons.delete,
                              size: 26, color: Colors.white),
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

  Widget _textFieldWidget(String hintText, TextEditingController controller) =>
      Container(
        decoration: _getBoxDecoration(),
        height: textFieldHeight,
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 1,
              style: const TextStyle(
                fontSize: foodSizeFilter,
                color: Colors.black,
              ),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                filled: true,
                fillColor: Colors.white,
                hintText: hintText,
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
              padding: const EdgeInsets.only(left: 4.0),
              onPressed: () {
                setState(() {
                  _jobTitleController.clear();
                });
                selectedFilter.jobTitle = '';
              }),
        ]),
      );

  Widget _countryField() => GestureDetector(
        onTap: () {
          _showCountrySingleChoiceAlertDialog(context);
        },
        child: Container(
          height: textFieldHeight,
          decoration: _getBoxDecoration(),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: selectedFilter.country == null ||
                            selectedFilter.country.isEmpty
                        ? Text(
                            _loc.job_market_search_country,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: foodSizeFilter,
                            ),
                            textAlign: TextAlign.left,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Text(
                            selectedFilter.country,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: foodSizeFilter,
                            ),
                            textAlign: TextAlign.left,
                            overflow: TextOverflow.ellipsis,
                          )),
              ),
              const Icon(Icons.keyboard_arrow_down,
                  size: dropdownIconSize, color: Colors.black),
              selectedFilter.country == null || selectedFilter.country.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                    )
                  : IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: Colors.black,
                        size: 28,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(left: 4.0),
                      onPressed: () {
                        setState(() {
                          selectedFilter.country = '';
                          _filterCountryController.text = '';
                        });
                      })
            ],
          ),
        ),
      );

  Widget _facultyDropDownButton() => Container(
        height: textFieldHeight,
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(8))),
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
                    _loc.job_market_search_faculty,
                    style: const TextStyle(
                      fontSize: foodSizeFilter,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  icon: const Icon(
                    Icons.expand_more,
                    color: Colors.black,
                  ),
                  iconSize: dropdownIconSize,
                  isExpanded: true,
                  items: jobFilterOptions.faculties
                      .map((Faculty item) => DropdownMenuItem<Faculty>(
                            value: item,
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: foodSizeFilter),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
          selectedFilter.faculty != null
              ? IconButton(
                  icon: const Icon(
                    Icons.clear,
                    color: Colors.black,
                    size: 28,
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(left: 4.0),
                  onPressed: () {
                    setState(() {
                      selectedFilter.faculty = null;
                    });
                  })
              : const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                ),
        ]),
      );

  Widget _industryDropDownButtonMulti() => GestureDetector(
      onTap: () {
        _showMultiSelect(context, jobFilterOptions.industries,
            _loc.job_market_search_branch);
      },
      child: Container(
          height: textFieldHeight,
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(8))),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: selectedFilter.industries.isNotEmpty
                      ? Text(
                          selectedFilter.industries.length > 1
                              ? '${selectedFilter.industries.sublist(0, 2).map((industry) => industry.identifier).join(', ')}...'
                              : selectedFilter.industries[0].identifier,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                              fontSize: foodSizeFilter, color: Colors.black),
                          overflow: TextOverflow.ellipsis,
                        )
                      : Text(
                          _loc.job_market_search_branch,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down,
                  size: dropdownIconSize, color: Colors.black),
              selectedFilter.industries.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: Colors.black,
                        size: 28,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(left: 4.0),
                      onPressed: () {
                        setState(() {
                          selectedFilter.industries.clear();
                        });
                      })
                  : const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                    ),
            ],
          )));

  Widget _jobTypeDropDownButtonMulti() => GestureDetector(
      onTap: () {
        _showMultiSelectJobTypes(
          context,
          jobFilterOptions.jobTypes,
          _loc.job_market_search_type_of_employment,
        );
      },
      child: Container(
          height: textFieldHeight,
          decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(8))),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: selectedFilter.jobTypes.isNotEmpty
                      ? Text(
                          selectedFilter.jobTypes.length > 1
                              ? '${selectedFilter.jobTypes.sublist(0, 2).map((jobType) => jobType.identifier).join(', ')}...'
                              : selectedFilter.jobTypes[0].identifier,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: foodSizeFilter,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )
                      : Text(
                          _loc.job_market_search_type_of_employment,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down,
                  size: dropdownIconSize, color: Colors.black),
              selectedFilter.jobTypes.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: selectedFilter.jobTypes.isEmpty
                            ? Colors.black54
                            : Colors.black,
                        size: 28,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.only(left: 4.0),
                      onPressed: () {
                        setState(() {
                          selectedFilter.jobTypes.clear();
                        });
                      })
                  : const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                    ),
            ],
          )));

  void _resetFilter() {
    setState(() {
      selectedFilter = JobFilter(
        jobTitle: '',
        industries: List.empty(growable: true),
        jobTypes: List.empty(growable: true),
        country: '',
        faculty: null,
      );
      _filterCountryController.text = '';
      selectedFilter.country = _filterCountryController.text;
      _jobTitleController.text = '';
      selectedFilter.jobTitle = _jobTitleController.text;
    });
    BlocProvider.of<MetaDataBloc>(context)
        .add(UpdateSelectedJobFilter(selectedFilter));
    BlocProvider.of<JobMarketBloc>(context).add(const UpdateJobMarket());
  }

  void setSelectedFilterToSavedFilter(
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

  BoxDecoration _getBoxDecoration() => const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.all(Radius.circular(8.0)));

  Future<void> _showMultiSelect(BuildContext context,
      List<JobIndustry> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelect(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) => MultiSelectDialog(
        items: items,
        initialSelectedValues: jobIndustryListToKeyList(
                selectedFilter.industries, jobFilterOptions.industries)
            .toSet(),
        title: title,
      ),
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
      if (selectedValues.isEmpty && selectedFilter.industries.isNotEmpty) {
        setState(() {
          selectedFilter.industries = List.empty(growable: true);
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
    final List<JobIndustry> selectedMultiList = List.empty(growable: true);
    selectedFilter.industries = List.empty(growable: true);

    if (selection != null) {
      for (final int x in selection.toList()) {
        selectedMultiList.add(industries[x]);
        selectedFilter.industries.add(industries[x]);
      }
    }
    return selectedMultiList;
  }

  Future<void> _showMultiSelectJobTypes(BuildContext context,
      List<JobType> multiSelectItems, String title) async {
    multiItem = [];
    populateMultiSelectJobTypes(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) => MultiSelectDialog(
        items: items,
        initialSelectedValues: jobTypeListToKeyList(
                selectedFilter.jobTypes, jobFilterOptions.jobTypes)
            .toSet(),
        title: title,
      ),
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
      if (selectedValues.isEmpty && selectedFilter.jobTypes.isNotEmpty) {
        setState(() {
          selectedFilter.jobTypes = List.empty(growable: true);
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
    final List<JobType> selectedMultiList = List.empty(growable: true);
    selectedFilter.jobTypes = List.empty(growable: true);

    if (selection != null) {
      for (final int x in selection.toList()) {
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
          : jobTypeListToIdList(selectedFilter.jobTypes),
      faculty: selectedFilter.faculty == null
          ? ''
          : selectedFilter.faculty.identifier,
      industries: selectedFilter.industries == null
          ? null
          : jobIndustryListToIdList(selectedFilter.industries),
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
        builder: (BuildContext context) => StatefulBuilder(
            builder: (context, setState) => AlertDialog(
                  title: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _loc.job_market_search_choose_country,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.normal),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: SizedBox(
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
                                    labelText:
                                        _loc.job_market_search_alert_input,
                                    border: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(8.0)),
                                    ),
                                  ),
                                ),
                              ),
                              _filterCountryController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear,
                                        color: Colors.black,
                                        size: 24,
                                      ),
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.only(left: 4.0),
                                      onPressed: () {
                                        setState(() {
                                          _filterCountryController.text = '';
                                          filteredCountries =
                                              _filterSearchResults(
                                                  _filterCountryController
                                                      .text);
                                        });
                                      })
                                  : Container()
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  actions: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: TextButton(
                        child: Text(
                          _loc.job_market_search_alert_cancel,
                          textAlign: TextAlign.left,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    )
                  ],
                  content: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: ListView.builder(
                      itemExtent: 50,
                      shrinkWrap: false,
                      itemCount: filteredCountries == null
                          ? 0
                          : filteredCountries.length,
                      itemBuilder: (BuildContext context, int index) => Ink(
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
                      ),
                    ),
                  ),
                )));
  }

  void _setSelectedCountry(String country) {
    setState(() {
      selectedFilter.country = country;
    });
  }

  List<String> _filterSearchResults(String query) {
    final List<String> matches = List.empty(growable: true);

    for (final String item in jobFilterOptions.countries) {
      item == 'Deutschland' ? matches.insert(0, item) : matches.add(item);
    }

    matches.retainWhere((s) => s.toLowerCase().startsWith(query.toLowerCase()));
    return matches;
  }
}
