// =============================================================================
// DELIVERY SCREEN
// =============================================================================
// PHASES IMPLEMENTED:
// - PHASE 1: Hardcoded delivery data, map with markers and straight-line polyline
// - PHASE 2: API integration with loading/error states, refresh button
// - Google Directions API for actual road routes
// =============================================================================

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../models/delivery.dart';
import '../services/delivery_service.dart';
import '../services/directions_service.dart';
import '../widgets/delivery_details_card.dart';
import '../widgets/delivery_map.dart';

/// Main delivery screen showing details and map.
///
/// LAYOUT: Column with:
/// - DeliveryDetailsCard at top
/// - Expanded DeliveryMap below
class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  // ===========================================================================
  // STATE VARIABLES
  // ===========================================================================

  /// Google Maps controller
  GoogleMapController? _mapController;

  /// Current GPS position from Geolocator.
  Position? _currentPosition;

  /// Current delivery data.
  /// PHASE 1: Starts with hardcoded default.
  /// PHASE 2: Updated from API response.
  late Delivery _delivery;

  /// Loading state for API calls (PHASE 2).
  bool _isLoading = false;

  /// Error message for display (PHASE 2).
  String? _errorMessage;

  /// Route points from Directions API (BONUS).
  /// Empty list = use straight line fallback.
  List<LatLng> _routePoints = [];

  // ===========================================================================
  // PHASE 1: HARDCODED DEFAULT DELIVERY
  // ===========================================================================
  /// Default delivery data used on app start before any API call.

  /// This demonstrates Phase 1 requirements
  static const Delivery _defaultDelivery = Delivery(
    customerName: 'John Doe',
    packageDetails: 'Small box - documents',
    destinationAddress: 'Colombo Fort',
    destinationLatitude: 6.9344,
    destinationLongitude: 79.8428,
  );

  // ===========================================================================
  // LIFECYCLE METHODS
  // ===========================================================================

  @override
  void initState() {
    super.initState();
    // PHASE 1: Initialize with hardcoded delivery data
    _delivery = _defaultDelivery;
    // Start location permission flow
    _initializeLocation();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  // ===========================================================================
  // LOCATION PERMISSION FLOW
  // ===========================================================================
  /// Initializes location services and requests permissions.
  ///
  /// PERMISSION FLOW:
  /// 1. Check if GPS is enabled on device
  /// 2. Check current permission status
  /// 3. Request permission if needed
  /// 4. Handle denied/deniedForever states
  /// 5. Fetch current position if granted
  Future<void> _initializeLocation() async {
    // Step 1: Check GPS enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _errorMessage = 'Location services are disabled. Please enable GPS.';
      });
      return;
    }

    // Step 2: Check permission status
    LocationPermission permission = await Geolocator.checkPermission();

    // Step 3: Request if denied
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _errorMessage = 'Location permission denied. Cannot show current location.';
        });
        return;
      }
    }

    // Step 4: Handle permanently denied
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _errorMessage =
            'Location permission permanently denied. Please enable in Settings.';
      });
      return;
    }

    // Step 5: Permission granted - get location
    setState(() {
      _errorMessage = null;
    });
    await _getCurrentLocation();
  }

  /// Fetches current GPS position.
  ///
  /// Uses high accuracy for better precision on map.
  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      // BONUS: Fetch actual road route
      await _fetchRoute();

      // Fit camera to show both markers
      _fitMapToBounds();
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to get current location: $e';
      });
    }
  }

  /// Fetches road route from Google Directions API.
  ///
  /// On success: stores route points for polyline drawing.
  /// On error: falls back to straight line (empty _routePoints).
  Future<void> _fetchRoute() async {
    if (_currentPosition == null) return;

    try {
      final origin = LatLng(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      final routePoints = await DirectionsService.getRoute(
        origin: origin,
        destination: _delivery.destinationLatLng,
      );

      setState(() {
        _routePoints = routePoints;
      });
    } catch (e) {
      // Fallback to straight line
      debugPrint('Failed to fetch route: $e');
      setState(() {
        _routePoints = [];
      });
    }
  }

  // ===========================================================================
  // PHASE 2: API FETCH METHOD
  // ===========================================================================
  /// Fetches delivery data from API.
  ///
  /// PHASE 2 FLOW:
  /// 1. Set loading state (shows indicator)
  /// 2. Call DeliveryService.fetchDelivery()
  /// 3. On success: update delivery data + refetch route
  /// 4. On error: show error message with Retry
  Future<void> _fetchDeliveryFromApi() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final delivery = await DeliveryService.fetchDelivery();

      setState(() {
        _delivery = delivery;
        _isLoading = false;
      });

      // Refetch route for new destination
      await _fetchRoute();
      _fitMapToBounds();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load delivery data. Tap Retry to try again.';
      });
    }
  }

  // ===========================================================================
  // MAP HELPER METHODS
  // ===========================================================================
  /// Adjusts camera to show both current location and destination.
  void _fitMapToBounds() {
    if (_mapController == null || _currentPosition == null) return;

    final bounds = LatLngBounds(
      southwest: LatLng(
        _currentPosition!.latitude < _delivery.destinationLatitude
            ? _currentPosition!.latitude
            : _delivery.destinationLatitude,
        _currentPosition!.longitude < _delivery.destinationLongitude
            ? _currentPosition!.longitude
            : _delivery.destinationLongitude,
      ),
      northeast: LatLng(
        _currentPosition!.latitude > _delivery.destinationLatitude
            ? _currentPosition!.latitude
            : _delivery.destinationLatitude,
        _currentPosition!.longitude > _delivery.destinationLongitude
            ? _currentPosition!.longitude
            : _delivery.destinationLongitude,
      ),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80),
    );
  }

  // ===========================================================================
  // BUILD METHOD
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Delivery App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // PHASE 2: Refresh button to fetch from API
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Fetch from API',
            onPressed: _isLoading ? null : _fetchDeliveryFromApi,
          ),
        ],
      ),
      body: Column(
        children: [
          // TOP: Delivery details card
          DeliveryDetailsCard(
            delivery: _delivery,
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            onRetry: _fetchDeliveryFromApi,
          ),

          // BOTTOM: Map section (expanded)
          Expanded(
            child: _buildMapSection(),
          ),
        ],
      ),
    );
  }

  /// Builds the map section with error handling.
  Widget _buildMapSection() {
    // Show location error if applicable
    if (_errorMessage != null && _errorMessage!.contains('Location')) {
      return LocationErrorWidget(
        errorMessage: _errorMessage!,
        onRetry: _initializeLocation,
      );
    }

    // Show map
    return DeliveryMap(
      currentPosition: _currentPosition,
      delivery: _delivery,
      routePoints: _routePoints,
      onMapCreated: (controller) {
        _mapController = controller;
        Future.delayed(
          const Duration(milliseconds: 500),
          _fitMapToBounds,
        );
      },
    );
  }
}
