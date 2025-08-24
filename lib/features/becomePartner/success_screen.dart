import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';

class SuccessScreen extends StatefulWidget {
  const SuccessScreen({super.key});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  @override
  Widget build(BuildContext context) {

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(ImageAssets.successLogo),
                  SizedBox(height: screenHeight * 0.04),
                  Text(
                    'Заявка отправлена!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Мы получили Вашу заявку на сотрудничество и свяжемся с Вами в ближайшее время',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: screenWidth * 0.035,
                    ),
                  ),
                ],
              ),
            ),
            // Button at the bottom
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.04),
              child: AppButton(
                text: 'На главную',
                onTap: () {
                  Navigator.pop(context);
                },
                buttonColor: ColorManager.semiSecondaryOne,
                textColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}