import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/color_manager.dart';

class CustomTextFormField extends StatefulWidget {
  final String hintText;
  final bool isPassword;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final IconData? visibleIcon;
  final IconData? invisibleIcon;
  final IconData? prefixIcon;
  final VoidCallback? onPrefixIconPressed;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final Color? suffixIconColor;
  final Color? prefixIconColor;
  final bool isCurrencyField;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final Function(String)? onChanged;
  final Widget? suffixWidget;
  final int? maxLength; // Added as optional

  const CustomTextFormField({
    super.key,
    required this.hintText,
    this.isPassword = false,
    required this.controller,
    this.validator,
    this.visibleIcon,
    this.invisibleIcon,
    this.prefixIcon,
    this.onPrefixIconPressed,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.suffixIconColor,
    this.prefixIconColor,
    this.isCurrencyField = false,
    this.onTap,
    this.keyboardType,
    this.inputFormatters,
    this.readOnly = false,
    this.onChanged,
    this.suffixWidget,
    this.maxLength, // Added to constructor
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _isObscured = true;
  bool _isFocused = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    const double paddingMultiplier = 0.04;
    const double borderRadiusMultiplier = 0.02;
    const double iconSizeMultiplier = 0.05;
    const double shadowBlurMultiplier = 0.02;
    const double shadowOffsetMultiplier = 0.005;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: screenWidth * shadowBlurMultiplier,
            offset: Offset(0, screenWidth * shadowOffsetMultiplier),
          ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        style: TextStyle(color: ColorManager.whiteone, fontSize: screenWidth * 0.04),
        obscureText: widget.isPassword ? _isObscured : false,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        maxLength: widget.maxLength, // Pass maxLength to TextFormField
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: ColorManager.greyone, fontSize: screenWidth * 0.04),
          filled: true,
          fillColor: ColorManager.semiSecondaryOne,
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * paddingMultiplier,
            vertical: screenWidth * paddingMultiplier,
          ),
          prefixIcon: widget.prefixIcon != null
              ? Container(
            margin: EdgeInsets.only(
              left: screenWidth * paddingMultiplier,
              right: screenWidth * 0.02,
            ),
            child: Icon(
              widget.prefixIcon,
              color: _isFocused
                  ? ColorManager.semiPrimaryOne
                  : widget.prefixIconColor ?? Colors.black54,
              size: screenWidth * iconSizeMultiplier,
            ),
          )
              : null,
          suffixIcon: _buildSuffixIcon(),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
            borderSide: BorderSide(
              color: ColorManager.semiSecondaryOne,
              width: screenWidth * 0.003,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
            borderSide: BorderSide(
              color: ColorManager.semiSecondaryOne,
              width: screenWidth * 0.003,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
            borderSide: BorderSide(
              color: ColorManager.primaryone,
              width: screenWidth * 0.003,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
            borderSide: BorderSide(
              color: Colors.red[400]!,
              width: screenWidth * 0.003,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
            borderSide: BorderSide(
              color: Colors.red[400]!,
              width: screenWidth * 0.003,
            ),
          ),
        ),
        validator: widget.validator,
        onChanged: widget.onChanged,
        readOnly: widget.readOnly || widget.onTap != null,
        onTap: widget.onTap,
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    final screenWidth = MediaQuery.of(context).size.width;
    const double iconSizeMultiplier = 0.05;
    const double paddingMultiplier = 0.04;

    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _isObscured
              ? (widget.invisibleIcon ?? Icons.visibility_off)
              : (widget.visibleIcon ?? Icons.visibility),
          color: _isFocused
              ? ColorManager.whiteone
              : widget.suffixIconColor ?? Colors.white,
          size: screenWidth * iconSizeMultiplier,
        ),
        onPressed: () {
          setState(() {
            _isObscured = !_isObscured;
          });
        },
      );
    } else if (widget.suffixWidget != null) {
      return IconButton(
        icon: Padding(
          padding: EdgeInsets.only(right: screenWidth * paddingMultiplier),
          child: widget.suffixWidget!,
        ),
        onPressed: widget.onSuffixIconPressed,
      );
    } else if (widget.suffixIcon != null) {
      return IconButton(
        icon: Icon(
          widget.suffixIcon,
          color: _isFocused
              ? ColorManager.whiteone
              : widget.suffixIconColor ?? Colors.grey,
          size: screenWidth * iconSizeMultiplier,
        ),
        onPressed: widget.onSuffixIconPressed,
      );
    }
    return null;
  }
}