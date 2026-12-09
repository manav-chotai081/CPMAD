import 'package:flutter/material.dart';

// Helper class for electricity bill calculation using slabs
class ElectricityBillCalculator {
  static const double fixedCharge = 50.0;

  // Slabs:
  // First 100 units: 1.50 per unit
  // Next 100 units (101 - 200): 2.50 per unit
  // Above 200 units (> 200): 4.00 per unit
  static double calculateEnergyCharges(double units) {
    if (units <= 0) {
      return 0.0;
    }

    double total = 0.0;
    if (units <= 100) {
      total = units * 1.50;
    } else if (units <= 200) {
      total = (100 * 1.50) + ((units - 100) * 2.50);
    } else {
      total = (100 * 1.50) + (100 * 2.50) + ((units - 200) * 4.00);
    }
    return total;
  }

  // Calculate total bill including fixed charge
  static double calculateTotalBill(double units) {
    if (units <= 0) {
      return 0.0;
    }
    return calculateEnergyCharges(units) + fixedCharge;
  }
}

class ElectricityBillScreen extends StatefulWidget {
  const ElectricityBillScreen({super.key});

  @override
  State<ElectricityBillScreen> createState() => _ElectricityBillScreenState();
}

class _ElectricityBillScreenState extends State<ElectricityBillScreen> {
  final TextEditingController unitsController = TextEditingController();

  double? enteredUnits;
  double? energyCharges;
  double? totalBill;
  String errorMessage = '';

  void calculateBill() {
    String input = unitsController.text.trim();
    double? units = double.tryParse(input);

    if (units == null || units < 0) {
      setState(() {
        errorMessage = 'Please enter valid non-negative units.';
        enteredUnits = null;
      });
      return;
    }

    setState(() {
      errorMessage = '';
      enteredUnits = units;
      energyCharges = ElectricityBillCalculator.calculateEnergyCharges(units);
      totalBill = ElectricityBillCalculator.calculateTotalBill(units);
    });
  }

  void reset() {
    unitsController.clear();
    setState(() {
      enteredUnits = null;
      errorMessage = '';
    });
  }

  @override
  void dispose() {
    unitsController.dispose();
    super.dispose();
  }

  Widget buildRow(String title, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 16, fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.orange.shade900 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Electricity Bill Calculator'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Rate chart information
            Card(
              color: Colors.orange.shade50,
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tariff Slabs:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text('• 0 - 100 Units: Rs. 1.50 / unit'),
                    Text('• 101 - 200 Units: Rs. 2.50 / unit'),
                    Text('• Above 200 Units: Rs. 4.00 / unit'),
                    Text('• Fixed Service Charge: Rs. 50.00'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('unitsInput'),
              controller: unitsController,
              decoration: const InputDecoration(
                labelText: 'Enter Units Consumed',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.bolt),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('calculateBillButton'),
                    onPressed: calculateBill,
                    child: const Text('Calculate Bill'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('resetBillButton'),
                    onPressed: reset,
                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (enteredUnits != null)
              Card(
                key: const Key('billResultCard'),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          'BILL SUMMARY',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                      ),
                      const Divider(),
                      buildRow('Units Consumed:', '${enteredUnits!.toStringAsFixed(1)} units'),
                      buildRow('Energy Charges:', 'Rs. ${energyCharges!.toStringAsFixed(2)}'),
                      buildRow('Fixed Service Charge:', 'Rs. 50.00'),
                      const Divider(),
                      buildRow('Total Amount Payable:', 'Rs. ${totalBill!.toStringAsFixed(2)}', isBold: true),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

