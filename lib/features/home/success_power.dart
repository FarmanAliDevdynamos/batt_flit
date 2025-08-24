import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../home/home_screen.dart'; // Import HomeScreen

class SuccessPower extends StatefulWidget {
  const SuccessPower({super.key});

  @override
  State<SuccessPower> createState() => _SuccessPowerState();
}

class _SuccessPowerState extends State<SuccessPower> {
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
                    'Вы взяли павербанк',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Не забудьте забрать его со станции.',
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
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HomeScreen(showTopContainer: true),
                    ),
                        (Route<dynamic> route) => false, // Remove all previous routes
                  );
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