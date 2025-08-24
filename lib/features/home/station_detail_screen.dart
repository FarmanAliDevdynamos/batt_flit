import 'dart:io';
import 'package:carousel_slider/carousel_slider.dart' as carousel_slider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:untitled1/features/support/support_screen.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/color_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/icon_box.dart';
import '../takePower/qr_code_screen.dart';

class StationDetailScreen extends StatefulWidget {
  final String name;
  final String address;
  final String time;
  final int availableBatteries;
  final int returnSlots;
  final int walkingMinutes;
  final String imageUrl;
  final String? wallpaper;
  final double? latitude;
  final double? longitude;

  const StationDetailScreen({
    super.key,
    required this.name,
    required this.address,
    required this.time,
    required this.availableBatteries,
    required this.returnSlots,
    required this.walkingMinutes,
    required this.imageUrl,
    this.wallpaper,
    this.latitude,
    this.longitude,
  });

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  int _currentImageIndex = 0;
  late List<String> _imagePaths;

  @override
  void initState() {
    super.initState();
    final String imageToUse = widget.wallpaper ?? widget.imageUrl;
    _imagePaths = [
      imageToUse,
      imageToUse,
      imageToUse,
      imageToUse,
    ];
  }

  bool _isNetworkUrl(String url) {
    return url.startsWith('http://') || url.startsWith('https://');
  }

