import 'package:flutter/material.dart';
import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_highlight/themes/darcula.dart';

class Body extends StatefulWidget {
  final CodeController controller;
  const Body({super.key, required this.controller});

  @override
  State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 300),
      child: CodeTheme(
        data: CodeThemeData(styles: darculaTheme),
        child: CodeField(
          expands: true,
          gutterStyle: GutterStyle(
            showErrors: true,
            showFoldingHandles: true,
            showLineNumbers: true,
          ),
          onChanged: (e) {},
          textStyle: TextStyle(
            fontFamily: 'IBMPlexMono',
            fontSize: 12,
          ),
          undoController: UndoHistoryController(
            value: UndoHistoryValue(canRedo: true, canUndo: true),
          ),
          controller: widget.controller,
          readOnly: false,
          enabled: true,
          wrap: true,
        ),
      ),
    );
  }
}
