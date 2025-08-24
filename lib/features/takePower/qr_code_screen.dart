import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/icon_box.dart';
import 'manual_code.dart';

class QrCodeScreen extends StatefulWidget {
  const QrCodeScreen({super.key});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> with SingleTickerProviderStateMixin {
  MobileScannerController controller = MobileScannerController();
  bool isFlashOn = false;
  bool _isQrCodeDetected = false;

  late AnimationController _animationController;
  late Animation<double> _barAnimation;
  bool _showBar = false;

  Color _frameColor = Colors.transparent;

  bool _showCheckmark = false;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animationController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        _animationController.forward();
      }
    });

    _barAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    controller.dispose();
    super.dispose();
  }

  void _toggleFlashlight() {
    setState(() {
      isFlashOn = !isFlashOn;
      controller.toggleTorch();
    });
  }

  void _startBarAnimation() {
    setState(() {
      _showBar = true;
    });
    _animationController.forward();

    Future.delayed(const Duration(seconds: 5), () {
      _animationController.stop();
      setState(() {
        _showBar = false;
        _showCheckmark = true;
        _isQrCodeDetected = false;
        _frameColor = Colors.yellow.withOpacity(0.5); // Subtle yellow for effect
        controller.stop();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    final double frameSize = screenWidth * 0.70;
    final double frameBorderWidth = screenWidth * 0.02;
    final double barHeight = frameSize * 0.02;
    final double barWidth = frameSize * 0.7;
    final double checkmarkSize = frameSize * 0.2;

    return CustomAppBarWithDrawer(
      appBarBackgroundColor: Color(0xFF121212),
      scaffoldBackgroundColor: Colors.transparent,
      leading: IconButton(
        icon: Icon(
          Icons.messenger_outlined,
          color: Colors.white,
          size: screenWidth * 0.06,
        ),
        onPressed: () {},
      ),
      title: Text(
        'Сканировать QR',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.055,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: screenWidth * 0.04),
          child: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.close,
              color: ColorManager.whiteone,
              size: screenWidth * 0.068,
            ),
          ),
        ),
      ],
      body: Stack(
        children: [
          // Full-screen camera feed
          Positioned.fill(
            child: MobileScanner(
              controller: controller,
              onDetect: (BarcodeCapture capture) {
                if (_isQrCodeDetected) return;
                controller.start();
                setState(() {
                  _isQrCodeDetected = true;
                  _showCheckmark = false;
                });
                final List<Barcode> barcodes = capture.barcodes;
                for (final barcode in barcodes) {
                  print("Scanned QR Code: ${barcode.rawValue}");
                  _startBarAnimation();
                }
              },
            ),
          ),
          // Blur effect outside the scanning area
          Positioned.fill(
            child: ClipPath(
              clipper: InvertedRectClipper(
                rect: Rect.fromLTWH(
                  (screenWidth - frameSize) / 2,
                  screenHeight * 0.06,
                  frameSize,
                  frameSize,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                ),
              ),
            ),
          ),
          // QR code scanning frame
          Positioned(
            top: screenHeight * 0.06,
            left: (screenWidth - frameSize) / 2,
            child: Stack(
              children: [
                Container(
                  width: frameSize,
                  height: frameSize,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _frameColor,
                      width: frameBorderWidth,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    // Subtle glow effect for "akri" or "lrisma"
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),
                // Removed black lines to make them transparent
                if (_showBar)
                  AnimatedBuilder(
                    animation: _barAnimation,
                    builder: (context, child) {
                      return Positioned(
                        top: _barAnimation.value * (frameSize - barHeight),
                        left: (frameSize - barWidth) / 2,
                        child: Container(
                          height: barHeight,
                          width: barWidth,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      );
                    },
                  ),
                if (_showCheckmark)
                  Positioned(
                    left: (frameSize - checkmarkSize) / 2,
                    top: (frameSize - checkmarkSize) / 2,
                    child: Icon(
                      CupertinoIcons.check_mark_circled,
                      color: ColorManager.semiPrimaryOne,
                      size: checkmarkSize,
                    ),
                  ),
              ],
            ),
          ),
          // Bottom panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: Color(0xCC212121),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.03,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    ImageAssets.powerLogo,
                    width: screenWidth * 0.3,
                    height: screenHeight * 0.1,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Отсканируйте QR-код на станции',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Обычно QR-код располагается на передней части станции.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: AppButton(
                          text: 'Ввести код станции вручную',
                          textColor: ColorManager.whiteone,
                          buttonColor: Color(0x14FFFFFF),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ManualCodeScreen())),
                          height: screenHeight * 0.07,
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        flex: 0,
                        child: IconBox(
                          icon: isFlashOn
                              ? Icons.flashlight_off
                              : Icons.flashlight_on,
                          backgroundColor: Color(0x14FFFFFF),
                          iconColor: Colors.white,
                          width: screenHeight * 0.07,
                          height: screenHeight * 0.07,
                          onTap: _toggleFlashlight,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.025),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom clipper to create a transparent hole for the scanning area
class InvertedRectClipper extends CustomClipper<Path> {
  final Rect rect;

  InvertedRectClipper({required this.rect});

  @override
  Path getClip(Size size) {
    return Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(12),
        ),
      )
      ..fillType = PathFillType.evenOdd;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
}