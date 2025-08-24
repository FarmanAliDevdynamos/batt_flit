import 'package:flutter/material.dart';
import 'package:untitled1/core/constants/color_manager.dart';

class CustomPaymentTile extends StatelessWidget {
  final String title;
  final bool showLeadingIcon;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final Widget? suffixIcon;
  final VoidCallback onTap;
  final String leadingText;
  final String trailingText;

  const CustomPaymentTile({
    super.key,
    required this.title,
    this.showLeadingIcon = false,
    this.leadingIcon,
    this.trailingIcon,
    this.suffixIcon,
    required this.onTap,
    this.leadingText = '',
    this.trailingText = '',
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scaleFactor = screenWidth / 375; // Base scale factor for 375px width

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16 * scaleFactor,
          vertical: 10 * scaleFactor,
        ),
        decoration: BoxDecoration(
          color:  Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(10 * scaleFactor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Leading section (text + icon)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showLeadingIcon && leadingIcon != null) ...[
                  if (leadingText.isNotEmpty)
                    Text(
                      leadingText,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14 * scaleFactor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (leadingText.isNotEmpty) SizedBox(width: 8 * scaleFactor),
                  leadingIcon!,
                ],
              ],
            ),
            // Title section
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2 * scaleFactor),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16 * scaleFactor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (suffixIcon != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [suffixIcon!],
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingText.isNotEmpty)
                  Text(
                    trailingText,
                    style: TextStyle(
                      color: ColorManager.secondary,
                      fontSize: 16 * scaleFactor,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                if (trailingText.isNotEmpty && trailingIcon != null) SizedBox(width: 8 * scaleFactor),
                if (trailingIcon != null) trailingIcon!,
              ],
            ),
          ],
        ),
      ),
    );
  }
}