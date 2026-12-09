import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:electricity_bill_calculator/main.dart';
import 'package:electricity_bill_calculator/screens/electricity_bill_screen.dart';

void main() {
  group('ElectricityBillCalculator Unit Tests', () {
    test('calculateEnergyCharges for 0 or negative units returns 0', () {
      expect(ElectricityBillCalculator.calculateEnergyCharges(0), 0.0);
      expect(ElectricityBillCalculator.calculateEnergyCharges(-10), 0.0);
    });

    test('calculateEnergyCharges for slab 1 (<= 100 units)', () {
      expect(ElectricityBillCalculator.calculateEnergyCharges(50), 75.0);
      expect(ElectricityBillCalculator.calculateEnergyCharges(100), 150.0);
    });

    test('calculateEnergyCharges for slab 2 (101 - 200 units)', () {
      expect(ElectricityBillCalculator.calculateEnergyCharges(150), 275.0);
      expect(ElectricityBillCalculator.calculateEnergyCharges(200), 400.0);
    });

    test('calculateEnergyCharges for slab 3 (> 200 units)', () {
      expect(ElectricityBillCalculator.calculateEnergyCharges(250), 600.0);
    });

    test('calculateTotalBill includes fixed charge of 50', () {
      expect(ElectricityBillCalculator.calculateTotalBill(100), 200.0);
      expect(ElectricityBillCalculator.calculateTotalBill(250), 650.0);
    });
  });

  group('ElectricityBillApp Widget Tests', () {
    testWidgets('Validation shows error on empty or invalid input', (WidgetTester tester) async {
      await tester.pumpWidget(const ElectricityBillApp());

      await tester.tap(find.byKey(const Key('calculateBillButton')));
      await tester.pump();

      expect(find.text('Please enter valid non-negative units.'), findsOneWidget);
    });

    testWidgets('Valid input computes bill and displays result card', (WidgetTester tester) async {
      await tester.pumpWidget(const ElectricityBillApp());

      await tester.enterText(find.byKey(const Key('unitsInput')), '150');
      await tester.tap(find.byKey(const Key('calculateBillButton')));
      await tester.pump();

      expect(find.byKey(const Key('billResultCard')), findsOneWidget);
      expect(find.text('BILL SUMMARY'), findsOneWidget);
      expect(find.text('150.0 units'), findsOneWidget);
      expect(find.text('Rs. 275.00'), findsOneWidget);
      expect(find.text('Rs. 325.00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resetBillButton')));
      await tester.pump();

      expect(find.byKey(const Key('billResultCard')), findsNothing);
    });
  });
}
