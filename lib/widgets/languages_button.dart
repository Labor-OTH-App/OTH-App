import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/languages_service.dart';

class LanguagesSwitcher extends StatelessWidget {
  const LanguagesSwitcher({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languagesProvider = Provider.of<LanguagesService>(context);


    const Color backgroundColor = Colors.white70;

    const Color buttonColor = Colors.blueAccent;

    const Color textColor = Colors.black;

    final List<String> values = ["English", "Deutsch"];
    return SizedBox(
      width: 200,
      height: 30,
      child: Stack(
        children: <Widget>[
          InkWell(
            onHover: (_) {},
            onTap: () {
              Provider.of<LanguagesService>(context, listen: false).changeLanguages();
            },
            child: Container(
              height: 30,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(
                          values[0],
                          style: const TextStyle(
                            fontFamily: "Open Sans",
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          values[1],
                          style: const TextStyle(
                            fontFamily: "Open Sans",
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ]),
            ),
          ),
          InkWell(
            onHover: (_) {},
            onTap: () {
              Provider.of<LanguagesService>(context, listen: false).changeLanguages();
            },
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.decelerate,
              alignment: !languagesProvider.isGermanOn
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Container(
                width: 100,
                height: 30,
                decoration: ShapeDecoration(
                  color: buttonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  !languagesProvider.isGermanOn ? values[0] : values[1],
                  style: const TextStyle(
                    fontFamily: "Open Sans",
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}