import 'dart:convert';
import '../../../core/srevices/api_service.dart';
import '../../../models/near_station_model.dart';

class StationRepository {
  final ApiService apiService;

  StationRepository(this.apiService);

  Future<NearStationModel> fetchNearStations(double lat, double lng) async {
    final response = await apiService.fetchNearStations(lat, lng);
    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      print('API Response: $jsonData');
      return NearStationModel.fromJson(jsonData);
    } else {
      throw Exception('Failed to load stations: ${response.statusCode}');
    }
  }
}