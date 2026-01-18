// =============================================================================
// DELIVERY DETAILS CARD WIDGET
// =============================================================================
// Displays delivery information at the top of the screen.
// Shows customer name, package details, and destination address.
//
// STATES HANDLED:
// - Normal: Shows delivery details
// - Loading: Shows CircularProgressIndicator (Phase 2)
// - Error: Shows error message with Retry button (Phase 2)
// =============================================================================

import 'package:flutter/material.dart';

import '../models/delivery.dart';

/// Card widget displaying delivery details.
///
/// Used at the top of the delivery screen to show:
/// - Customer Name
/// - Package Details
/// - Destination Address
///
/// PHASE 2: Also handles loading and error states for API calls.
class DeliveryDetailsCard extends StatelessWidget {
  /// The delivery data to display.
  final Delivery delivery;

  /// Whether data is currently being loaded from API.
  /// PHASE 2: Shows loading indicator when true.
  final bool isLoading;

  /// Error message to display, if any.
  /// PHASE 2: Shows error with Retry button when not null.
  final String? errorMessage;

  /// Callback when Retry button is pressed.
  /// PHASE 2: Triggers API refetch.
  final VoidCallback? onRetry;

  const DeliveryDetailsCard({
    super.key,
    required this.delivery,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading ? _buildLoadingState() : _buildDetailsState(),
      ),
    );
  }

  // ===========================================================================
  // PHASE 2: LOADING STATE
  // ===========================================================================
  /// Builds loading indicator shown while fetching from API.
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 8),
          Text('Loading delivery data...'),
        ],
      ),
    );
  }

  // ===========================================================================
  // DETAILS STATE (PHASE 1 & 2)
  // ===========================================================================
  /// Builds the delivery details content.
  Widget _buildDetailsState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        const Text(
          'Delivery Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Divider(),

        // Customer Name
        _DetailRow(
          icon: Icons.person,
          label: 'Customer',
          value: delivery.customerName,
        ),
        const SizedBox(height: 8),

        // Package Details
        _DetailRow(
          icon: Icons.inventory_2,
          label: 'Package',
          value: delivery.packageDetails,
        ),
        const SizedBox(height: 8),

        // Destination Address
        _DetailRow(
          icon: Icons.location_on,
          label: 'Destination',
          value: delivery.destinationAddress,
        ),

        // PHASE 2: Error message with Retry button
        if (errorMessage != null && !errorMessage!.contains('Location'))
          _buildErrorMessage(),
      ],
    );
  }

  // ===========================================================================
  // PHASE 2: ERROR STATE
  // ===========================================================================
  /// Builds error message with Retry button for API failures.
  Widget _buildErrorMessage() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            // Retry button
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// DETAIL ROW WIDGET (PRIVATE)
// =============================================================================
/// Internal widget for displaying a single detail row with icon.
class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
