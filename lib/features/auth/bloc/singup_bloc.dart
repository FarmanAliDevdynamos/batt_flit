import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:untitled1/features/auth/bloc/singup_event.dart';
import 'package:untitled1/features/auth/bloc/singup_state.dart';
import '../repository/auth_repository.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final AuthRepository authRepository;

  SignupBloc({required this.authRepository}) : super(SignupInitial()) {
    on<FetchPhoneNumberData>(_onFetchPhoneNumberData);
    on<SendPhoneNumberForCode>(_onSendPhoneNumberForCode);
  }

  Future<void> _onFetchPhoneNumberData(FetchPhoneNumberData event, Emitter<SignupState> emit) async {
    emit(const SignupLoading(isSendingPhoneNumber: false)); // Loading for fetching phone number data
    try {
      final phoneNumberData = await authRepository.fetchPhoneNumberData();
      emit(PhoneNumberDataLoaded(phoneNumberData));
    } catch (e) {
      emit(SignupError(e.toString()));
    }
  }

  Future<void> _onSendPhoneNumberForCode(SendPhoneNumberForCode event, Emitter<SignupState> emit) async {
    emit(const SignupLoading(isSendingPhoneNumber: true)); // Loading for sending phone number
    try {
      final numberCode = await authRepository.sendPhoneNumberForCode(
        countryCode: event.countryCode,
        phoneNumber: event.phoneNumber,
        scene: '1',
        abb: 'gb',
        inviteCode: event.inviteCode,
      );
      emit(PhoneNumberSentSuccess(numberCode));
    } catch (e) {
      emit(SignupError(e.toString()));
    }
  }
}