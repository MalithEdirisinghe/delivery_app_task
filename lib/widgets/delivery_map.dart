// =============================================================================
// DELIVERY MAP WIDGET
// =============================================================================
// Displays Google Map with current location, destination marker, and route.
//
// FEATURES:
// - Shows current user location (blue marker)
// - Shows destination marker with InfoWindow (red marker)
// - Draws polyline route (actual road or straight line fallback)
// - Auto-fits camera to show both markers
//
// PHASE 1: Straight line polyline
// BONUS: Actual road route from Directions API
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../models/delivery.dart';

/// Google Map widget for displaying delivery route.
///
/// Shows current location, destination marker, and route polyline.
class DeliveryMap extends StatelessWidget {
  /// Current GPS position of the user.
  final Position? currentPosition;

  /// Delivery data containing destination coordinates.
  final Delivery delivery;

  /// Route points from Directions API.
  /// If empty, falls back to straight line.
  final List<LatLng> routePoints;

  /// Callback when map is created.
  final void Function(GoogleMapController)? onMapCreated;

  const DeliveryMap({
    super.key,
    required this.currentPosition,
    required this.delivery,
    required this.routePoints,
    this.onMapCreated,
  });

  @override
  Widget build(BuildContext context) {
    // Show loading while waiting for location
    if (currentPosition == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Getting your location...'),
          ],
        ),
      );
    }

    // Show Google Map with markers and polyline
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: delivery.destinationLatLng,
        zoom: 12,
      ),
      onMapCreated: onMapCreated,
      // Enable built-in current location indicator
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      // Custom markers
      markers: _buildMarkers(),
      // Route polyline
      polylines: _buildPolylines(),
      // UI settings
      zoomControlsEnabled: true,
      mapToolbarEnabled: false,
    );
  }

  // ===========================================================================
  // MARKERS
  // ===========================================================================
  /// Builds the set of markers for the map.
  ///
  /// MARKERS:
  /// 1. Current Location (blue) - user's GPS position
  /// 2. Destination (red) - delivery destination with InfoWindow
  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    // Marker 1: Current location
    if (currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(
            currentPosition!.latitude,
            currentPosition!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      );
    }

    // Marker 2: Destination with InfoWindow showing address
    markers.add(
      Marker(
        markerId: const MarkerId('destination'),
        position: delivery.destinationLatLng,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Destination',
          snippet: delivery.destinationAddress,
        ),
      ),
    );

    return markers;
  }

  // ===========================================================================
  // POLYLINES
  // ===========================================================================
  /// Builds the polyline route from current location to destination.
  ///
  /// ROUTE LOGIC:
  /// - If [routePoints] has data: uses actual road route (Directions API)
  /// - If [routePoints] is empty: falls back to straight line (Phase 1)
  Set<Polyline> _buildPolylines() {
    if (currentPosition == null) return {};

    // Determine polyline points
    List<LatLng> polylinePoints;

    if (routePoints.isNotEmpty) {
      // BONUS: Actual road route from Directions API
      polylinePoints = routePoints;
    } else {
      // PHASE 1: Straight line fallback
      polylinePoints = [
        LatLng(currentPosition!.latitude, currentPosition!.longitude),
        delivery.destinationLatLng,
      ];
    }

    return {
      Polyline(
        polylineId: const PolylineId('route'),
        points: polylinePoints,
        color: Colors.blue,
        width: 5,
        // Solid line for actual route, dashed for fallback
        patterns: routePoints.isEmpty
            ? [PatternItem.dash(20), PatternItem.gap(10)]
            : [],
      ),
    };
  }
}

// =============================================================================
// LOCATION ERROR WIDGET
// =============================================================================
/// Widget shown when location permission is denied or unavailable.
class LocationErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const LocationErrorWidget({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
