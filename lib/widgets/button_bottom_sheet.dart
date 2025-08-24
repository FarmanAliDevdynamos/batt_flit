import 'package:flutter/material.dart';

import 'app_button.dart';


class CustomBottomSheet extends StatelessWidget {
  final String title;
  final List<BottomSheetOption> options;
  final String cancelText;
  final Color backgroundColor;
  final Color buttonColor;
  final Color textColor;
  final Color optionColor;
  final VoidCallback? onCancel;

  const CustomBottomSheet({
    required this.title,
    required this.options,
    this.cancelText = 'ОТМЕНА',
    this.backgroundColor = Colors.black,
    this.buttonColor = const Color(0xFF2E2E2E),
    this.textColor = Colors.white,
    this.optionColor = Colors.blue,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;


    const double paddingMultiplier = 0.04;
    const double borderRadiusMultiplier = 0.03;
    const double titlePaddingMultiplier = 0.05;
    const double optionHeightMultiplier = 0.08;
    const double fontSizeMultiplier = 0.045;
    const double dividerIndentMultiplier = 0.05;


    final dynamicHeight = screenHeight * titlePaddingMultiplier +
        (options.length * screenHeight * optionHeightMultiplier) +
        screenHeight * titlePaddingMultiplier +
        screenHeight * 0.05;

    return SizedBox(
      height: dynamicHeight,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(screenWidth * borderRadiusMultiplier),
            topRight: Radius.circular(screenWidth * borderRadiusMultiplier),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * paddingMultiplier),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenHeight * titlePaddingMultiplier),
                child: Container(
                  decoration: BoxDecoration(
                    color: buttonColor,
                    borderRadius: BorderRadius.circular(screenWidth * borderRadiusMultiplier),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                        child: Text(
                          title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: screenWidth * fontSizeMultiplier * 0.7,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      ...options.map((option) => Column(
                        children: [
                          Divider(
                            color: Colors.grey.withOpacity(0.3),
                            thickness: 1,
                            height: 1,
                            indent: screenWidth * dividerIndentMultiplier,
                            endIndent: screenWidth * dividerIndentMultiplier,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: screenHeight * 0.02),
                            child: GestureDetector(
                              onTap: option.onTap,
                              child: Text(
                                option.text,
                                style: TextStyle(
                                  color: optionColor,
                                  fontSize: screenWidth * fontSizeMultiplier,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      )).toList(),
                    ],
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              AppButton(
                text: cancelText,
                textColor: optionColor,
                buttonColor: buttonColor,
                onTap: onCancel ?? () => Navigator.pop(context),
              ),
              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  static void showOptionsBottomSheet(BuildContext context, {
    required String title,
    required List<BottomSheetOption> options,
    String cancelText = 'ОТМЕНА',
    Color backgroundColor = Colors.black,
    Color buttonColor = const Color(0xFF2E2E2E),
    Color textColor = Colors.white,
    Color optionColor = Colors.blue,
    VoidCallback? onCancel,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: backgroundColor,
      isScrollControlled: true,
      builder: (BuildContext context) => CustomBottomSheet(
        title: title,
        options: options,
        cancelText: cancelText,
        backgroundColor: backgroundColor,
        buttonColor: buttonColor,
        textColor: textColor,
        optionColor: optionColor,
        onCancel: onCancel,
      ),
    );
  }
}


class BottomSheetOption {
  final String text;
  final VoidCallback? onTap;

  BottomSheetOption({required this.text, this.onTap});
}
