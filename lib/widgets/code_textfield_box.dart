import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/color_manager.dart';

class CodeTextFormFieldBox extends StatefulWidget {
  final String? hintText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final Function(String)? onChanged;
  final FocusNode? focusNode;
  final bool hasError;
  final double width;
  final double height;

  const CodeTextFormFieldBox({
    super.key,
    this.hintText,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.readOnly = false,
    this.onChanged,
    this.focusNode,
    this.hasError = false,
    this.width = 48,
    this.height = 48,
  });

  @override
  State<CodeTextFormFieldBox> createState() => _CodeTextFormFieldBoxState();
}

class _CodeTextFormFieldBoxState extends State<CodeTextFormFieldBox> {
  bool _isFilled = false;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(() {
      setState(() {});
    });
    widget.controller.addListener(_updateFilledState);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    widget.controller.removeListener(_updateFilledState);
    super.dispose();
  }

  void _updateFilledState() {
    setState(() {
      _isFilled = widget.controller.text.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(screenWidth * 0.025),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: screenWidth * 0.02,
              offset: Offset(0, screenHeight * 0.0025),
            ),
          ],
        ),
        child: TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          style: TextStyle(
            color: ColorManager.whiteone,
            fontSize: screenWidth * 0.04,
          ),
          keyboardType: widget.keyboardType,
          keyboardAppearance: Theme.of(context).brightness == Brightness.dark
              ? Brightness.dark
              : Brightness.light, // Adjust keyboard to theme
          textAlign: TextAlign.center,
          maxLength: 1,
          inputFormatters: [
            LengthLimitingTextInputFormatter(1),
            if (widget.inputFormatters != null) ...widget.inputFormatters!,
          ],
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: ColorManager.greyone,
              fontSize: screenWidth * 0.04,
            ),
            filled: true,
            fillColor: ColorManager.semiSecondaryOne,
            contentPadding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.03,
              vertical: screenHeight * 0.015,
            ),
            counterText: '',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? Colors.red : (_isFilled ? const Color(0xFFFFF155) : ColorManager.semiSecondaryOne),
                width: screenWidth * 0.00375,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? Colors.red : (_isFilled ? const Color(0xFFFFF155) : ColorManager.semiSecondaryOne),
                width: screenWidth * 0.00375,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: widget.hasError ? Colors.red : (_isFilled ? const Color(0xFFFFF155) : ColorManager.semiPrimaryOne),
                width: screenWidth * 0.00375,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: Colors.red,
                width: screenWidth * 0.00375,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              borderSide: BorderSide(
                color: Colors.red,
                width: screenWidth * 0.00375,
              ),
            ),
          ),
          validator: widget.validator,
          onChanged: (value) {
            _updateFilledState();
            widget.onChanged?.call(value);
          },
          readOnly: widget.readOnly,
        ),
      ),
    );
  }
}