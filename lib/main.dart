import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/srevices/api_service.dart';
import 'features/auth/bloc/code_bloc.dart';
import 'features/auth/bloc/singup_bloc.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/signUp_Screen.dart';
import 'features/home/bloc/station_bloc.dart';
import 'features/home/repository/station_repository.dart';
import 'core/constants/color_manager.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  if (Platform.isAndroid) {
    AndroidYandexMap.useAndroidViewSurface = false;
  }
  HttpOverrides.global = MyHttpOverrides();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (context) => ApiService(),
        ),
        RepositoryProvider(
          create: (context) => AuthRepository(apiService: context.read<ApiService>()),
        ),
        RepositoryProvider(
          create: (context) => StationRepository(context.read<ApiService>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => SignupBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => CodeBloc(
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => StationBloc(context.read<StationRepository>()),
          ),
        ],
        child: MaterialApp(
          title: 'BattFlit',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: Colors.white,
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: Colors.black),
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black),
              titleTextStyle: TextStyle(color: Colors.black, fontSize: 16),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: ColorManager.primaryone,
            textTheme: TextTheme(
              bodyMedium: TextStyle(color: ColorManager.whiteone),
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: ColorManager.primaryone,
              elevation: 0,
              iconTheme: IconThemeData(color: ColorManager.whiteone),
              titleTextStyle: TextStyle(color: ColorManager.whiteone, fontSize: 16),
            ),
          ),
          themeMode: ThemeMode.system, // Follow device theme
          home: const SignupScreen(),
        ),
      ),
    );
  }
}