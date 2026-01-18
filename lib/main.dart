// =============================================================================
// SIMPLE DELIVERY APP - Entry Point
// =============================================================================
//
// PROJECT STRUCTURE:
// lib/
// ├── main.dart                 # Entry point (this file)
// ├── config/
// │   └── env_config.dart       # Environment configuration
// ├── models/
// │   └── delivery.dart         # Delivery data model
// ├── services/
// │   ├── delivery_service.dart # PHASE 2: API integration
// │   └── directions_service.dart # BONUS: Directions API
// ├── screens/
// │   └── delivery_screen.dart  # Main screen
// └── widgets/
//     ├── delivery_details_card.dart # Details card widget
//     └── delivery_map.dart     # Map widget
//
// PHASES:
// - PHASE 1: Hardcoded delivery data + map with markers/polyline
// - PHASE 2: API integration with loading/error states
// - BONUS: Google Directions API for actual road routes
//
// ARCHITECTURE: StatefulWidget + setState (no Riverpod/Bloc)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'screens/delivery_screen.dart';

// =============================================================================
// ENTRY POINT
// =============================================================================
/// Main entry point for the application.
///
/// ENVIRONMENT LOADING FLOW:
/// 1. Ensure Flutter bindings are initialized (required for async main)
/// 2. Load .env file using flutter_dotenv package
/// 3. The .env file must be listed in pubspec.yaml assets
/// 4. After loading, env variables are accessible via EnvConfig class
///
/// REQUIRED .env VARIABLES:
/// - DELIVERY_API_URL: API endpoint for fetching delivery data (Phase 2)
/// - GOOGLE_MAPS_API_KEY: API key for Directions API (Bonus)
Future<void> main() async {
  // Required when calling async code before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file
  // IMPORTANT: .env must be listed in pubspec.yaml assets section
  await dotenv.load(fileName: ".env");

  runApp(const DeliveryApp());
}

// =============================================================================
// APP ROOT WIDGET
// =============================================================================
/// Root widget that configures MaterialApp.
///
/// Sets up:
/// - App title and theme
/// - Debug banner disabled
/// - Home screen as DeliveryScreen
class DeliveryApp extends StatelessWidget {
  const DeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Delivery App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DeliveryScreen(),
    );
  }
}
