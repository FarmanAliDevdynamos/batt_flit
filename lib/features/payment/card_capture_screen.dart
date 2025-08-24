import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:credit_card_scanner/credit_card_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/color_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/icon_box.dart';
import 'dart:async';

class CardCaptureScreen extends StatefulWidget {
  const CardCaptureScreen({super.key});

  @override
  State<CardCaptureScreen> createState() => _CardCaptureScreenState();
}

class _CardCaptureScreenState extends State<CardCaptureScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool isFlashOn = false;
  bool isProcessing = false;
  bool isCameraInitializing = true; // Track camera initialization
  int maxRetries = 2; // Retry scan up to 2 times
  int currentRetry = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    print('DEBUG: Starting camera initialization');
    try {
      print('DEBUG: Fetching available cameras');
      _cameras = await availableCameras();
      print('DEBUG: Available cameras: ${_cameras?.length ?? 0}');

      print('DEBUG: Initializing camera controller');
      _cameraController = CameraController(
        _cameras![0], // Rear camera
        ResolutionPreset.high, // Higher resolution for better scanning
        enableAudio: false,
      );

      print('DEBUG: Calling camera initialize');
      await _cameraController!.initialize();
      print('DEBUG: Camera initialized successfully');

      await _cameraController!.setFocusMode(FocusMode.auto);
      print('DEBUG: Focus mode set to auto');
      await _cameraController!.setFlashMode(FlashMode.off);
      print('DEBUG: Flash mode set to off');

      if (mounted) {
        setState(() {
          isCameraInitializing = false; // Camera is ready
        });
      }
    } catch (e, stackTrace) {
      print('DEBUG: Camera initialization error: $e');
      print('DEBUG: Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          isCameraInitializing = false; // Stop loading even if there's an error
        });
      }
    }
  }


  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  void _toggleFlashlight() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      setState(() {
        isFlashOn = !isFlashOn;
        _cameraController!.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
      });
      print('DEBUG: Flashlight ${isFlashOn ? 'on' : 'off'}');
    } catch (e) {
      print('DEBUG: Flashlight error: $e');
      setState(() {
        isFlashOn = false;
        _cameraController!.setFlashMode(FlashMode.off);
      });
    }
  }

  Future<void> _captureAndProcessImage() async {
    if (isProcessing) {
      return;
    }

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    setState(() {
      isProcessing = true;
    });

    try {
      const scanOptions = CardScanOptions(
        scanCardHolderName: false, // Disable to reduce processing time
        scanExpiryDate: true,
        enableDebugLogs: true,
        validCardsToScanBeforeFinishingScan: 1,
        possibleCardHolderNamePositions: [],
      );

      print('DEBUG: Starting card scan (Attempt ${currentRetry + 1}/$maxRetries) with options: $scanOptions');
      final CardDetails? cardDetails = await CardScanner.scanCard(
        scanOptions: scanOptions,
      ).timeout(
        const Duration(seconds: 10), // Increased to 10 seconds
        onTimeout: () {
          throw Exception('Card scanning timed out');
        },
      );
      print('DEBUG: Scan result: $cardDetails');

      if (!mounted) return;

      if (cardDetails != null) {
        final result = {
          'cardNumber': cardDetails.cardNumber ?? '',
          'expiryDate': cardDetails.expiryDate ?? '',
          'cardHolderName': cardDetails.cardHolderName ?? '',
        };
        print('DEBUG: Scanned card details: $result');
        Navigator.pop(context, result); // Return result to InputCardScreen
      } else {
      }
    } catch (e, stackTrace) {
      print('DEBUG: Card scanning error: $e');
      print('DEBUG: Stack trace: $stackTrace');

      if (currentRetry < maxRetries - 1 && e.toString().contains('timed out')) {
        currentRetry++;
        print('DEBUG: Retrying scan (Attempt ${currentRetry + 1}/$maxRetries)');
        setState(() {
          isProcessing = false;
        });
        _captureAndProcessImage(); // Retry scan
      } else {
        String errorMessage = 'Scanning error: $e';
        if (e.toString().contains('permission')) {
          errorMessage = 'Camera access denied. Please enable camera in settings.';
        }
      }
    } finally {
      if (mounted && currentRetry >= maxRetries - 1) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    final double frameWidth = screenWidth * 0.85;
    final double cardAspectRatio = 3.37 / 2.125;
    final double frameHeight = frameWidth / cardAspectRatio;

    final double previewWidth = 560;
    final double previewHeight = 920;

    final double frameBorderWidth = screenWidth * 0.015;
    final double lineThickness = frameHeight * 0.029;
    final double lineLength = frameWidth * 0.3;

    if (isCameraInitializing) {
      return Scaffold(
        backgroundColor: ColorManager.semiSecondaryOne, // Match app theme
        body: Center(
          child: CircularProgressIndicator(
            color: ColorManager.whiteone,
          ),
        ),
      );
    }

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Scaffold(
        backgroundColor: ColorManager.semiSecondaryOne, // Match app theme
        body: Center(
          child: CircularProgressIndicator(
            color: ColorManager.whiteone,
          ),
        ),
      );
    }

    return CustomAppBarWithDrawer(
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: Colors.white,
          size: screenWidth * 0.06,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Сканируйте свою карту',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: screenHeight * 0.20,
            left: (screenWidth - frameWidth) / 2,
            child: Stack(
              children: [
                Container(
                  width: frameWidth,
                  height: frameHeight,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white,
                      width: frameBorderWidth,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: previewWidth,
                        height: previewHeight,
                        child: CameraPreview(_cameraController!),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: (frameWidth - lineLength) / 2,
                  child: Container(
                    width: lineLength,
                    height: lineThickness,
                    color: Colors.black,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: (frameWidth - lineLength) / 2,
                  child: Container(
                    width: lineLength,
                    height: lineThickness,
                    color: Colors.black,
                  ),
                ),
                Positioned(
                  left: 0,
                  top: (frameHeight - lineLength) / 2,
                  child: Container(
                    width: lineThickness,
                    height: lineLength,
                    color: Colors.black,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: (frameHeight - lineLength) / 2,
                  child: Container(
                    width: lineThickness,
                    height: lineLength,
                    color: Colors.black,
                  ),
                ),
                if (isProcessing)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
                color: ColorManager.semiSecondaryOne,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.03,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Поместите свою карту в рамку',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Ввести код карты вручную',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        flex: 4,
                        child: AppButton(
                          text: isProcessing ? 'Сканирование...' : 'Сканировать карту',
                          textColor: ColorManager.whiteone,
                          buttonColor: isProcessing ? ColorManager.greyone.withOpacity(0.5) : ColorManager.greyone,
                          onTap: isProcessing ? () {} : () => _captureAndProcessImage(), // Use empty function when processing
                        ),
                      ),
                      SizedBox(width: screenWidth * 0.03),
                      Expanded(
                        flex: 0,
                        child: IconBox(
                          icon: isFlashOn ? Icons.flashlight_off : Icons.flashlight_on,
                          backgroundColor: ColorManager.greyone,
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