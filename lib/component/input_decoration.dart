import 'package:flutter/material.dart';

InputDecoration fieldDecoration() {
  return const InputDecoration(
    isDense: true,
    filled: true,
    fillColor: Color.fromRGBO(34, 40, 40, 255),
    contentPadding: EdgeInsets.all(10),
    border: OutlineInputBorder(borderRadius: BorderRadius.zero),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Colors.white24),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Colors.orange),
    ),
  );
}
