import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final String baseUrl = dotenv.env['BASE_URL'] ?? 'https://battflit.com';

  Future<http.Response> fetchNearStations(double lat, double lng) async {
    final httpClient = HttpClient()
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    final client = IOClient(httpClient);

    try {
      final url = Uri.parse('$baseUrl/api/branch?lat=$lat&lng=$lng');
      final response = await client.get(url);
      return response;
    } catch (e) {
      throw Exception('Failed to fetch near stations: $e');
    } finally {
      client.close();
    }
  }

  Future<http.Response> fetchPhoneNumberData() async {
    final url = Uri.parse('$baseUrl/api/login/country');
    try {
      final response = await http.get(url);
      return response;
    } catch (e) {
      throw Exception('Failed to fetch phone number data: $e');
    }
  }

  Future<http.Response> sendPhoneNumberForCode({
    required String countryCode,
    required String phoneNumber,
    required String scene,
    required String abb,
    String? inviteCode,
  }) async {
    final String code = countryCode.replaceAll('+', '');
    final String url = '$baseUrl/api/login/code?'
        'code=$code&phone=$phoneNumber&scene=$scene&abb=$abb${inviteCode != null ? '&inviteCode=$inviteCode' : ''}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'abb': abb},
      );
      print('Phone Call API URL: $url');
      print('Phone Call API Status: ${response.statusCode}');
      print('Phone Call API Response: ${response.body}');
      return response;
    } catch (e) {
      throw Exception('Error sending phone number: $e');
    }
  }

  Future<http.Response> resendCode({
    required String countryCode,
    required String phoneNumber,
    required String scene,
    required String abb,
  }) async {
    final String url = '$baseUrl/api/login/code?code=$countryCode&phone=$phoneNumber&scene=$scene&abb=$abb';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'abb': abb},
      );
      print('Resend Call API URL: $url');
      print('Resend Call API Status: ${response.statusCode}');
      print('Resend Call API Response: ${response.body}');
      return response;
    } catch (e) {
      throw Exception('Error resending code: $e');
    }
  }

  Future<http.Response> verifyCode({
    required String countryCode,
    required String phoneNumber,
    required String msgCode,
  }) async {
    final String url = '$baseUrl/api/login/verification-code?'
        'code=$countryCode&phone=$phoneNumber&msgCode=$msgCode';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'abb': 'gb'},
      );
      print('Verify Code API URL: $url');
      print('Verify Code API Status: ${response.statusCode}');
      print('Verify Code API Response: ${response.body}');
      return response;
    } catch (e) {
      throw Exception('Error verifying code: $e');
    }
  }
}