import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:untitled1/features/home/success_power.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/color_manager.dart';
import '../../core/constants/assets_manager.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_payment_tile.dart';
import '../../widgets/station_card.dart';
import '../payment/input_card_screen.dart';
import '../takePower/qr_code_screen.dart';
import 'bloc/station_bloc.dart';
import 'bloc/station_event.dart';
import 'bloc/station_state.dart';
import 'near_station_screen.dart';
import 'station_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool showBottomSheet;
  final bool showTopContainer;

  const HomeScreen({
    super.key,
    this.showBottomSheet = false,
    this.showTopContainer = false, // Default to false
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isOpenNow = true;
  bool _canReturnPowerBank = false;
  Position? _currentPosition;
  final GlobalKey<MapWidgetState> _mapWidgetKey = GlobalKey<MapWidgetState>();
  bool _isLocationFetched = false;

  @override
  void initState() {
    super.initState();
    _initializeWithCachedLocation();
    _getCurrentLocation();
    if (widget.showBottomSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showConfirmationBottomSheet(context);
      });
    }
  }

  Future<void> _initializeWithCachedLocation() async {
    try {
      Position? cachedPosition = await Geolocator.getLastKnownPosition();
      if (cachedPosition != null) {
        setState(() {
          _currentPosition = cachedPosition;
          _isLocationFetched = true;
        });
        context.read<StationBloc>().add(
          FetchStations(
            latitude: cachedPosition.latitude,
            longitude: cachedPosition.longitude,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting cached location: $e')),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLocationFetched = true;
        });
        context.read<StationBloc>().add(
          FetchStations(
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        );
        _mapWidgetKey.currentState?.updateMap();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLocationFetched = true;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error getting location: $e')));
      }
    }
  }

  void _refreshStations() {
    if (_currentPosition != null) {
      context.read<StationBloc>().add(
        FetchStations(
          latitude: _currentPosition!.latitude,
          longitude: _currentPosition!.longitude,
        ),
      );
      _mapWidgetKey.currentState?.updateMap();
    }
  }

  void _recenterMapToCurrentLocation() {
    if (_currentPosition != null) {
      _mapWidgetKey.currentState?.updateMap();
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: screenHeight * 0.35,
              decoration: BoxDecoration(
                color: ColorManager.semiSecondaryOne,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(screenWidth * 0.05),
                  topRight: Radius.circular(screenWidth * 0.05),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: screenHeight * 0.005,
                        width: screenWidth * 0.1,
                        margin: EdgeInsets.symmetric(
                          vertical: screenHeight * 0.0125,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[600],
                          borderRadius: BorderRadius.circular(
                            screenWidth * 0.005,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: screenHeight * 0.02,
                      ),
                      child: Text(
                        'ФИЛЬТРЫ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: screenWidth * 0.05,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Работают прямо сейчас',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.04,
                          ),
                        ),
                        Checkbox(
                          value: _isOpenNow,
                          onChanged: (bool? value) {
                            setModalState(() {
                              _isOpenNow = value ?? false;
                            });
                            setState(() {});
                          },
                          activeColor: ColorManager.secondary,
                          checkColor: Colors.black,
                          side: const BorderSide(color: Colors.white),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Можно вернуть павербанк',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth * 0.04,
                          ),
                        ),
                        Checkbox(
                          value: _canReturnPowerBank,
                          onChanged: (bool? value) {
                            setModalState(() {
                              _canReturnPowerBank = value ?? false;
                            });
                            setState(() {});
                          },
                          activeColor: ColorManager.secondary,
                          checkColor: Colors.black,
                          side: const BorderSide(color: Colors.white),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          flex: 3,
                          child: SizedBox(
                            height: screenHeight * 0.07,
                            child: AppButton(
                              text: 'Обновить',
                              textColor: Colors.white,
                              buttonColor: const Color(0x33FFFFFF),
                              fontSize: screenWidth * 0.04,
                              onTap: () {
                                Navigator.pop(context);
                                _refreshStations();
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: screenWidth * 0.022),
                        Expanded(
                          flex: 6,
                          child: SizedBox(
                            height: screenHeight * 0.07,
                            child: AppButton(
                              text: 'ПРИМЕНИТЬ ФИЛЬТРЫ',
                              textColor: ColorManager.secondary,
                              buttonColor: const Color(0x3359B896),
                              fontSize: screenWidth * 0.035,
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.025),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showConfirmationBottomSheet(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double scaleFactor = screenWidth / 375;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorManager.semiSecondaryOne,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20 * scaleFactor),
        ),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: screenWidth * 0.1,
                  margin: EdgeInsets.symmetric(vertical: screenHeight * 0.0125),
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Ваш наёмный хуйдет',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                'Проверьте всё еще раз и возьмите его со станции.',
                style: TextStyle(
                  color: ColorManager.greyone,
                  fontSize: 14 * scaleFactor,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Divider(color: ColorManager.greyone, thickness: 0.3, height: 1),
              SizedBox(height: screenHeight * 0.03),
              Row(
                children: [
                  Icon(CupertinoIcons.qrcode, size: 40, color: Colors.white),
                  SizedBox(width: screenHeight * 0.005),
                  Text(
                    '204-333',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24 * scaleFactor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                '1058 Южный бульвар Брук, Нью-Йорк 10459',
                style: TextStyle(
                  color: ColorManager.greyone,
                  fontSize: 14 * scaleFactor,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Divider(color: ColorManager.greyone, thickness: 0.3, height: 1),
              SizedBox(height: screenHeight * 0.03),
              Text(
                'Цены',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Text(
                '15 минут бесплатно -> после этого 100р в час -> после этого 200р в день -> после этого 200р на следующий день',
                style: TextStyle(
                  color: ColorManager.greyone,
                  fontSize: 14 * scaleFactor,
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Divider(color: ColorManager.greyone, thickness: 0.3, height: 1),
              SizedBox(height: screenHeight * 0.03),
              Text(
                'Способ оплаты',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              CustomPaymentTile(
                title: 'Mastercard',
                showLeadingIcon: true,
                leadingIcon: Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/1200px-Mastercard-logo.svg.png',
                  width: 40 * scaleFactor,
                  height: 30 * scaleFactor,
                ),
                trailingIcon: Icon(
                  Icons.arrow_forward_ios,
                  color: ColorManager.secondary,
                  size: 19,
                ),
                trailingText: 'Изменить', // Add the trailing text
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const InputCardScreen(),
                    ),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    // Handle the new card selection if needed
                  }
                },
              ),
              SizedBox(height: screenHeight * 0.03),
              Container(
                padding: EdgeInsets.all(10 * scaleFactor),
                decoration: BoxDecoration(
                  color: Color(0x33FFF155),
                  borderRadius: BorderRadius.circular(10 * scaleFactor),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Icon(
                          Icons.info,
                          color: Colors.yellow,
                          size: 20 * scaleFactor,
                        ),
                        SizedBox(height: 80),
                      ],
                    ),
                    SizedBox(width: 10 * scaleFactor),
                    Expanded(
                      child: Text(
                        'Уважаемый клиент, в этом месте требуется депозит в размере 2000р (он будет списан с вашей карты и возвращён, если вы не превысите лимит в 15 дней).',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14 * scaleFactor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      text: 'Поддержка',
                      buttonColor: const Color(0x14FFFFFF),
                      textColor: Colors.white,
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  SizedBox(width: 10 * scaleFactor),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      text: 'Взять наперяхку',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SuccessPower(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        );
      },
    );
  }

  void _showPowerBankBottomSheet(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double scaleFactor = screenWidth / 375;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorManager.semiSecondaryOne,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20 * scaleFactor)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: screenWidth * 0.1,
                  margin: EdgeInsets.symmetric(vertical: screenHeight * 0.0125),
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.01),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Вы взяли павербанк',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26 * scaleFactor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Не забудьте вернуть павербанк на любую удобную станцию.',
                    style: TextStyle(
                      color: ColorManager.greyone,
                      fontSize: 14 * scaleFactor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),
              Divider(color: ColorManager.greyone, thickness: 0.3, height: 1),
              SizedBox(height: screenHeight * 0.03),
              Text(
                'Информация об аренде',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Время',
                        style: TextStyle(
                          color: ColorManager.greyone,
                          fontSize: 14 * scaleFactor,
                        ),
                      ),
                      Text(
                        '0:30:15',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24 * scaleFactor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        'Время',
                        style: TextStyle(
                          color: ColorManager.greyone,
                          fontSize: 14 * scaleFactor,
                        ),
                      ),
                      Text(
                        '200 Р',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24 * scaleFactor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),
              Container(
                padding: EdgeInsets.all(10 * scaleFactor),
                decoration: BoxDecoration(
                  color: Color(0x33FF453A),
                  borderRadius: BorderRadius.circular(16 * scaleFactor),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Icon(
                          Icons.info,
                          color: Colors.red,
                          size: 20 * scaleFactor,
                        ),
                        SizedBox(height: 25 * scaleFactor),
                      ],
                    ),
                    SizedBox(width: 10 * scaleFactor),
                    Expanded(
                      child: Text(
                        'Вы уже давно пользуетесь павербанком. Если вы не вернете его до истечения таймера, мы не вернем залог за устройство.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12 * scaleFactor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),
              Divider(color: ColorManager.greyone, thickness: 0.3, height: 1),
              SizedBox(height: screenHeight * 0.02),
              Text(
                'Способ оплаты',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20 * scaleFactor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: screenHeight * 0.02),
              CustomPaymentTile(
                title: 'Mastercard',
                showLeadingIcon: true,
                leadingIcon: Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/1200px-Mastercard-logo.svg.png',
                  width: 30 * scaleFactor,
                  height: 30 * scaleFactor,
                ),
                trailingIcon: Icon(
                  Icons.arrow_forward_ios,
                  color: ColorManager.secondary,
                  size: 19,
                ),
                trailingText: 'Изменить',
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const InputCardScreen()),
                  );
                  if (result != null && result is Map<String, dynamic>) {
                    // Handle the new card selection if needed
                  }
                },
              ),
              SizedBox(height: screenHeight * 0.03),
              AppButton(
                text: 'Вернуть павербанк',
                onTap: () {
                  Navigator.pop(context);
                  // Add logic to handle returning the power bank if needed
                },
                buttonColor: Color(0x3359B896),
                textColor: ColorManager.secondary,
                prefixIcon: Icon(Icons.messenger_outlined,color: ColorManager.secondary,),
              ),
              SizedBox(height: screenHeight * 0.03),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double scaleFactor = screenWidth / 375;

    const titleStyle = TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );
    final secondaryStyle = TextStyle(
      color: ColorManager.secondary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    );

    return CustomAppBarWithDrawer(
      title: SvgPicture.asset(
        ImageAssets.mainLogo,
        height: screenHeight * 0.025,
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: screenWidth * 0.04),
          child: InkWell(
            onTap: () {
              _showFilterBottomSheet(context);
            },
            child: Icon(
              Icons.tune,
              color: ColorManager.whiteone,
              size: screenWidth * 0.06,
            ),
          ),
        ),
      ],
      body: Stack(
        children: [
          _isLocationFetched
              ? MapWidget(
            key: _mapWidgetKey,
            currentPosition: _currentPosition,
            isOpenNow: _isOpenNow,
            canReturnPowerBank: _canReturnPowerBank,
          )
              : Container(color: Colors.black),
          // Conditionally show the container below the app bar
          if (widget.showTopContainer)
            Positioned(
              left: screenWidth * 0,
              right: screenWidth * 0,
              child: GestureDetector(
                onTap: () {
                  _showPowerBankBottomSheet(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorManager.primaryone,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(12 * scaleFactor),
                      bottomRight: Radius.circular(12 * scaleFactor),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Left Section (Time and Price)
                      Container(
                        width: 100 * scaleFactor, // Adjust width as needed
                        padding: EdgeInsets.symmetric(
                          vertical: 10 * scaleFactor,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0x33FFF155),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(12 * scaleFactor),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: 17 * scaleFactor,
                            top: 5.5 * scaleFactor,
                            bottom: 5.5 * scaleFactor,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '00:30:15',
                                style: TextStyle(
                                  color: Colors.yellow,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5 * scaleFactor,
                                ),
                              ),
                              SizedBox(height: 4 * scaleFactor),
                              Text(
                                '190₽',
                                style: TextStyle(
                                  color: Colors.yellow,
                                  fontSize: 13 * scaleFactor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Right Section (Message and Icon)
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.all(15 * scaleFactor),
                          decoration: BoxDecoration(
                            color: Colors.yellow, // Yellow
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(12 * scaleFactor),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Вы взяли павербанк',
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 17 * scaleFactor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 0.2 * scaleFactor),
                                    Text(
                                      'Не забудьте вернуть его.',
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 13 * scaleFactor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Add the my.png image overlay
          Positioned(
            bottom: screenHeight * 0.48, // Above the DraggableScrollableSheet
            right: screenWidth * 0.06, // Margin from the right edge
            child: GestureDetector(
              onTap: _recenterMapToCurrentLocation,
              child: Image.asset(
                'assets/images/my.png',
                width: screenWidth * 0.12, // 10% of screen width (~40px on most devices)
                height: screenWidth * 0.12,
                fit: BoxFit.contain,
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.28,
            minChildSize: 0.28,
            maxChildSize: 0.49,
            builder: (context, scrollController) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    Colors.transparent,
                    ColorManager.semiSecondaryOne,
                    ColorManager.semiSecondaryOne,
                    ColorManager.semiSecondaryOne,
                    ColorManager.semiSecondaryOne,
                  ],
                ),
              ),
              child: ListView(
                controller: scrollController,
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * 0.06,
                      vertical: MediaQuery.of(context).size.height * 0.015,
                    ),
                    child: AppButton(
                      text: 'Взять павербанк',
                      fontSize: MediaQuery.of(context).size.width * 0.04,
                      textColor: Colors.black,
                      prefixIcon: const Icon(
                        Icons.document_scanner_outlined,
                        color: Colors.black,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QrCodeScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.28,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      color: ColorManager.semiSecondaryOne,
                    ),
                    child: Column(
                      children: [
                        Center(
                          child: Container(
                            height: 4,
                            width: MediaQuery.of(context).size.width * 0.1,
                            margin: EdgeInsets.symmetric(
                              vertical: MediaQuery.of(context).size.height * 0.015,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.width * 0.06,
                            vertical: MediaQuery.of(context).size.height * 0.020,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Ближайшие станции',
                                style: titleStyle,
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => NearStationScreen(),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Список', style: secondaryStyle),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width * 0.01,
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_outlined,
                                      color: ColorManager.secondary,
                                      size: MediaQuery.of(context).size.width * 0.045,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.16,
                          child: BlocBuilder<StationBloc, StationState>(
                            builder: (context, state) {
                              if (state is StationLoading) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              } else if (state is StationError) {
                                return Center(
                                  child: Text('Error: ${state.message}'),
                                );
                              } else if (state is StationLoaded) {
                                final stations = state.nearStationModel.data?.where((station) {
                                  bool matchesOpenNow = !_isOpenNow ||
                                      (station.openTime != null && station.openTime!.isNotEmpty);
                                  bool matchesReturn = !_canReturnPowerBank ||
                                      (station.recovery != null && station.recovery! > 0);
                                  return matchesOpenNow && matchesReturn;
                                }).toList() ?? [];

                                if (stations.isEmpty) {
                                  return const Center(
                                    child: Text('No stations available'),
                                  );
                                }

                                return ListView(
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: MediaQuery.of(context).size.width * 0.03,
                                  ),
                                  children: stations.map((station) {
                                    String imageUrl = station.logo != null &&
                                        !station.logo!.startsWith('http')
                                        ? 'https://battflit.com/${station.logo}'
                                        : (station.logo ?? ImageAssets.mainLogo);
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: MediaQuery.of(context).size.width * 0.02,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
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
                                                imageUrl: station.logo != null &&
                                                    !station.logo!.startsWith('http')
                                                    ? 'https://battflit.com/${station.logo}'
                                                    : (station.logo ?? ImageAssets.mainLogo),
                                                latitude: station.lat ?? 0.0,
                                                longitude: station.lng ?? 0.0,
                                              ),
                                            ),
                                          );
                                        },
                                        child: StationCard(
                                          name: station.branchName ?? 'Unknown',
                                          address: station.address ?? 'No address',
                                          time: station.openTime ?? 'N/A',
                                          availableBatteries: station.rent ?? 0,
                                          returnSlots: station.recovery ?? 0,
                                          walkingMinutes: (station.distance ?? 0) ~/ 60,
                                          imageUrl: imageUrl,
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
                                                  imageUrl: station.logo != null &&
                                                      !station.logo!.startsWith('http')
                                                      ? 'https://battflit.com/${station.logo}'
                                                      : (station.logo ?? ImageAssets.mainLogo),
                                                  latitude: station.lat ?? 0.0,
                                                  longitude: station.lng ?? 0.0,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              }
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

class MapWidget extends StatefulWidget {
  final Position? currentPosition;
  final bool isOpenNow;
  final bool canReturnPowerBank;

  const MapWidget({
    Key? key,
    this.currentPosition,
    required this.isOpenNow,
    required this.canReturnPowerBank,
  }) : super(key: key);

  @override
  MapWidgetState createState() => MapWidgetState();
}

class MapWidgetState extends State<MapWidget> with AutomaticKeepAliveClientMixin {
  YandexMapController? _mapController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeMapObjects();
  }

  Future<void> _initializeMapObjects() async {
    // Use fallback coordinates if currentPosition is null
    final double fallbackLat = 37.7749; // San Francisco
    final double fallbackLng = -122.4194;
    final double lat = widget.currentPosition?.latitude ?? fallbackLat;
    final double lng = widget.currentPosition?.longitude ?? fallbackLng;

    // Initialize with current location marker
    List<MapObject> newObjects = [
      PlacemarkMapObject(
        mapId: const MapObjectId('current_location'),
        point: Point(latitude: lat, longitude: lng),
        icon: PlacemarkIcon.single(
          PlacemarkIconStyle(
            image: BitmapDescriptor.fromAssetImage('assets/images/current.png'),
            scale: 0.15,
            anchor: const Offset(0.5, 1.0),
          ),
        ),
        opacity: 1.0,
      ),
    ];

    setState(() {
    });

    // Move camera to location
    if (_mapController != null && mounted) {
      await _mapController!.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(latitude: lat, longitude: lng),
            zoom: 14,
          ),
        ),
        animation: const MapAnimation(
          type: MapAnimationType.smooth,
          duration: 1.0,
        ),
      );
    }

    // Debug log
    debugPrint(
      'Map initialized with lat: $lat, lng: $lng, objects: ${newObjects.length}',
    );
  }

  void updateMap() {
    _initializeMapObjects();
  }

  @override
  void didUpdateWidget(MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPosition != oldWidget.currentPosition ||
        widget.isOpenNow != oldWidget.isOpenNow ||
        widget.canReturnPowerBank != oldWidget.canReturnPowerBank) {
      _initializeMapObjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<StationBloc, StationState>(
      builder: (context, state) {
        final double fallbackLat = 37.7749;
        final double fallbackLng = -122.4194;
        final double lat = widget.currentPosition?.latitude ?? fallbackLat;
        final double lng = widget.currentPosition?.longitude ?? fallbackLng;

        // Initialize map objects with current location
        List<MapObject> mapObjects = [
          PlacemarkMapObject(
            mapId: const MapObjectId('current_location'),
            point: Point(latitude: lat, longitude: lng),
            icon: PlacemarkIcon.single(
              PlacemarkIconStyle(
                image: BitmapDescriptor.fromAssetImage(
                  'assets/images/current.png',
                ),
                scale: 0.15,
                anchor: const Offset(0.5, 1.0),
              ),
            ),
            opacity: 1.0,
          ),
        ];

        // Add station markers if loaded
        if (state is StationLoaded) {
          final stations = state.nearStationModel.data?.where((station) {
            final matchesOpenNow = !widget.isOpenNow ||
                (station.openTime != null && station.openTime!.isNotEmpty);
            final matchesReturn = !widget.canReturnPowerBank ||
                (station.recovery != null && station.recovery! > 0);
            return matchesOpenNow && matchesReturn;
          }).toList() ?? [];

          debugPrint('StationLoaded with ${stations.length} stations');

          mapObjects.add(
            MapObjectCollection(
              mapId: const MapObjectId('markers_collection'),
              mapObjects: stations.map((station) {
                return PlacemarkMapObject(
                  mapId: MapObjectId(
                    'station_${station.id ?? station.hashCode}',
                  ),
                  point: Point(
                    latitude: station.lat ?? lat,
                    longitude: station.lng ?? lng,
                  ),
                  icon: PlacemarkIcon.single(
                    PlacemarkIconStyle(
                      image: BitmapDescriptor.fromAssetImage(
                        'assets/images/maper.png',
                      ),
                      scale: 0.28,
                      anchor: const Offset(0.5, 1.0),
                    ),
                  ),
                  onTap: (mapObject, point) {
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
                          imageUrl: station.logo != null &&
                              !station.logo!.startsWith('http')
                              ? 'https://battflit.com/${station.logo}'
                              : (station.logo ?? ImageAssets.mainLogo),
                          latitude: station.lat ?? lat,
                          longitude: station.lng ?? lng,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          );
        } else if (state is StationError) {
          debugPrint('StationError: ${state.message}');
        } else if (state is StationLoading) {
          debugPrint('StationLoading');
        }

        return YandexMap(
          nightModeEnabled: true,
          onMapCreated: (YandexMapController controller) async {
            _mapController = controller;
            debugPrint('YandexMap created');
            await _initializeMapObjects();
          },
          mapObjects: mapObjects,
        );
      },
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}