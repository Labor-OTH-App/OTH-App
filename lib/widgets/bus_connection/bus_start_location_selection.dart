import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class BusStartLocationSelection extends StatefulWidget {
  const BusStartLocationSelection({Key key}) : super(key: key);

  @override
  State<BusStartLocationSelection> createState() =>
      _BusStartLocationSelectionState();
}

class _BusStartLocationSelectionState extends State<BusStartLocationSelection> {
  final BusConnectionRepository _busStartLocationRepository =
      BusConnectionRepository.instance;

  AppLocalizations _loc;
  BusStartLocation _selectedBusStartLocation;

  Widget buildLoadedContent(List<BusStartLocation> busStartLocations) =>
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        height: 48,
        child: InkWell(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    _selectedBusStartLocation == null
                        ? ''
                        : '${_loc.bus_start_location_selection_from}: '
                            '${_selectedBusStartLocation.name}',
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      letterSpacing: 1.5,
                      fontSize: 18,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                const Icon(
                  Icons.filter_list,
                  color: Colors.white,
                )
              ],
            ),
          ),
          onTap: () async => showDialog(
            context: context,
            builder: (ctx) =>
                createSelectedBusConnectionDialog(busStartLocations),
          ),
        ),
      );

  Widget createSelectedBusConnectionDialog(
    List<BusStartLocation> busStartLocations,
  ) =>
      AlertDialog(
        title: Text(_loc.bus_start_location_selection_dialog_title),
        content: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.3,
            width: MediaQuery.of(context).size.width * 0.9,
            child: ListView.builder(
              itemCount: busStartLocations.length,
              itemBuilder: (context, index) => RadioListTile(
                title: Text(busStartLocations[index].name),
                activeColor: Colors.black,
                value: busStartLocations[index],
                groupValue: busStartLocations.firstWhere(
                  (busStartLocation) =>
                      busStartLocation.id == _selectedBusStartLocation.id,
                ),
                onChanged: _selectBusStartLocation,
                controlAffinity: ListTileControlAffinity.trailing,
              ),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: Text(_loc.bus_start_location_selection_dialog_okay),
          ),
        ],
      );

  void _selectBusStartLocation(BusStartLocation busStartLocation) {
    setState(() => _selectedBusStartLocation = busStartLocation);
    BlocProvider.of<BusConnectionPlanBloc>(context).add(
      UpdateSelectedBusStartLocation(
        busStartLocation: _selectedBusStartLocation,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return FutureBuilder<BusStartLocation>(
      // ignore: discarded_futures
      future: _busStartLocationRepository.getStoredBusStartLocation(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError) {
            _selectedBusStartLocation = snapshot.data;
            return buildLoadedContent(
              _busStartLocationRepository.getBusStartLocations(),
            );
          } else {
            return Text(_loc.bus_start_location_selection_loading_error);
          }
        } else {
          return LoadingIndicator(context).get();
        }
      },
    );
  }
}
