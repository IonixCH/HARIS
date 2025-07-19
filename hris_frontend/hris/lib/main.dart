import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:developer' as developer;

import 'app/routes/app_pages.dart';
import 'app/data/providers/api_service.dart';
import 'app/services/auth_service.dart';
import 'app/services/settings_service.dart';
import 'app/config/app_theme.dart';
import 'app/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependencies
  await initServices();
  
  runApp(
    GetMaterialApp(
      title: "HRIS Application",
      initialRoute: Routes.AUTH, 
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, 
    ),
  );
}

Future<void> initServices() async {
  developer.log('Initializing services...', name: 'Main');
  
  // Print app configuration for debugging
  AppConfig.printConfiguration();
  
  // Initialize SettingsService first
  Get.put(SettingsService(), permanent: true);
  developer.log('Settings Service initialized', name: 'Main');
  
  Get.put(ApiService(), permanent: true);
  developer.log('API Service initialized', name: 'Main');
  
  final authService = AuthService();
  Get.put(authService, permanent: true);
  
  await authService.loadInitialData();
  developer.log('Auth Service initialized', name: 'Main');
}
