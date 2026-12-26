import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/view/admin/widgets/waste_truck_tracker.dart';

void main() {
  testWidgets('WasteTruckTrackerWidget renders truck ID and driver details', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WasteTruckTrackerWidget(
            truckId: 'TRK-W4-01',
            driverName: 'Ram Shrestha',
            routeName: 'Route 4B',
            progressPercentage: 0.75,
            status: 'On Route',
          ),
        ),
      ),
    );

    expect(find.text('TRK-W4-01'), findsOneWidget);
    expect(find.text('Driver: Ram Shrestha | Route: Route 4B'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });
}