  // Function to launch the native map app
  Future<void> _launchMap() async {
    final double lat = widget.latitude ?? 37.7749;
    final double lng = widget.longitude ?? -122.4194;
    final String label = Uri.encodeComponent(widget.name);

    if (Platform.isIOS) {
      // Native iOS map picker using maps:// scheme
      final String mapUrl = 'maps://?ll=$lat,$lng&q=$label';
      if (await canLaunchUrl(Uri.parse(mapUrl))) {
        await launchUrl(Uri.parse(mapUrl));
      }
    } else {
      // Android: Try multiple map URLs in order of preference
      final List<String> mapUrls = [
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng', // Google Maps
        'https://yandex.com/maps/?ll=$lng,$lat&z=17&pt=$lng,$lat', // Yandex Maps
      ];

      for (final url in mapUrls) {
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    final double lat = widget.latitude ?? 37.7749;
    final double lng = widget.longitude ?? -122.4194;

    double markerScale = 0.3 * (screenWidth / 375);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                carousel_slider.CarouselSlider(
                  options: carousel_slider.CarouselOptions(
                    height: screenHeight * 0.35,
                    viewportFraction: 1.0,
                    enlargeCenterPage: false,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                  ),
                  items: _imagePaths.map((imagePath) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: double.infinity,
                          color: Colors.black,
                          child: _isNetworkUrl(imagePath)
                              ? Image.network(
                            imagePath,
                            fit: BoxFit.cover,
                            height: screenHeight * 0.25,
                            width: double.infinity,
                          )
                              : Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                            height: screenHeight * 0.25,
                            width: double.infinity,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(
                      top: screenHeight * 0.0625,
                      left: screenWidth * 0.04,
                      right: screenWidth * 0.04,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: screenWidth * 0.1,
                          height: screenWidth * 0.1,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(screenWidth * 0.05),
                          ),
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.arrow_back,
                              color: Colors.black,
                              size: screenWidth * 0.06,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => SupportScreen()));
                          },
                          child: Container(
                            width: screenWidth * 0.1,
                            height: screenWidth * 0.1,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                              BorderRadius.circular(screenWidth * 0.05),
                            ),
                            child: Icon(
                              Icons.messenger_outlined,
                              color: Colors.black,
                              size: screenWidth * 0.06,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: screenHeight * 0.02,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      4,
                          (index) => Container(
                        width: screenWidth * 0.02,
                        height: screenWidth * 0.02,
                        margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.01),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentImageIndex == index
                              ? Colors.white
                              : Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsets.all(screenWidth * 0.04),
              color: Colors.black,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: screenHeight * 0.005), // Placeholder for original button position
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/images/Icon.svg', // Replace with your actual SVG file path
                                  width: screenWidth * 0.05, // Match the original icon size
                                  height: screenWidth * 0.05,
                                  color: Colors.yellow, // Match the original icon color
                                ),
                                SizedBox(width: screenHeight * 0.005),
                                Text(
                                  '${widget.walkingMinutes} мин. ${(widget.walkingMinutes * 80).round()} м',
                                  style: TextStyle(
                                    color: Color(0xFFFFF115),
                                    fontSize: screenWidth * 0.032,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: screenHeight * 0.005),
                            Text(
                              widget.name,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: screenWidth * 0.055,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.005),
                            Text(
                              widget.address,
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: screenWidth * 0.032,
                              ),
                            ),

                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconBox(
                                icon: Icons.arrow_upward,
                                backgroundColor: ColorManager.semiSecondaryOne,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Можно взять',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: screenWidth * 0.03,
                                    ),
                                  ),
                                  Text(
                                    '${widget.availableBatteries} шт.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: screenWidth * 0.04,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.01),
                          Row(
                            children: [
                              IconBox(
                                icon: Icons.arrow_downward,
                                backgroundColor: ColorManager.semiSecondaryOne,
                              ),
                              SizedBox(width: screenWidth * 0.02),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Можно сдать',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: screenWidth * 0.03,
                                    ),
                                  ),
                                  Text(
                                    '${widget.returnSlots} шт.',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: screenWidth * 0.04,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Divider(color: Colors.grey, height: 1),
                  SizedBox(height: screenHeight * 0.02),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Где найти стойку',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Стойка с павербанк находится на барной стойке.',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: screenWidth * 0.032,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Расположение',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: screenHeight * 0.18,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(screenWidth * 0.03),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(screenWidth * 0.03),
                              child: YandexMap(
                                nightModeEnabled: true,
                                onMapCreated: (YandexMapController controller) async {
                                  await controller.moveCamera(
                                    CameraUpdate.newCameraPosition(
                                      CameraPosition(
                                        target: Point(
                                          latitude: lat,
                                          longitude: lng,
                                        ),
                                        zoom: 17,
                                      ),
                                    ),
                                    animation: const MapAnimation(
                                        type: MapAnimationType.smooth, duration: 1.0),
                                  );
                                },
                                mapObjects: [
                                  PlacemarkMapObject(
                                    mapId: MapObjectId('station_${widget.name}'),
                                    point: Point(
                                      latitude: lat,
                                      longitude: lng,
                                    ),
                                    icon: PlacemarkIcon.single(
                                      PlacemarkIconStyle(
                                        image: BitmapDescriptor.fromAssetImage(
                                            'assets/images/maper.png'),
                                        scale: markerScale,
                                        anchor: const Offset(0.5, 1.0),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            top: 20,
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: _launchMap,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: screenWidth * 0.02,
                                      vertical: screenWidth * 0.01,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          'assets/images/pointer.svg', // Replace with your actual SVG file path
                                          width: screenWidth * 0.06, // Match the original icon size
                                          height: screenWidth * 0.06,
                                          color: Colors.black, // Match the original icon color
                                        ),
                                        SizedBox(width: screenHeight * 0.005),
                                        Text(
                                          'Построить маршрут',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontSize: screenWidth * 0.035,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Время работы',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Пн-Пт',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                                Text(
                                  widget.time,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Сб',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                                Text(
                                  '11:00 - 19:00',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Вс',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                                Text(
                                  'Не работает',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: screenWidth * 0.032,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Зарядка',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.04,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        '15 минут бесплатно -> после этого 100₽ в час ->\nпосле этого 200₽ в день -> после этого 200₽\nна следующий день',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: screenWidth * 0.032,
                          height: 1.5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  AppButton(
                    text: 'Взять павербанк',
                    prefixIcon: Icon(
                      Icons.document_scanner_outlined,
                      size: screenWidth * 0.05,
                    ),
                    height: screenHeight * 0.07,
                    width: double.infinity,
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => QrCodeScreen()));
                    },
                  ),
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}