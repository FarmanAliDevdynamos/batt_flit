import 'package:equatable/equatable.dart';

// Events
abstract class CodeEvent extends Equatable {
  const CodeEvent();

  @override
  List<Object?> get props => [];
}

class ResendCode extends CodeEvent {
  final String countryCode;
  final String phoneNumber;

  const ResendCode({
    required this.countryCode,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [countryCode, phoneNumber];
}

class VerifyCode extends CodeEvent {
  final String countryCode;
  final String phoneNumber;
  final String msgCode;

  const VerifyCode({
    required this.countryCode,
    required this.phoneNumber,
    required this.msgCode,
  });

  @override
  List<Object?> get props => [countryCode, phoneNumber, msgCode];
}