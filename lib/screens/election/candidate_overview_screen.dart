import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/screens/election/candidate_favorites_screen.dart';
import 'package:oth_app/widgets/election/candidate_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateOverviewScreen extends StatefulWidget {
  static const routeName = "/candidate_overview_screen";

  @override
  _CandidateOverviewScreenState createState() {
    return _CandidateOverviewScreenState();
  }
}

class _CandidateOverviewScreenState extends State<CandidateOverviewScreen> {

  _CandidateOverviewScreenState() {
  //
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: new GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(new FocusNode());
        },

          child: SingleChildScrollView (
            child: Container(
              // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
              height: MediaQuery.of(context).size.height -
                  AppBar().preferredSize.height -
                  MediaQuery.of(context).padding.top,
              width: MediaQuery.of(context).size.width,
              child:_candidatesListView(),
            ),
          )
        ),

    );
  }

  Widget _appBarView() => AppBar(
    title: Text("KANDIDAT:INNEN"),
    centerTitle: true,
    actions: <Widget>[
      IconButton(
        icon: const Icon(Icons.bookmark),
        onPressed: () => Navigator.pushNamed(
            context, CandidateFavoritesScreen.routeName),
      )
    ],
  );

  Widget _candidatesListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<CandidateBloc>(context),
      listener: buildUiOnState,
      builder: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, CandidateState state) {
    if (state is CandidateUninitialized || state is CandidateLoading) {
      return _getLoadingContent();
    }
    if (state is CandidateLoaded) {
      if (state.candidates.length == 0) {
        return _getNoContent();
      }
      return _getLoadedContent(state.candidates);
    }
    return _getErrorContent();
  }

  Widget _getNoContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        "Keine Kandidat:innen vorhanden.",
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getLoadedContent(List<Candidate> candidates) {
    return Column(
          children: [
            Padding (
              padding: const EdgeInsets.only(top: 12, left: 6, right: 6, bottom: 6),
              child:
               Row (
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.max,

                children: [

                      TextButton(child: Text("Senat", style: TextStyle(color: Colors.black)), onPressed: applyFilter("Senat"), autofocus: true,),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    height: 48,
                    child:
                      TextButton(child: Text("Konvent", style: TextStyle(color: Colors.black)), onPressed: applyFilter("Konvent"), ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2.5, right: 2.5, top: 0, bottom: 0),
                      child:
                      TextButton(child: Text("Fakultätsrat", style: TextStyle(color: Colors.black)), onPressed: applyFilter("Fakultaetsrat"),),
                    ),
                  ),
              ],
                  ),
            ),

            Expanded (
              child:  ListView.builder(
                shrinkWrap: true,
                itemCount: candidates.length,
                itemBuilder: (BuildContext context, int index) =>
                    CandidateWidget(candidates[index], false),
              ),
            )

          ],

    );
  }

  Widget _getErrorContent() {
    return SingleChildScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
                padding: EdgeInsets.fromLTRB(10, 20, 10, 0),
                child: Text(
                    'Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.',
                    textAlign: TextAlign.center
                )
            ),
       //     CircleAvatar( // TODO
        //      radius: 28,
        //      backgroundColor: Color(int.parse("0xffcfd1d1")),
        //      child:IconButton(
         //       icon: Icon(Icons.refresh_outlined, size: 30, color: Colors.black),
        //        tooltip: 'Refresh',
        //        onPressed: _refresh,
         //     ),
          //  )
          ]
      ),
    );
  }

  applyFilter(String s) {
    print(s + " " + DateTime.now().toString() );

  }
}
