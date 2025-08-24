import 'package:equatable/equatable.dart';
import '../../../models/number_code_model.dart';
import '../../../models/verification_code_model.dart';

// States
abstract class CodeState extends Equatable {
  const CodeState();

  @override
  List<Object?> get props => [];
}

class CodeInitial extends CodeState {}

class CodeLoading extends CodeState {
  final bool isResending;

  const CodeLoading({this.isResending = false});

  @override
  List<Object?> get props => [isResending];
}

class CodeResentSuccess extends CodeState {
  final NumberCodeModel numberCode;

  const CodeResentSuccess(this.numberCode);

  @override
  List<Object?> get props => [numberCode];
}

class CodeVerifiedSuccess extends CodeState {
  final VerificationCodeModel verificationCode;

  const CodeVerifiedSuccess(this.verificationCode);

  @override
  List<Object?> get props => [verificationCode];
}

class CodeError extends CodeState {
  final String message;

  const CodeError(this.message);

  @override
  List<Object?> get props => [message];
}