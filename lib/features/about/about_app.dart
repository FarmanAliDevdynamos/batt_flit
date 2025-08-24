
import 'package:flutter/material.dart';
import '../../core/constants/color_manager.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_list_tile.dart';
import 'details_screens/personal_data.dart';
import 'details_screens/service_agreement.dart';

class AboutApp extends StatelessWidget {
  const AboutApp({super.key});

  @override
  Widget build(BuildContext context) {

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      title: Text(
        'О приложении',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),

      body: Container(
        color: Colors.black,
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.025,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Важные документы:',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.055,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CustomListTile(
                    title: 'Сервисное соглашение',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      Icons.check_circle_outlined,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.06,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.04,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ServiceAgreement()),
                      );
                    },
                  ),
                  Divider(
                    color: ColorManager.greyone.withOpacity(0.3),
                    thickness: 1,
                    height: 1,
                    indent: screenWidth * 0.04,
                    endIndent: screenWidth * 0.04,
                  ),
                  CustomListTile(
                    title: 'Персональные данные',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      Icons.person_2_outlined,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.06,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.04,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PersonalData()),
                      );
                    },
                  ),
                  Divider(
                    color: ColorManager.greyone.withOpacity(0.3),
                    thickness: 1,
                    height: 1,
                    indent: screenWidth * 0.04,
                    endIndent: screenWidth * 0.04,
                  ),
                  CustomListTile(
                    title: 'Конфиденциальность',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      Icons.front_hand_outlined,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.06,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.04,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ServiceAgreement()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}