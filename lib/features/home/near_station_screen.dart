import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/station_main_card.dart';
import 'bloc/station_bloc.dart';
import 'bloc/station_event.dart';
import 'bloc/station_state.dart';
import 'station_detail_screen.dart';
class NearStationScreen extends StatefulWidget {
  const NearStationScreen({super.key});

  @override
  State<NearStationScreen> createState() => _NearStationScreenState();
}

class _NearStationScreenState extends State<NearStationScreen> {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return BlocProvider.value(
      value: context.read<StationBloc>(),
      child: Builder(
        builder: (context) {
          // Dispatch event after context is ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<StationBloc>().add(const FetchStations(
              latitude: 37.7749,
              longitude: -122.4194,
            ));
          });

          return CustomAppBarWithDrawer(
            title: Text(
              'Ближайшие станции',
              style: TextStyle(
                color: Colors.white,
                fontSize: screenWidth * 0.05,
                fontWeight: FontWeight.w600,
              ),
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: screenWidth * 0.06,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: screenWidth * 0.04),
                child: Icon(
                  Icons.tune,
                  color: ColorManager.whiteone,
                  size: screenWidth * 0.06,
                ),
              ),
            ],
            body: Padding(
              padding: const EdgeInsets.all(8.0),
              child: BlocBuilder<StationBloc, StationState>(
                builder: (context, state) {
                  if (state is StationLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is StationError) {
                    return Center(child: Text('Error: ${state.message}'));
                  } else if (state is StationLoaded) {
                    final stations = state.nearStationModel.data ?? [];
                    if (stations.isEmpty) {
                      return const Center(child: Text('No stations found'));
                    }

                    List<Widget> stationWidgets = [];
                    for (int index = 0; index < stations.length; index++) {
                      final station = stations[index];
                      String imageUrl = station.logo != null &&
                          !station.logo!.startsWith('http')
                          ? 'https://battflit.com/${station.logo}'
                          : (station.logo ?? ImageAssets.mainLogo);
                      String? wallpaperUrl = station.wallpaper != null
                          ? 'https://battflit.com/${station.wallpaper}'
                          : station.wallpaper;
                      stationWidgets.add(
                        GestureDetector(
                          onTap: (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StationDetailScreen(
                                  name: station.branchName ?? 'Unknown Station',
                                  address: station.address ?? 'No address available',
                                  time: station.openTime ?? 'N/A',
                                  availableBatteries: station.rent ?? 0,
                                  returnSlots: station.recovery ?? 0,
                                  walkingMinutes: (station.distance != null)
                                      ? (station.distance! / 80).round()
                                      : 0,
                                  imageUrl: imageUrl,
                                  wallpaper: wallpaperUrl,
                                  latitude: station.lat ?? 37.7749,
                                  longitude: station.lng ?? -122.4194,
                                ),
                              ),
                            );
                          },
                          child: StationMainCard(
                            name: station.branchName ?? 'Unknown Station',
                            address: station.address ?? 'No address available',
                            time: station.openTime ?? 'N/A',
                            availableBatteries: station.rent ?? 0,
                            returnSlots: station.recovery ?? 0,
                            walkingMinutes: (station.distance != null)
                                ? (station.distance! / 80).round()
                                : 0,
                            imageUrl: imageUrl,
                            wallpaper: wallpaperUrl,
                            latitude: station.lat ?? 37.7749,
                            longitude: station.lng ?? -122.4194,
                            onMapTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => StationDetailScreen(
                                    name: station.branchName ?? 'Unknown Station',
                                    address: station.address ?? 'No address available',
                                    time: station.openTime ?? 'N/A',
                                    availableBatteries: station.rent ?? 0,
                                    returnSlots: station.recovery ?? 0,
                                    walkingMinutes: (station.distance != null)
                                        ? (station.distance! / 80).round()
                                        : 0,
                                    imageUrl: imageUrl,
                                    wallpaper: wallpaperUrl,
                                    latitude: station.lat ?? 37.7749,
                                    longitude: station.lng ?? -122.4194,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                      if (index < stations.length - 1) {
                        stationWidgets.add(
                          Padding(
                            padding: EdgeInsets.only(bottom: screenHeight * 0.02),
                            child: Divider(
                              color: ColorManager.greyone,
                              thickness: 1,
                              height: 6,
                              indent: screenWidth * 0.04,
                              endIndent: screenWidth * 0.04,
                            ),
                          ),
                        );
                      }
                    }
                    return ListView(
                      children: stationWidgets,
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          );
        },
      ),
    );
  }
}