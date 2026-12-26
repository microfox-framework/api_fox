import 'package:api_fox/controller/openapi_controller.dart';
import 'package:api_fox/model/parameter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ParameterField extends StatefulWidget {
  final Parameter parameter;
  const ParameterField({super.key, required this.parameter});

  @override
  State<ParameterField> createState() => _ParameterFieldState();
}

class _ParameterFieldState extends State<ParameterField> {
  final openApiController = Get.find<OpenApiController>();

  @override
  Widget build(BuildContext context) {
    final ctrl = openApiController.getParamController(
      widget.parameter.name,
      example: widget.parameter.example ?? '',
    );
    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: Color.fromRGBO(55, 57, 66, 1),
        border: BoxBorder.all(color: Colors.white24),
      ),
      child: Row(
        spacing: 12,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.parameter.required)
            Text('*', style: TextStyle(color: Colors.red)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.parameter.name,
                style: TextStyle(fontFamily: 'IBMPlexMono', fontSize: 12),
              ),
              Text(
                widget.parameter.type,
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                TextField(
                  controller: ctrl,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 12,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Color.fromRGBO(34, 40, 40, 255),
                    contentPadding: EdgeInsets.all(10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: Colors.white24),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.zero,
                      borderSide: BorderSide(color: Colors.orange),
                    ),
                  ),
                ),
                if (widget.parameter.description != null &&
                    widget.parameter.description!.trim().isNotEmpty)
                  Text(
                    widget.parameter.description!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontFamily: 'IBMPlexMono',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
