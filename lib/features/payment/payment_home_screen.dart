import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/constants/assets_manager.dart';
import '../../core/constants/color_manager.dart';
import '../../core/utils/card_validator.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_bottom_sheet.dart';
import '../../widgets/custom_payment_tile.dart';
import 'input_card_screen.dart';

class PaymentHomeScreen extends StatefulWidget {
  const PaymentHomeScreen({super.key});

  @override
  State<PaymentHomeScreen> createState() => _PaymentHomeScreenState();
}

class _PaymentHomeScreenState extends State<PaymentHomeScreen> {
  Map<String, dynamic>? savedCard;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Determine card details for the tile
    final cardTitle = savedCard != null
        ? '**** **** **** ${savedCard!['cardNumber']?.substring(savedCard!['cardNumber'].length - 4)}'
        : 'Карта';
    final cardType = savedCard != null
        ? (savedCard!['cardType'] == CardType.Visa.toString()
        ? CardType.Visa
        : savedCard!['cardType'] == CardType.Mastercard.toString()
        ? CardType.Mastercard
        : CardType.Unknown)
        : CardType.Unknown;
    final cardIcon = savedCard != null
        ? CardValidator.getCardIcon(cardType)
        : CupertinoIcons.creditcard_fill;

    return CustomAppBarWithDrawer(
      title: Text(
        'Способы оплаты',
        style: TextStyle(
          color: Colors.white,
          fontSize: screenWidth * 0.05,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: screenWidth * 0.04),
          child: GestureDetector(
            onTap: () {
              // Add edit functionality if needed
            },
            child: Text(
              'Правка',
              style: TextStyle(
                color: ColorManager.secondary,
                fontSize: screenWidth * 0.04,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth * 0.04,
          vertical: screenHeight * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Добавить способ оплаты',
              style: TextStyle(
                color: ColorManager.whiteone,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            savedCard != null
                ? Dismissible(
              key: Key(savedCard.hashCode.toString()),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(right: screenWidth * 0.04),
                child: Text(
                  'Удалить',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ),
              confirmDismiss: (direction) async {
                return await showCustomBottomSheet(
                  context: context,
                  title: 'Удалить карту?',
                  message: 'Вы уверены, что хотите удалить эту карту? Это действие невозможно отменить.',
                  warningImagePath: ImageAssets.alertLogo,
                  actions: [
                    CustomBottomSheetAction(
                      title: 'Отмена',
                      onTap: () {
                        Navigator.pop(context, false); // Cancel dismissal
                      },
                      textColor: Colors.white,
                      backgroundColor: const Color(0xFF2E2E2E),
                    ),
                    CustomBottomSheetAction(
                      title: 'Удалить карту',
                      onTap: () {
                        Navigator.pop(context, true); // Confirm dismissal
                      },
                      textColor: Colors.black,
                      backgroundColor: ColorManager.red,
                    ),
                  ],
                );
              },
              onDismissed: (direction) {
                setState(() {
                  savedCard = null; // Clear the saved card
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Карта удалена'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: CustomPaymentTile(
                title: cardTitle,
                showLeadingIcon: true,
                leadingIcon: Icon(
                  cardIcon,
                  color: Colors.white,
                ),
                trailingIcon: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey,
                  size: 16,
                ),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const InputCardScreen()),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    setState(() {
                      savedCard = result; // Save the most recent card
                    });
                  }
                },
              ),
            )
                : CustomPaymentTile(
              title: cardTitle,
              showLeadingIcon: true,
              leadingIcon: Icon(
                cardIcon,
                color: Colors.white,
              ),
              trailingIcon: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey,
                size: 16,
              ),
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const InputCardScreen()),
                );
                if (result != null && result is Map<String, dynamic>) {
                  setState(() {
                    savedCard = result; // Save the most recent card
                  });
                }
              },
            ),
            SizedBox(height: screenHeight * 0.02),
            Divider(
              color: ColorManager.greyone,
              thickness: 0.3,
              height: 1,
            ),
          ],
        ),
      ),
    );
  }
}