import 'package:flutter/material.dart';
import 'dart:math';

class Styles {
  Styles({required BuildContext context}) {
    _screenWidth = MediaQuery.of(context).size.width;

    if (isDesktop) {
      _titleFontSize = 36;
      _subtitleFontSize = 22;
      _numberFontSize = 28;
      inputCardHeight = 55;
      buttonSize = 48;
    } else {
      _titleFontSize = 28;
      _subtitleFontSize = 16;
      _numberFontSize = 24;
      inputCardHeight = 45;
      buttonSize = 32;
    }
    cardWidth = min(_screenWidth * 0.85, 400);
  }

  // desktop/mobile:
  late double _screenWidth;
  bool get isDesktop => _screenWidth > 768;

  // font sizes:
  late final double _titleFontSize;
  late final double _subtitleFontSize;
  late final double _numberFontSize;

  // button sizes:
  late final double buttonSize;

  // cards:
  late double cardWidth;
  late double inputCardHeight;

  // dialogs:
  EdgeInsets get dialogInsetPadding {
    double desktopPadding = (_screenWidth / 2) - 420;
    if (desktopPadding <= 0) desktopPadding = 100;

    return EdgeInsets.symmetric(horizontal: isDesktop ? desktopPadding : 30);
  }

  // colors:
  static const Color backgroundColor = Colors.white;
  static const Color iconColor = Colors.black;
  static const Color green = Color(0xFF29F256);
  static const Color yellow = Color(0xFFFCFF5A);
  static const Color orange = Color(0xFFF9CC2D);
  static const Color red = Color(0xFFFB5A5A);
  static const Color blue = Color(0xFF3B82F6);

  // buttons: Enter is outlined; Price Mode is the same button (shape, border
  // width, padding, text style, no shadow) filled blue with white text.
  static final RoundedRectangleBorder _buttonShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(15));

  ButtonStyle outlinedButtonStyle() => TextButton.styleFrom(
        side: const BorderSide(width: 2, color: Color(0x40000000)),
        shape: _buttonShape,
        foregroundColor: const Color(0xFF444444),
      );

  ButtonStyle filledButtonStyle({Color color = blue}) => TextButton.styleFrom(
        side: BorderSide(width: 2, color: color),
        shape: _buttonShape,
        foregroundColor: Colors.white,
      ).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return Color.lerp(color, Colors.black, 0.3);
          }
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)) {
            return Color.lerp(color, Colors.black, 0.12);
          }
          return color;
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      );

  // text styles:
  late TextStyle titleTextStyle = TextStyle(fontSize: _titleFontSize);
  late TextStyle subtitleTextStyle = TextStyle(fontSize: _subtitleFontSize);
  late TextStyle numberTextStyle = TextStyle(fontSize: _numberFontSize);
  late TextStyle guessTextStyle = TextStyle(
      fontSize: _numberFontSize, color: Colors.black.withOpacity(0.65));
  final TextStyle infoTextStyle = const TextStyle(
    fontFamily: 'Inria Sans',
    fontSize: 16,
  );
  final TextStyle infoTextStyleUnderline = const TextStyle(
    fontFamily: 'Inria Sans',
    fontSize: 16,
    decoration: TextDecoration.underline,
  );
}
