import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/color_manager.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_list_tile.dart';
import 'FAQ/FAQ_screen.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  // Define the platform channel
  static const platform = MethodChannel('com.example.app/messenger');

  void _showMessengerBottomSheet(BuildContext context) async {

    const String telegramId = 'Telegram_id';
    const String whatsappNumber = '1234567890';
    const String smsNumber = '1234567890';

    // Deep links for each messaging app
    final Uri telegramUri = Uri.parse('https://t.me/$telegramId');
    final Uri whatsappUri = Uri.parse('https://wa.me/$whatsappNumber');
    final Uri smsUri = Platform.isIOS
        ? Uri.parse('sms://$smsNumber') // iMessage for iOS
        : Uri.parse('sms:$smsNumber?body=Hello%20Support'); // SMS for Android

    // Function to launch URLs
    Future<void> _launchUrl(Uri uri) async {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch ${uri.scheme}')),
        );
      }
    }

    try {
      // Call the native method to show the selection dialog
      final String? result = await platform.invokeMethod('showMessengerSelection');

      // Handle the user's selection
      if (result != null) {
        switch (result) {
          case 'telegram':
            await _launchUrl(telegramUri);
            break;
          case 'whatsapp':
            await _launchUrl(whatsappUri);
            break;
          case 'imessage':
            await _launchUrl(smsUri);
            break;
          case 'cancel':
          // User canceled the dialog
            break;
        }
      }
    } on PlatformException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error showing messenger selection: ${e.message}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      title: Text(
        'Поддержка',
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
              'Сначала попробуйте изучить это:',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.05,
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
                    title: 'Руководство пользователя',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      CupertinoIcons.doc,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.055,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.05,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => FaqScreen()),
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
                    title: 'Ответы на частые вопросы',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      CupertinoIcons.question_circle_fill,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.055,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.05,
                    ),
                    onTap: () {},
                  ),
                ],
              ),
            ),
            SizedBox(height: screenHeight * 0.03),
            Text(
              'Контакты поддержки:',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.05,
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
                    title: 'Написать в мессенджер',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      CupertinoIcons.chat_bubble,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.055,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.05,
                    ),
                    onTap: () {
                      _showMessengerBottomSheet(context);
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
                    title: 'Написать на почту',
                    showLeadingIcon: true,
                    leadingIcon: Icon(
                      CupertinoIcons.envelope,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.055,
                    ),
                    trailingIcon: Icon(
                      Icons.arrow_forward_ios,
                      color: ColorManager.greyone,
                      size: screenWidth * 0.05,
                    ),
                    onTap: () {},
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