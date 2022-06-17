import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/repositories/bus_connection_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class BusStartLocationSelection extends StatefulWidget {
  const BusStartLocationSelection({Key key}) : super(key: key);

  @override
  _BusStartLocationSelectionState createState() =>
      _BusStartLocationSelectionState();
}

class _BusStartLocationSelectionState extends State<BusStartLocationSelection> {
  final BusConnectionRepository _busStartLocationRepository =
      BusConnectionRepository.instance;

  BusStartLocation _selectedBusStartLocation;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<BusStartLocation>(
      future: _busStartLocationRepository.getStoredBusStartLocation(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError) {
            _selectedBusStartLocation = snapshot.data;
            return buildLoadedContent(
                _busStartLocationRepository.getBusStartLocations());
          } else {
            return Provider.of<LanguagesService>(context).isGermanOn ? const Text(
                "Es ist ein Fehler aufgetreten. Bitte versuche es später nochmal.") : const Text("An error has occurred. Please try again later.");
          }
        } else {
          return LoadingIndicator(context).get();
        }
      },
    );
  }

  Widget buildLoadedContent(List<BusStartLocation> busStartLocations) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      height: 48,
      child: InkWell(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _selectedBusStartLocation == null
                      ? ''
                      : Provider.of<LanguagesService>(context).isGermanOn ? 'Von: ' : 'From: ' + _selectedBusStartLocation.name,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      letterSpacing: 1.5,
                      fontSize: 18,
                      fontWeight: FontWeight.normal),
                ),
              ),
              const Icon(
                Icons.filter_list,
                color: Colors.white,
              )
            ],
          ),
        ),
        onTap: () => showDialog(
          context: context,
          builder: (ctx) =>
              createSelectedBusConnectionDialog(busStartLocations),
        ),
      ),
    );
  }

  Widget createSelectedBusConnectionDialog(
      List<BusStartLocation> busStartLocations) {
    return AlertDialog(
      title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("Wähle deinen Standort"): const Text("Choose your location"),
      content: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          width: MediaQuery.of(context).size.width * 0.9,
          child: ListView.builder(
            itemCount: busStartLocations.length,
            itemBuilder: (context, index) {
              return RadioListTile(
                title: Text(busStartLocations[index].name),
                activeColor: Colors.black,
                value: busStartLocations[index],
                groupValue: busStartLocations.firstWhere((busStartLocation) =>
                    busStartLocation.id == _selectedBusStartLocation.id),
                onChanged: _selectBusStartLocation,
                controlAffinity: ListTileControlAffinity.trailing,
              );
            },
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text("Ok"),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  void _selectBusStartLocation(BusStartLocation busStartLocation) {
    setState(() => _selectedBusStartLocation = busStartLocation);
    BlocProvider.of<BusConnectionPlanBloc>(context).add(
        UpdateSelectedBusStartLocation(
            busStartLocation: _selectedBusStartLocation));
    Navigator.of(context).pop();
  }
}
