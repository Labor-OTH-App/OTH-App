
import 'package:flutter/material.dart';
import 'package:oth_app/models/canteen/canteen.dart';

class CanteenSelection extends StatefulWidget {
  final List<Canteen> canteens;
  final Canteen selectedCanteen;
  final Function onSelect;

  CanteenSelection(this.canteens, this.selectedCanteen, this.onSelect);

  @override
  _CanteenSelectionState createState() => _CanteenSelectionState();
}

class _CanteenSelectionState extends State<CanteenSelection> {

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      height: 40,
      child: InkWell(
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.selectedCanteen == null ? "" : widget.selectedCanteen.name,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 1.5,
                    fontSize: 18,
                    fontWeight: FontWeight.normal
                  ),
                ),
              ),
            ],
          ),
        ),
        onTap: () => showDialog(
          context: context,
          builder: (ctx) => createCanteenSelectionDialog(widget.canteens),
        ),
      ),
    );
  }

  Widget createCanteenSelectionDialog(List<Canteen> canteens) {
    return AlertDialog(
      title: Text("Wähle deine Mensa"),
      content: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          width: MediaQuery.of(context).size.height * 0.9,
          child: ListView.builder(
            itemCount: widget.canteens.length,
            itemBuilder: (context, index) {
              return RadioListTile(
                title: Text(widget.canteens[index].name),
                activeColor: Colors.black,
                value: widget.canteens[index],
                groupValue: widget.canteens.firstWhere((canteen) => canteen.id == widget.selectedCanteen.id),
                onChanged: (canteen) => widget.onSelect(canteen),
                controlAffinity: ListTileControlAffinity.trailing,
              );
            },
          ),
        ),
      ),
      actions: <Widget>[
        FlatButton(
          child: Text("Ok", style: TextStyle(color: Colors.black)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
