import 'package:flutter/material.dart';

class ColorManager{
  static Color semiPrimaryOne = HexColor.fromHex("#FFF155");
  static Color primaryone = HexColor.fromHex("#121212");
  static Color secondary = HexColor.fromHex("#59B896");
  static Color semiSecondaryOne = HexColor.fromHex("#212121");
  static Color greyone = HexColor.fromHex("#808080");
  static Color whiteone = HexColor.fromHex("#FFFFFF");
  static Color glay = HexColor.fromHex("#1C1C1E");
  static Color blue = HexColor.fromHex("#0A84FF");
  static Color red = HexColor.fromHex("#FF453A");
  static Color secondaryTO = HexColor.fromHex("#FF453A");
  static const Color primary = Colors.black;
  static const Color white = Colors.white;
  static const Color grey = Colors.grey;
  static const Color semiSecondary = Colors.black54;
  static const Color semiPrimary = Colors.black87;
}

extension HexColor on Color{
  static Color fromHex(String hexColorString){
    hexColorString = hexColorString.replaceAll('#', '');
    if(hexColorString.length == 6){
      hexColorString = "FF$hexColorString";
    }
    return Color(int.parse(hexColorString,radix: 16));
  }
}