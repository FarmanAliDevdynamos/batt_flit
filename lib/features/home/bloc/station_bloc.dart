import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/station_repository.dart';
import 'station_event.dart';
import 'station_state.dart';

class StationBloc extends Bloc<StationEvent, StationState> {
  final StationRepository stationRepository;

  StationBloc(this.stationRepository) : super(StationInitial()) {
    on<FetchStations>(_onFetchStations);
  }

  Future<void> _onFetchStations(FetchStations event, Emitter<StationState> emit) async {
    emit(StationLoading());
    try {
      final nearStationModel = await stationRepository.fetchNearStations(event.latitude, event.longitude);
      emit(StationLoaded(nearStationModel: nearStationModel));
    } catch (e) {
      emit(StationError(message: e.toString()));
    }
  }
}