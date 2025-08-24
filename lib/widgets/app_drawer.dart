import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../features/becomePartner/become_partner_screen.dart';
import '../../features/home/home_screen.dart';
import '../core/constants/color_manager.dart';
import 'app_button.dart';

class AppDrawer extends StatelessWidget {
  final String userName;
  final String phoneNumber;
  final String? profileImagePath;
  final VoidCallback? onProfileTap;
  final VoidCallback? onPaymentMethodTap;
  final VoidCallback? onSubscriptionTap;
  final VoidCallback? onRentalHistoryTap;
  final VoidCallback? onSupportTap;
  final VoidCallback? onAboutAppTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onPartnerTap;

  const AppDrawer({
    super.key,
    required this.userName,
    required this.phoneNumber,
    this.profileImagePath,
    this.onProfileTap,
    this.onPaymentMethodTap,
    this.onSubscriptionTap,
    this.onRentalHistoryTap,
    this.onSupportTap,
    this.onAboutAppTap,
    this.onSettingsTap,
    this.onPartnerTap,
  });

  @override
  Widget build(BuildContext context) {

    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Drawer(
      backgroundColor: const Color(0xFF1C1C1E),
      child: Column(
        children: [
          Container(
            color: const Color(0xFF1C1C1E),
            padding: EdgeInsets.only(
              top: screenHeight * 0.06,
              left: screenWidth * 0.05,
              right: screenWidth * 0.05,
              bottom: screenHeight * 0.02,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> HomeScreen()));
                  },
                  child: Container(
                    width: screenWidth * 0.12,
                    height: screenWidth * 0.12,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                        size: (screenWidth * 0.06).clamp(20, 30),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                Row(
                  children: [

                    Container(
                      width: screenWidth * 0.15,
                      height: screenWidth * 0.15,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF2C2C2E),
                        border: Border.all(
                          color: const Color(0xFF3C3C3E),
                          width: screenWidth * 0.005,
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.0375),
                    // User name and phone
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: (screenWidth * 0.045).clamp(16, 24),
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: screenHeight * 0.005),
                          Text(
                            phoneNumber,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: (screenWidth * 0.035).clamp(12, 18),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const DrawerDivider(),
          SizedBox(height: screenHeight * 0.01275),
          DrawerMenuItem(
            icon: CupertinoIcons.person_fill,
            title: 'Профиль',
            onTap: onProfileTap,
          ),
          SizedBox(height: screenHeight * 0.01275),
          const DrawerDivider(),
          SizedBox(height: screenHeight * 0.01875),
          DrawerMenuItem(
            icon: CupertinoIcons.creditcard_fill,
            title: 'Способ оплаты',
            onTap: onPaymentMethodTap,
          ),
          DrawerMenuItem(
            icon: CupertinoIcons.calendar_badge_plus,
            title: 'История аренды',
            onTap: onRentalHistoryTap,
          ),
          SizedBox(height: screenHeight * 0.01875),
          const DrawerDivider(),
          SizedBox(height: screenHeight * 0.01875),
          DrawerMenuItem(
            icon: Icons.chat_bubble,
            title: 'Поддержка',
            onTap: onSupportTap,
          ),
          DrawerMenuItem(
            icon: CupertinoIcons.info_circle_fill,
            title: 'О приложении',
            onTap: onAboutAppTap,
          ),
          DrawerMenuItem(
            icon: CupertinoIcons.gear_alt_fill,
            title: 'Настройки',
            onTap: onSettingsTap,
          ),
          SizedBox(height: screenHeight * 0.01875),
          const DrawerDivider(),
          Padding(
            padding: EdgeInsets.all(screenWidth * 0.05),
            child: AppButton(
              text: 'Стать партнером',
              buttonColor: const Color(0xFF2C2C2E),
              textColor: ColorManager.whiteone,
              prefixIcon: Icon(
                Icons.stacked_line_chart,
                color: ColorManager.whiteone,
                size: (screenWidth * 0.06).clamp(20, 30),
              ),
              height: screenHeight * 0.07,
              fontSize: (screenWidth * 0.04).clamp(14, 20),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BecomePartnerScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const DrawerMenuItem({
    Key? key,
    required this.icon,
    required this.title,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return ListTile(
      leading: Icon(
        icon,
        color: Colors.grey,
        size: (screenWidth * 0.06).clamp(20, 30),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: (screenWidth * 0.04).clamp(14, 20),
        ),
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        Navigator.pop(context);
        if (onTap != null) {
          onTap!();
        }
      },
    );
  }
}

class DrawerDivider extends StatelessWidget {
  const DrawerDivider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    return Divider(
      color: const Color(0xFF2C2C2E),
      thickness: (screenWidth * 0.0025).clamp(1, 2),
      height: 1,
    );
  }
}