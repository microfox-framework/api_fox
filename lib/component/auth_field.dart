import 'package:api_fox/component/input_decoration.dart';
import 'package:flutter/material.dart';

class AuthField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool obscure;
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            obscureText: obscure,
            style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
            decoration: fieldDecoration(),
          ),
        ),
      ],
    );
  }
}
