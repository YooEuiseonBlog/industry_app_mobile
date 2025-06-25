import 'package:flutter/material.dart';

class InputField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final double height;
  final Color borderColor;
  final String? hintText;
  final VoidCallback? onTap;
  final void Function(String)? onSubmitted;
  const InputField({
    super.key,
    this.controller,
    this.focusNode,
    this.height = 40.0,
    this.borderColor = Colors.grey,
    this.hintText,
    this.onTap,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isReadOnly = onTap != null;

    return Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        readOnly: isReadOnly,
        onSubmitted: onSubmitted,
        onTap: onTap,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: hintText,
        ),
      ),
    );
  }
}
