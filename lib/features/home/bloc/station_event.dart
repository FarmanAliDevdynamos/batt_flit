import 'package:equatable/equatable.dart';

abstract class StationEvent extends Equatable {
  const StationEvent();

  @override
  List<Object?> get props => [];
}

class FetchStations extends StationEvent {
  final double latitude;
  final double longitude;
  final bool isOpenNow;
  final bool canReturnPowerBank;

  const FetchStations({
    required this.latitude,
    required this.longitude,
    this.isOpenNow = false,
    this.canReturnPowerBank = false,
  });

  @override
  List<Object?> get props => [latitude, longitude, isOpenNow, canReturnPowerBank];
}