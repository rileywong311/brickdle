import 'package:flutter/material.dart';
import 'package:legodle_app/styles.dart';
import 'package:legodle_app/models/guess.dart';

class GuessCard extends StatelessWidget {
  const GuessCard({super.key, required this.guess, this.label});

  final Guess guess;

  /// Text to show instead of the raw value (price mode shows dollars).
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5.0),
      child: SizedBox(
        width: Styles(context: context).cardWidth,
        height: 45,
        child: Container(
          color: guess.color,
          // constraints: const BoxConstraints(maxWidth: 400, maxHeight: 15),
          padding: const EdgeInsets.only(right: 15.0),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Filler',
                    style: TextStyle(color: Colors.black.withOpacity(0))),
                Text(
                  label ?? guess.toString(),
                  style: Styles(context: context).guessTextStyle,
                ),
                Icon(
                  guess.icon,
                  color: Colors.black.withOpacity(0.25),
                  size: 35,
                ),
              ]),
        ),
      ),
    );
  }
}
