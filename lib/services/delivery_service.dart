// =============================================================================
// DELIVERY SERVICE - PHASE 2: API INTEGRATION
// =============================================================================
// This service handles fetching delivery data from the remote API.
//
// PHASE 2 IMPLEMENTATION:
// - Fetches delivery data via HTTP GET request
// - Reads API URL from environment configuration (.env file)
// - Parses JSON response into Delivery model
// - Handles errors with meaningful exceptions
//
// USAGE:
//   final delivery = await DeliveryService.fetchDelivery();
// =============================================================================

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/delivery.dart';
import '../config/env_config.dart';

/// Service class for delivery-related API operations.
///
/// PHASE 2: This service implements the API integration requirement.
/// It fetches delivery data from the endpoint specified in .env file.
class DeliveryService {
  // Private constructor - use static methods
  DeliveryService._();

  /// Fetches delivery data from the API.
  ///
  /// PHASE 2 FLOW:
  /// 1. Read API URL from .env via [EnvConfig.deliveryApiUrl]
  /// 2. Make HTTP GET request to the API endpoint
  /// 3. Validate response status code (expect 200 OK)
  /// 4. Parse JSON response body
  /// 5. Convert to [Delivery] model using fromJson factory
  /// 6. Return the delivery object
  
  static Future<Delivery> fetchDelivery() async {
    try {
      // Get API URL from environment configuration
      final String apiUrl = EnvConfig.deliveryApiUrl;

      // Make HTTP GET request with JSON content type
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
      ).timeout(
        const Duration(seconds: 10), // Timeout to prevent hanging
      );

      // Validate response status
      if (response.statusCode == 200) {
        // Parse JSON and convert to Delivery model
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Delivery.fromJson(jsonData);
      } else {
        // Server returned error status
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      // Wrap and re-throw with context for better debugging
      throw Exception('Failed to fetch delivery: $e');
    }
  }
}
