// =============================================================================
// DELIVERY MODEL
// =============================================================================
// Data class to represent delivery information.
// Used in both Phase 1 (hardcoded) and Phase 2 (API response).
//
// PHASE 1: Instantiated with hardcoded values in DeliveryScreen
// PHASE 2: Created from JSON using factory constructor fromJson()
// =============================================================================

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Delivery data model containing customer and destination information.
///
/// This model is immutable - all fields are final.
/// For Phase 2, use [Delivery.fromJson] to parse API responses.
class Delivery {
  final String customerName;
  final String packageDetails;
  final String destinationAddress;
  final double destinationLatitude;
  final double destinationLongitude;

  const Delivery({
    required this.customerName,
    required this.packageDetails,
    required this.destinationAddress,
    required this.destinationLatitude,
    required this.destinationLongitude,
  });

  // ===========================================================================
  // PHASE 2: JSON PARSING
  // ===========================================================================
  /// Factory constructor to parse JSON from API response.
  
  factory Delivery.fromJson(Map<String, dynamic> json) {
    final destination = json['destination'] as Map<String, dynamic>;
    return Delivery(
      customerName: json['customerName'] as String,
      packageDetails: json['packageDetails'] as String,
      destinationAddress: destination['address'] as String,
      destinationLatitude: (destination['latitude'] as num).toDouble(),
      destinationLongitude: (destination['longitude'] as num).toDouble(),
    );
  }

  /// Returns destination as LatLng for Google Maps markers and polylines.
  LatLng get destinationLatLng =>
      LatLng(destinationLatitude, destinationLongitude);
}
