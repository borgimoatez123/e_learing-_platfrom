import 'package:flutter/material.dart';

class DialogTheme {
  DialogTheme._();

  static DialogThemeData light() {
    return const DialogThemeData(
      backgroundColor: Colors.white,
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );
  }

  static DialogThemeData dark() {
    return const DialogThemeData(
      backgroundColor: Color.fromARGB(255, 4, 4, 4),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );
  }
}