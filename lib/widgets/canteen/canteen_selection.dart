import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/repositories/canteen_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CanteenSelection extends StatefulWidget {
  const CanteenSelection({Key key}) : super(key: key);

  @override
  _CanteenSelectionState createState() => _CanteenSelectionState();
}

class _CanteenSelectionState extends State<CanteenSelection> {
  AppLocalizations _loc;
  final CanteenRepository _canteenRepository = CanteenRepository.instance;

  Canteen _selectedCanteen;

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return FutureBuilder<Canteen>(
      future: Future(_canteenRepository.getStoredCanteen),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError) {
            _selectedCanteen = snapshot.data;
            return buildLoadedContent(_canteenRepository.getCanteens());
          } else {
            return Text(_loc.canteen_selection_loading_error);
          }
        } else {
          return LoadingIndicator(context).get();
        }
      },
    );
  }

  Widget buildLoadedContent(List<Canteen> canteens) => InkWell(
        onTap: () async {
          await showDialog(
            context: context,
            builder: (ctx) => createCanteenSelectionDialog(canteens),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          height: 48,
          child: Padding(
            padding: const EdgeInsets.all(2.5),
            child: Row(
              children: <Widget>[
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  color: Colors.transparent,
                  tooltip: _loc.canteen_selection_choose_canteen,
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (ctx) => createCanteenSelectionDialog(canteens),
                    );
                  },
                ),
                Expanded(
                  child: Text(
                    _selectedCanteen == null ? '' : _selectedCanteen.name,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        letterSpacing: 1.5,
                        fontSize: 18,
                        fontWeight: FontWeight.normal),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  color: Colors.white,
                  tooltip: _loc.canteen_selection_choose_canteen,
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (ctx) => createCanteenSelectionDialog(canteens),
                    );
                  },
                )
              ],
            ),
          ),
        ),
      );

  Widget createCanteenSelectionDialog(List<Canteen> canteens) => AlertDialog(
        title: Text(_loc.canteen_selection_choose_canteen),
        content: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            width: MediaQuery.of(context).size.height * 0.9,
            child: ListView.builder(
              itemCount: canteens.length,
              itemBuilder: (context, index) => RadioListTile(
                title: Text(canteens[index].name),
                activeColor: Colors.black,
                value: canteens[index],
                groupValue: canteens
                    .firstWhere((canteen) => canteen.id == _selectedCanteen.id),
                onChanged: _selectCanteen,
                controlAffinity: ListTileControlAffinity.trailing,
              ),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: Text(
              _loc.canteen_selection_okay,
              style: const TextStyle(color: Colors.black),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );

  void _selectCanteen(Canteen canteen) {
    setState(() => _selectedCanteen = canteen);
    BlocProvider.of<CanteenPlanBloc>(context)
        .add(UpdateSelectedCanteen(canteen: _selectedCanteen));
    Navigator.of(context).pop();
  }
}
