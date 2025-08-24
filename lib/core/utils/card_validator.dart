import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum CardType { Visa, Mastercard, Unknown }

class CardValidator {
  static CardType getCardType(String cardNumber) {
    cardNumber = cardNumber.replaceAll(RegExp(r'\D'), ''); // Remove non-digits
    if (cardNumber.isEmpty) return CardType.Unknown;

    if (cardNumber.startsWith('4')) {
      return CardType.Visa;
    } else if (cardNumber.startsWith('51') ||
        cardNumber.startsWith('52') ||
        cardNumber.startsWith('53') ||
        cardNumber.startsWith('54') ||
        cardNumber.startsWith('55')) {
      return CardType.Mastercard;
    }
    return CardType.Unknown;
  }

  static IconData getCardIcon(CardType cardType) {
    switch (cardType) {
      case CardType.Visa:
        return FontAwesomeIcons.ccVisa;
      case CardType.Mastercard:
        return FontAwesomeIcons.ccMastercard;
      default:
        return CupertinoIcons.creditcard_fill;
    }
  }
}