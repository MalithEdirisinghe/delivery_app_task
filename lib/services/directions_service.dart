// =============================================================================
// DIRECTIONS SERVICE - GOOGLE DIRECTIONS API
// =============================================================================
// This service fetches actual road routes from Google Directions API.
// Returns a list of LatLng points that follow real roads.
//
// REQUIREMENTS:
// - Enable "Directions API" in Google Cloud Console
// - Add GOOGLE_MAPS_API_KEY to .env file
//
// NOTE: This is a bonus feature beyond the basic requirements.
// If Directions API fails, the app falls back to straight-line polyline.
// =============================================================================

import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../config/env_config.dart';

/// Service class for Google Directions API operations.
///
/// Fetches driving routes between two points and returns
/// decoded polyline points for drawing on the map.
class DirectionsService {
  // Private constructor - use static methods
  DirectionsService._();

  /// Fetches driving route from Google Directions API.

  static Future<List<LatLng>> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      // Validate API key exists
      final String apiKey = EnvConfig.googleMapsApiKey;
      if (apiKey.isEmpty) {
        throw Exception('Google Maps API key not found in .env');
      }

      // Build Directions API URL
      // Documentation: https://developers.google.com/maps/documentation/directions
      final String url =
          'https://maps.googleapis.com/maps/api/directions/json?'
          'origin=${origin.latitude},${origin.longitude}'
          '&destination=${destination.latitude},${destination.longitude}'
          '&mode=driving'
          '&key=$apiKey';

      // Make HTTP GET request
      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Check API response status
        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          // Extract encoded polyline from overview_polyline
          final String encodedPolyline =
              data['routes'][0]['overview_polyline']['points'];

          // Decode and return the route points
          return _decodePolyline(encodedPolyline);
        } else {
          throw Exception('No route found: ${data['status']}');
        }
      } else {
        throw Exception('Directions API error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get directions: $e');
    }
  }

  /// Decodes a Google Maps encoded polyline string into LatLng points.
  ///
  /// POLYLINE ENCODING ALGORITHM:
  /// Google uses a lossy compression algorithm where:
  /// 1. Each point is encoded as delta from previous point
  /// 2. Values are encoded in 5-bit chunks
  /// 3. Each chunk is offset by 63 for ASCII printable characters
  /// 4. The last chunk has bit 0x20 cleared
  ///
  /// Documentation:
  /// https://developers.google.com/maps/documentation/utilities/polylinealgorithm
  ///
  /// PARAMETERS:
  /// - [encoded]: The encoded polyline string from Directions API
  ///
  /// RETURNS:
  /// List of [LatLng] points decoded from the polyline.
  static List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      // Decode latitude delta
      int shift = 0;
      int result = 0;
      int byte;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);

      // Handle negative values (two's complement encoding)
      int deltaLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += deltaLat;

      // Decode longitude delta
      shift = 0;
      result = 0;

      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);

      int deltaLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += deltaLng;

      // Convert to actual coordinates (Google uses 1E5 precision)
      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }
}
