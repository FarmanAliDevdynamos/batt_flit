import 'package:equatable/equatable.dart';

// Events
abstract class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

class FetchPhoneNumberData extends SignupEvent {}

class SendPhoneNumberForCode extends SignupEvent {
  final String countryCode;
  final String phoneNumber;
  final String? inviteCode;

  const SendPhoneNumberForCode({
    required this.countryCode,
    required this.phoneNumber,
    this.inviteCode,
  });

  @override
  List<Object?> get props => [countryCode, phoneNumber, inviteCode];
}