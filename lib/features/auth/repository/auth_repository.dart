import 'dart:convert';
import '../../../core/srevices/api_service.dart';
import '../../../models/number_code_model.dart';
import '../../../models/phone_number_model.dart';
import '../../../models/verification_code_model.dart';

class AuthRepository {
  final ApiService apiService;

  AuthRepository({required this.apiService});

  Future<PhoneNumberModel> fetchPhoneNumberData() async {
    try {
      final response = await apiService.fetchPhoneNumberData();
      if (response.statusCode == 200) {
        return PhoneNumberModel.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load phone number data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load phone number data: $e');
    }
  }

  Future<NumberCodeModel> sendPhoneNumberForCode({
    required String countryCode,
    required String phoneNumber,
    required String scene,
    required String abb,
    String? inviteCode,
  }) async {
    try {
      final response = await apiService.sendPhoneNumberForCode(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        scene: scene,
        abb: abb,
        inviteCode: inviteCode,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return NumberCodeModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to send phone number: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error sending phone number: $e');
    }
  }

  Future<NumberCodeModel> resendCode({
    required String countryCode,
    required String phoneNumber,
    required String scene,
    required String abb,
  }) async {
    try {
      final response = await apiService.resendCode(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        scene: scene,
        abb: abb,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return NumberCodeModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to resend code: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error resending code: $e');
    }
  }

  Future<VerificationCodeModel> verifyCode({
    required String countryCode,
    required String phoneNumber,
    required String msgCode,
  }) async {
    try {
      final response = await apiService.verifyCode(
        countryCode: countryCode,
        phoneNumber: phoneNumber,
        msgCode: msgCode,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return VerificationCodeModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to verify code: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error verifying code: $e');
    }
  }
}