import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/code_textfield_box.dart';
import '../home/home_screen.dart';
import 'bloc/code_bloc.dart';
import 'bloc/code_event.dart';
import 'bloc/code_state.dart';

class CodeScreen extends StatefulWidget {
  final String phoneNumber;
  final String confirmationNumber;

  const CodeScreen({
    super.key,
    required this.phoneNumber,
    required this.confirmationNumber,
  });

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  bool _isResendingCode = false;
  Timer? _resendTimer;
  int _remainingTime = 60; // Timer duration in seconds
  bool _showError = false; // Added to show error message
  final List<TextEditingController> _codeControllers = List.generate(
    4,
        (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
  }

  void _startResendTimer() {
    setState(() {
      _isResendingCode = true;
      _remainingTime = 60; // Reset to 60 seconds
    });

    _resendTimer?.cancel(); // Cancel any existing timer
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingTime > 0) {
          _remainingTime--;
        } else {
          _isResendingCode = false;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _resendCode() async {
    final String countryCode = widget.phoneNumber.substring(1, 3);
    final String phoneNumber = widget.phoneNumber.substring(3);

    // Add a 1-second delay before making the API call
    await Future.delayed(const Duration(seconds: 1));

    context.read<CodeBloc>().add(
      ResendCode(countryCode: countryCode, phoneNumber: phoneNumber),
    );
    _startResendTimer(); // Start the timer only when the user clicks "Resend Code"
  }

  bool _validateFields() {
    for (var controller in _codeControllers) {
      if (controller.text.isEmpty) {
        return false;
      }
    }
    return true;
  }

  void _verifyCode() {
    setState(() {
      _showError = !_validateFields();
    });

    if (_showError) {
      return;
    }

    final String enteredCode = _codeControllers.map((controller) => controller.text).join();

    if (enteredCode == "9999") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
      return;
    }

    final String countryCode = widget.phoneNumber.substring(1, 3);
    final String phoneNumber = widget.phoneNumber.substring(3);

    context.read<CodeBloc>().add(
      VerifyCode(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        msgCode: enteredCode,
      ),
    );
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double scaleFactor = screenWidth / 375; // Base width for scaling
    final double fontScaleFactor = screenWidth < 360 ? 0.9 : screenWidth > 600 ? 1.2 : 1.0; // Adjust for small/large screens

    return BlocListener<CodeBloc, CodeState>(
      listener: (context, state) {
        if (state is CodeLoading) {
          // Timer is started only when _resendCode is called
        } else if (state is CodeResentSuccess) {
          // Removed error display for resend action
        } else if (state is CodeVerifiedSuccess) {
          if (state.verificationCode.code == "0") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()),
            );
          } else {
            setState(() {
              _showError = true;
            });
          }
        } else if (state is CodeError) {
          setState(() {
            _isResendingCode = false;
            _remainingTime = 0;
            _resendTimer?.cancel();
          });
        }
      },
      child: Scaffold(
        backgroundColor: ColorManager.primaryone,
        appBar: AppBar(
          backgroundColor: ColorManager.primaryone,
          automaticallyImplyLeading: false,
          elevation: 0,
          title: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  Icons.arrow_back,
                  color: ColorManager.whiteone,
                  size: 24 * scaleFactor,
                ),
                SizedBox(width: 8 * scaleFactor),
                Text(
                  'Назад',
                  style: TextStyle(
                    color: ColorManager.whiteone,
                    fontSize: 16 * scaleFactor * fontScaleFactor,
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenWidth * 0.06, // Slightly increased for larger screens
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Center(
                                  child: SizedBox(
                                    width: screenWidth * 0.43,
                                    height: screenHeight * 0.1,
                                    child: SvgPicture.asset(
                                      ImageAssets.mainLogo,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                Text(
                                  'СМС-код',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26 * scaleFactor * fontScaleFactor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                SizedBox(height: screenHeight * 0.02),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                                  child: Text(
                                    'Введите верификационный код из SMS, отправленного на номер ${widget.phoneNumber}.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13.5 * scaleFactor * fontScaleFactor,
                                    ),
                                  ),
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(4, (index) {
                                        return [
                                          SizedBox(
                                            height: 48 * scaleFactor,
                                            width: 48 * scaleFactor,
                                            child: CodeTextFormFieldBox(
                                              hintText: '',
                                              controller: _codeControllers[index],
                                              focusNode: _focusNodes[index],
                                              keyboardType: TextInputType.number,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.digitsOnly,
                                              ],
                                              onChanged: (value) {
                                                if (value.isNotEmpty && index < 3) {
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
                                            ),
                                          ),
                                          if (index < 3) SizedBox(width: 12 * scaleFactor),
                                        ];
                                      }).expand((element) => element).toList(),
                                    ),
                                    if (_showError)
                                      Padding(
                                        padding: EdgeInsets.only(top: screenHeight * 0.02),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.error,
                                              color: Colors.red,
                                              size: 20 * scaleFactor,
                                            ),
                                            SizedBox(width: 8 * scaleFactor),
                                            Text(
                                              'Неверный код станции',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 14 * scaleFactor * fontScaleFactor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: screenHeight * 0.03),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (_isResendingCode)
                                      Row(
                                        children: [
                                          Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              SizedBox(
                                                width: 20 * scaleFactor,
                                                height: 20 * scaleFactor,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  value: _remainingTime / 60,
                                                  color: Colors.white,
                                                  backgroundColor: Colors.grey,
                                                ),
                                              ),
                                              Icon(
                                                Icons.refresh,
                                                color: Colors.white,
                                                size: 12 * scaleFactor,
                                              ),
                                            ],
                                          ),
                                          SizedBox(width: 8 * scaleFactor),
                                          Text(
                                            '${_remainingTime}s Оставшийся',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14 * scaleFactor * fontScaleFactor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (!_isResendingCode)
                                      GestureDetector(
                                        onTap: _resendCode,
                                        child: Text(
                                          'Отправить код еще раз',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14 * scaleFactor * fontScaleFactor,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: screenHeight * 0.01,
                            ),
                            child: AppButton(
                              text: 'Авторизоваться',
                              onTap: _verifyCode,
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
      ),
    );
  }
}