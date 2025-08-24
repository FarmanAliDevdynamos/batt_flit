import 'package:flutter/material.dart';

import '../core/constants/color_manager.dart';


class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final bool loading;
  final Color? buttonColor;
  final Color? shadowColor;
  final Color? textColor;
  final Widget? prefixIcon;
  final double? height;
  final double? width;
  final double? fontSize;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.loading = false,
    this.buttonColor,
    this.shadowColor,
    this.textColor,
    this.prefixIcon,
    this.height,
    this.width,
    this.fontSize,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return GestureDetector(
      onTapDown: (details) {
        if (!widget.loading) {
          setState(() {
            _isTapped = true; // Show tap feedback
          });
        }
      },
      onTapUp: (details) {
        if (!widget.loading) {
          setState(() {
            _isTapped = false;
          });
          widget.onTap();
        }
      },
      onTapCancel: () {
        setState(() {
          _isTapped = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: widget.height ?? screenHeight * 0.07,
        width: widget.width ?? double.infinity,
        decoration: BoxDecoration(
          color: _isTapped
              ? (widget.buttonColor ?? ColorManager.semiPrimaryOne).withOpacity(0.7)
              : widget.buttonColor ?? ColorManager.semiPrimaryOne, // Normal color
          borderRadius: BorderRadius.circular(12),

        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null) ...[
                widget.prefixIcon!,
                SizedBox(width: screenWidth * 0.02),
              ],
              widget.loading
                  ? SizedBox(
                height: screenWidth * 0.06,
                width: screenWidth * 0.06,
                child: CircularProgressIndicator(
                  strokeWidth: screenWidth * 0.00625,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    widget.textColor ?? Colors.white,
                  ),
                ),
              )
                  : Text(
                widget.text,
                style: TextStyle(
                  color: widget.textColor ?? Colors.black,
                  fontSize: widget.fontSize ?? screenWidth * 0.04,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}