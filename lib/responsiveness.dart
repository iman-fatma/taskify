import 'package:flutter/material.dart';

class MediaQueryu {
  // Method to get the screen height.
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }


  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }
}