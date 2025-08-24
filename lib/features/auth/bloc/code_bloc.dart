import 'package:flutter_bloc/flutter_bloc.dart';
import 'code_event.dart';
import 'code_state.dart';
import '../repository/auth_repository.dart';

class CodeBloc extends Bloc<CodeEvent, CodeState> {
  final AuthRepository authRepository;

  CodeBloc({required this.authRepository}) : super(CodeInitial()) {
    on<ResendCode>(_onResendCode);
    on<VerifyCode>(_onVerifyCode);
  }

  Future<void> _onResendCode(ResendCode event, Emitter<CodeState> emit) async {
    emit(const CodeLoading(isResending: true));
    try {
      final numberCode = await authRepository.resendCode(
        countryCode: event.countryCode,
        phoneNumber: event.phoneNumber,
        scene: '1',
        abb: 'gb',
      );
      emit(CodeResentSuccess(numberCode));
    } catch (e) {
      emit(CodeError(e.toString()));
    }
  }

  Future<void> _onVerifyCode(VerifyCode event, Emitter<CodeState> emit) async {
    emit(const CodeLoading());
    try {
      final verificationCode = await authRepository.verifyCode(
        countryCode: event.countryCode,
        phoneNumber: event.phoneNumber,
        msgCode: event.msgCode,
      );
      emit(CodeVerifiedSuccess(verificationCode));
    } catch (e) {
      emit(CodeError(e.toString()));
    }
  }
}