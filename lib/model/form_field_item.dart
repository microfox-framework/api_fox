import 'package:flutter/material.dart';

class FormFieldItem {
  final TextEditingController keyController;
  final TextEditingController valueController;

  FormFieldItem({String key = '', String value = ''})
      : keyController = TextEditingController(text: key),
        valueController = TextEditingController(text: value);

  String get key => keyController.text;
  String get value => valueController.text;

  bool get isEmpty => key.trim().isEmpty && value.trim().isEmpty;

  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}
