import 'package:flutter/material.dart';

class NavigationMenu extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final iconSize = 60.0;
    final iconColor = Theme.of(context).primaryColor;

    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              IconButton(
                icon: Icon(Icons.account_circle, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.room, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.room_service, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              IconButton(
                icon: Icon(Icons.beach_access, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.shopping_cart, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.access_time, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
            ],
          ),Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              IconButton(
                icon: Icon(Icons.ac_unit, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.add_to_home_screen, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
              IconButton(
                icon: Icon(Icons.account_balance_wallet, color: iconColor,),
                onPressed: () => print("Button pressed"),
                iconSize: iconSize,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
