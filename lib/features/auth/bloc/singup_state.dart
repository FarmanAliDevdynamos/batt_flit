import 'package:equatable/equatable.dart';
import '../../../models/number_code_model.dart';
import '../../../models/phone_number_model.dart';

// States
abstract class SignupState extends Equatable {
  const SignupState();

  @override
  List<Object?> get props => [];
}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {
  final bool isSendingPhoneNumber;

  const SignupLoading({required this.isSendingPhoneNumber});

  @override
  List<Object?> get props => [isSendingPhoneNumber];
}

class PhoneNumberDataLoaded extends SignupState {
  final PhoneNumberModel phoneNumberData;

  const PhoneNumberDataLoaded(this.phoneNumberData);

  @override
  List<Object?> get props => [phoneNumberData];
}

class PhoneNumberSentSuccess extends SignupState {
  final NumberCodeModel numberCode;

  const PhoneNumberSentSuccess(this.numberCode);

  @override
  List<Object?> get props => [numberCode];
}

class SignupError extends SignupState {
  final String message;

  const SignupError(this.message);

  @override
  List<Object?> get props => [message];
}