import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/constants/color_manager.dart';

class CustomBottomSheetAction {
  final String title;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? backgroundColor;
  final Color? iconColor;
  final IconData? icon;
  final double? iconSize;

  CustomBottomSheetAction({
    required this.title,
    required this.onTap,
    this.textColor,
    this.backgroundColor,
    this.iconColor,
    this.icon,
    this.iconSize,
  });
}

Future<bool?> showCustomBottomSheet({
  required BuildContext context,
  required String title,
  String? message,
  required String warningImagePath,
  required List<CustomBottomSheetAction> actions,
}) async {
  return await showModalBottomSheet<bool?>(
    context: context,
    backgroundColor: ColorManager.semiSecondaryOne,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      final double screenWidth = MediaQuery.of(context).size.width;
      final double screenHeight = MediaQuery.of(context).size.height;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                height: 4,
                width: screenWidth * 0.1,
                margin: EdgeInsets.symmetric(vertical: screenHeight * 0.0125),
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.01),
            if (warningImagePath.isNotEmpty)
              SvgPicture.asset(
                warningImagePath,
                width: screenWidth * 0.22,
                height: screenWidth * 0.22,
                fit: BoxFit.contain,
              ),
            SizedBox(height: screenHeight * 0.02),
            // Title
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.064,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            // Optional Message
            if (message != null) ...[
              SizedBox(height: screenHeight * 0.02),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: screenWidth * 0.034,
                ),
              ),
            ],
            SizedBox(height: screenHeight * 0.03),
            // Actions (Buttons in a Row)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (int i = 0; i < actions.length; i++) ...[
                  if (i > 0) SizedBox(width: screenWidth * 0.022),
                  Expanded(
                    flex: i == 0 ? 4 : 6,
                    child: SizedBox(
                      height: screenHeight * 0.07,
                      child: ElevatedButton(
                        onPressed: actions[i].onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: actions[i].backgroundColor ?? (i == 0 ? const Color(0xFF2E2E2E) : ColorManager.semiPrimaryOne),
                          padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (actions[i].icon != null) ...[
                              Icon(
                                actions[i].icon,
                                color: actions[i].iconColor ?? (i == 0 ? Colors.white : Colors.black),
                                size: actions[i].iconSize ?? (screenWidth * 0.05),
                              ),
                              SizedBox(width: screenWidth * 0.01),
                            ],
                            Text(
                              actions[i].title,
                              style: TextStyle(
                                color: actions[i].textColor ?? (i == 0 ? Colors.white : Colors.black),
                                fontSize: screenWidth * 0.04,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: screenHeight * 0.025),
          ],
        ),
      );
    },
  );
}