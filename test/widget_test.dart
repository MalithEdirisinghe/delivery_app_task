// Basic widget test for Simple Delivery App
//
// Note: Full testing of this app requires mocking location services
// and Google Maps, which is beyond the scope of this simple test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:delivery_app_task/main.dart';

void main() {
  testWidgets('DeliveryApp renders app bar title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DeliveryApp());

    // Verify that the app bar title is displayed
    expect(find.text('Simple Delivery App'), findsOneWidget);

    // Verify that the refresh button exists in the app bar
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });
}
