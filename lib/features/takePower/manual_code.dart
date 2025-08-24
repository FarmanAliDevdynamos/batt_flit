import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:untitled1/features/home/home_screen.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import 'dart:io' show Platform;

import '../../widgets/app_button.dart';
import '../../widgets/code_textfield_box.dart';
import '../../widgets/custom_appbar.dart';

class ManualCodeScreen extends StatefulWidget {
  const ManualCodeScreen({super.key});

  @override
  State<ManualCodeScreen> createState() => _ManualCodeScreenState();
}

class _ManualCodeScreenState extends State<ManualCodeScreen> {
  final List<TextEditingController> _controllers = List.generate(5, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(5, (_) => FocusNode());
  bool _showError = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  bool _validateFields() {
    for (var controller in _controllers) {
      if (controller.text.isEmpty) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double scaleFactor = screenWidth / 375; // Base width for scaling (iPhone SE ~375pt)

    // Define responsive constraints
    final double maxWidth = screenWidth.clamp(300.0, 600.0); // Limit width on very large screens
    final double horizontalPadding = (screenWidth - maxWidth) / 2; // Center content on large screens

    return CustomAppBarWithDrawer(
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Colors.white,
          size: 24 * scaleFactor,
        ),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      title: Text(
        'Назад', // "Back"
        style: TextStyle(
          color: Colors.white,
          fontSize: 18 * scaleFactor,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Scaffold(
        resizeToAvoidBottomInset: Platform.isAndroid ? true : false,
        backgroundColor: Colors.black,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding > 0 ? horizontalPadding : screenWidth * 0.05),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SizedBox(height: screenHeight * 0.03), // Slightly increased for better spacing
                            Text(
                              'Введите код станции',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: (24 * scaleFactor).clamp(20.0, 28.0), // Responsive font size
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: screenHeight * 0.015),
                            Text(
                              'Номер станции вы можете найти под QR-кодом.',
                              style: TextStyle(
                                color: ColorManager.greyone,
                                fontSize: (13 * scaleFactor).clamp(12.0, 16.0), // Responsive font size
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: screenHeight * 0.03),
                            SvgPicture.asset(
                              ImageAssets.powerLogo,
                              height: (screenHeight * 0.13).clamp(100.0, 150.0), // Responsive SVG height
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: screenHeight * 0.04),
                            Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(horizontal: (6 * scaleFactor).clamp(4.0, 8.0)),
                                      child: CodeTextFormFieldBox(
                                        controller: _controllers[index],
                                        focusNode: _focusNodes[index],
                                        inputFormatters: [], // Removed digitsOnly to allow alphabets
                                        onChanged: (value) {
                                          if (value.isNotEmpty && index < 4) {
                                            _focusNodes[index].unfocus();
                                            _focusNodes[index + 1].requestFocus();
                                          } else if (value.isEmpty && index > 0) {
                                            _focusNodes[index].unfocus();
                                            _focusNodes[index - 1].requestFocus();
                                          }
                                          setState(() {
                                            _showError = false;
                                          });
                                        },
                                        hasError: _showError,
                                        width: (48 * scaleFactor).clamp(40.0, 60.0), // Responsive box width
                                        height: (48 * scaleFactor).clamp(40.0, 60.0), // Responsive box height
                                      ),
                                    );
                                  }),
                                ),
                                if (_showError)
                                  Padding(
                                    padding: EdgeInsets.only(top: screenHeight * 0.015),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.error,
                                          color: Colors.red,
                                          size: (20 * scaleFactor).clamp(16.0, 24.0), // Responsive icon size
                                        ),
                                        SizedBox(width: (8 * scaleFactor).clamp(6.0, 10.0)),
                                        Text(
                                          'Неверный код станции',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: (14 * scaleFactor).clamp(12.0, 16.0), // Responsive font size
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: (screenHeight * 0.04).clamp(20.0, 40.0)), // Responsive padding
                          child: AppButton(
                            text: 'ВЗЯТЬ НАПЕРВЯЧКУ',
                            onTap: () {
                              setState(() {
                                _showError = !_validateFields();
                              });
                              if (!_showError) {
                                debugPrint('Rent Now button tapped');
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => HomeScreen(showBottomSheet: true),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}