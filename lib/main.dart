import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:driver_request_user/features/auth/providers/auth_provider.dart';
import 'package:driver_request_user/features/auth/screens/login_screen.dart';
import 'package:driver_request_user/features/auth/screens/otp_screen.dart';
import 'package:driver_request_user/features/profile/screens/registration_screen.dart';
import 'package:driver_request_user/features/ride_request/screens/home_screen.dart';
import 'package:driver_request_user/features/profile/providers/profile_provider.dart';
import 'package:driver_request_user/features/ride_request/providers/ride_request_provider.dart';
import 'package:driver_request_user/core/theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => RideRequestProvider()),
      ],
      child: const DriverRequestApp(),
    ),
  );
}

class DriverRequestApp extends StatelessWidget {
  const DriverRequestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Driver Request',
      theme: AppTheme.lightTheme,
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isCheckingSession) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
              ),
            );
          }
          if (auth.phoneNumber != null) {
            if (auth.registrationRequired) {
              return RegistrationScreen();
            }
            return HomeScreen();
          }
          return LoginScreen();
        },
      ),
    );
  }
}
