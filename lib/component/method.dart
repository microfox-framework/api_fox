import 'package:material_ui/material_ui.dart';

class Method extends StatelessWidget {
  final String method;
  final bool selected;
  final double? height;

  const Method({
    super.key,
    required this.method,
    required this.selected,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 55,
      height: height ?? 22,
      color: getColor(method),
      child: Center(
        child: Text(
          method,
          style: TextStyle(
            fontSize: 10,
            color: selected ? Colors.white : Colors.white,
          ),
        ),
      ),
    );
  }
}

Color getColor(String method) {
  switch (method) {
    case 'GET':
      return Colors.blueAccent;
    case 'POST':
      return Colors.green;
    case 'PUT':
      return Colors.deepOrange;
    case 'DELETE':
      return Colors.redAccent;
    case 'PATCH':
      return Colors.greenAccent;
  }
  return Colors.white;
}
