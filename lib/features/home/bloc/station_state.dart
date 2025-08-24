import 'package:equatable/equatable.dart';
import '../../../models/near_station_model.dart';

abstract class StationState extends Equatable {
  const StationState();

  @override
  List<Object?> get props => [];
}

class StationInitial extends StationState {}

class StationLoading extends StationState {}

class StationLoaded extends StationState {
  final NearStationModel nearStationModel;

  const StationLoaded({required this.nearStationModel});

  @override
  List<Object?> get props => [nearStationModel];
}

class StationError extends StationState {
  final String message;

  const StationError({required this.message});

  @override
  List<Object?> get props => [message];
}