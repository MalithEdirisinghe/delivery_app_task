// =============================================================================
// ENVIRONMENT CONFIGURATION
// =============================================================================

import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  // Private constructor - this is a utility class with static methods only
  EnvConfig._();

  // ===========================================================================
  // PHASE 2: DELIVERY API CONFIGURATION
  // ===========================================================================
  static String get deliveryApiUrl =>
      dotenv.env['DELIVERY_API_URL'] ?? 'https://example.com/api/delivery';

  // ===========================================================================
  // GOOGLE MAPS CONFIGURATION
  // ===========================================================================
  /// Google Maps API key for Directions API.
  ///
  /// Used by [DirectionsService.getRoute] to fetch road routes.
  /// Set in .env as: GOOGLE_MAPS_API_KEY=your_api_key_here
  ///
  /// NOTE: The Maps SDK for Android uses the key from AndroidManifest.xml,
  /// but the Directions API (HTTP request) needs the key from .env.
  static String get googleMapsApiKey =>
      dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  /// Checks if Google Maps API key is configured.
  static bool get hasGoogleMapsApiKey => googleMapsApiKey.isNotEmpty;
}
