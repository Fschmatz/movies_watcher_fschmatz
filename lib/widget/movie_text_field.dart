import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MovieTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isRequired;
  final int maxLines;
  final int maxLength;
  final bool isValid;

  const MovieTextField({
    super.key,
    required this.label,
    required this.controller,
    this.isRequired = false,
    this.maxLines = 1,
    required this.maxLength,
    this.isValid = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: TextField(
        minLines: 1,
        maxLines: maxLines,
        maxLength: maxLength,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        textCapitalization: TextCapitalization.sentences,
        keyboardType: TextInputType.text,
        controller: controller,
        decoration: InputDecoration(
          helperText: isRequired ? "* Required" : "",
          labelText: label,
          errorText: isValid ? null : "$label is empty or invalid",
        ),
      ),
    );
  }
}
