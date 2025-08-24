import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/assets_manager.dart';
import '../../core/constants/color_manager.dart';
import '../../core/utils/card_validator.dart'; // Import the card validator
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_bottom_sheet.dart'; // Import the custom bottom sheet
import 'card_capture_screen.dart';

class InputCardScreen extends StatefulWidget {
  const InputCardScreen({super.key});

  @override
  State<InputCardScreen> createState() => _InputCardScreenState();
}

class _InputCardScreenState extends State<InputCardScreen> {
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  bool isDefaultPayment = true;

  // Format card number (e.g., "1234567812345678" → "1234 5678 1234 5678")
  String _formatCardNumber(String cardNumber) {
    cardNumber = cardNumber.replaceAll(RegExp(r'\D'), ''); // Remove non-digits
    if (cardNumber.length > 16) {
      cardNumber = cardNumber.substring(0, 16); // Max 16 digits
    }
    final buffer = StringBuffer();
    for (int i = 0; i < cardNumber.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cardNumber[i]);
    }
    return buffer.toString();
  }

  // Format expiry date to MM/YY (e.g., "1225" → "12/25")
  String _formatExpiryDate(String expiryDate) {
    expiryDate = expiryDate.replaceAll(RegExp(r'\D'), ''); // Remove non-digits
    if (expiryDate.length >= 4) {
      final month = expiryDate.substring(0, 2);
      final year = expiryDate.substring(2, 4);
      if (int.tryParse(month) != null && int.parse(month) >= 1 && int.parse(month) <= 12) {
        return '$month/$year';
      }
    } else if (expiryDate.length == 2) {
      return '$expiryDate/';
    }
    return expiryDate;
  }

  // Validate card details
  bool _validateCardDetails() {
    final cardNumber = cardNumberController.text.replaceAll(' ', '');
    final expiryDate = expiryDateController.text;
    final cvv = cvvController.text;
    final name = nameController.text;

    if (cardNumber.length < 16) {
      _showErrorBottomSheet('Недействительный номер карты. Должно быть 16 цифр.');
      return false;
    }
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiryDate)) {
      _showErrorBottomSheet('Недействительный срок действия. Используйте формат MM/YY.');
      return false;
    }
    if (cvv.length < 3 || cvv.length > 4) {
      _showErrorBottomSheet('Недействительный CVV. Должно быть 3 или 4 цифры.');
      return false;
    }
    if (name.isEmpty) {
      _showErrorBottomSheet('Имя владельца карты обязательно.');
      return false;
    }

    // Validate card type
    final cardType = CardValidator.getCardType(cardNumber);
    if (cardType == CardType.Unknown) {
      _showErrorBottomSheet('Неподдерживаемый тип карты. Поддерживаются только Visa и Mastercard.');
      return false;
    }

    return true;
  }

  void _showErrorBottomSheet(String message) {
    showCustomBottomSheet(
      context: context,
      title: 'Не удалось проверить карту',
      message: 'Проверьте данные карты и повторите попытку.',
      warningImagePath: ImageAssets.cardLogo,
      actions: [
        CustomBottomSheetAction(
          title: 'Отмена',
          onTap: () {
            Navigator.pop(context);
          },
          textColor: Colors.white,
          backgroundColor: const Color(0xFF2E2E2E),
        ),
        CustomBottomSheetAction(
          title: 'Попробовать снова',
          onTap: () {
            Navigator.pop(context);
          },
          iconColor: const Color(0xFFFFF155),
          icon: CupertinoIcons.refresh_bold,
          iconSize: 24,
          textColor: const Color(0xFFFFF155),
          backgroundColor: const Color(0x33FFF155),
        ),
      ],
    );
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    expiryDateController.dispose();
    cvvController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return CustomAppBarWithDrawer(
      leading: Icon(
        Icons.arrow_back,
        color: ColorManager.whiteone,
        size: screenWidth * 0.06,
      ),
      onLeadingPressed: () {
        Navigator.pop(context);
      },
      title: Text(
        'Добавить карту',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Информация о карте',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    CustomTextFormField(
                      hintText: 'Номер карты',
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      maxLength: 19, // 16 digits + 3 spaces
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(16),
                        CardNumberInputFormatter(),
                      ],
                      suffixIcon: CupertinoIcons.qrcode_viewfinder,
                      suffixIconColor: Colors.grey,
                      onSuffixIconPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CardCaptureScreen()),
                        );

                        if (result != null && result is Map<String, String>) {
                          setState(() {
                            final cardNumber = result['cardNumber']?.trim() ?? '';
                            final expiryDate = result['expiryDate']?.trim() ?? '';
                            final name = result['cardHolderName']?.trim() ?? '';

                            cardNumberController.text = cardNumber.isNotEmpty ? _formatCardNumber(cardNumber) : '';
                            expiryDateController.text = expiryDate.isNotEmpty ? _formatExpiryDate(expiryDate) : '';
                            nameController.text = name;
                          });

                          showCustomBottomSheet(
                            context: context,
                            title: 'Успех',
                            message: 'Карта успешно отсканирована',
                            warningImagePath: 'assets/images/alert_logo.svg', // Replace with your actual asset path
                            actions: [
                              CustomBottomSheetAction(
                                title: 'ОК',
                                onTap: () {
                                  Navigator.pop(context, false);
                                },
                                textColor: Colors.white,
                                backgroundColor: const Color(0xFF2E2E2E),
                              ),
                            ],
                          );
                        }
                      },
                      isPassword: false,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            hintText: 'Срок действия',
                            controller: expiryDateController,
                            keyboardType: TextInputType.datetime,
                            maxLength: 5, // MM/YY
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                              ExpiryDateInputFormatter(),
                            ],
                            isPassword: false,
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.02),
                        Expanded(
                          child: CustomTextFormField(
                            hintText: 'CVV/CVC-код',
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    CustomTextFormField(
                      hintText: 'Имя на карте',
                      controller: nameController,
                      keyboardType: TextInputType.text,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                      ],
                      isPassword: false,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      children: [
                        Icon(
                          Icons.info,
                          color: ColorManager.greyone,
                          size: screenWidth * 0.04,
                        ),
                        SizedBox(width: screenWidth * 0.0075),
                        Text(
                          'Мы не рассылаем спам! Только четкие и новые',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: screenWidth * 0.03,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      children: [
                        Checkbox(
                          value: isDefaultPayment,
                          onChanged: (value) {
                            setState(() {
                              isDefaultPayment = value ?? false;
                            });
                          },
                          activeColor: ColorManager.secondary,
                          checkColor: Colors.black,
                        ),
                        Expanded(
                          child: Text(
                            'Сохранить как способ оплаты по умолчанию',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: screenWidth * 0.035,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppButton(
              text: 'Подолжить',
              onTap: () {
                if (_validateCardDetails()) {
                  final cardNumber = cardNumberController.text.replaceAll(' ', '');
                  final cardType = CardValidator.getCardType(cardNumber);
                  // Return card details to the previous screen
                  Navigator.pop(context, {
                    'cardNumber': cardNumber,
                    'expiryDate': expiryDateController.text,
                    'cvv': cvvController.text,
                    'name': nameController.text,
                    'isDefault': isDefaultPayment,
                    'cardType': cardType.toString(), // Store card type
                  });
                }
              },
              prefixIcon: Icon(
                Icons.lock,
                color: Colors.black,
                size: screenWidth * 0.05,
              ),
              buttonColor: ColorManager.secondary,
              textColor: Colors.black,
              height: screenHeight * 0.07,
            ),
            SizedBox(height: screenHeight * 0.02),
            Center(
              child: Text(
                'Мы снимем с карты 100р, которые вернутся в виде баллов.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: screenWidth * 0.035,
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
          ],
        ),
      ),
    );
  }
}

class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String newText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (newText.length > 16) {
      newText = newText.substring(0, 16);
    }
    final buffer = StringBuffer();
    for (int i = 0; i < newText.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(newText[i]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String newText = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (newText.length > 4) {
      newText = newText.substring(0, 4);
    }
    final buffer = StringBuffer();
    for (int i = 0; i < newText.length; i++) {
      if (i == 2) {
        buffer.write('/');
      }
      buffer.write(newText[i]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}