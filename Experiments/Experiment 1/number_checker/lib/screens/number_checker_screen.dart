import 'dart:math';
import 'package:flutter/material.dart';

// Helper class containing simple mathematical check functions
class NumberChecker {
  // Check if a number is Even or Odd
  static bool isEven(int n) {
    return n % 2 == 0;
  }

  // Check if a number is Prime
  static bool isPrime(int n) {
    if (n <= 1) {
      return false;
    }
    for (int i = 2; i <= n ~/ 2; i++) {
      if (n % i == 0) {
        return false;
      }
    }
    return true;
  }

  // Check if a number is Palindrome
  static bool isPalindrome(int n) {
    if (n < 0) {
      return false;
    }
    int original = n;
    int reversed = 0;
    int temp = n;

    while (temp > 0) {
      int remainder = temp % 10;
      reversed = (reversed * 10) + remainder;
      temp = temp ~/ 10;
    }

    return original == reversed;
  }

  // Check if a number is Armstrong
  static bool isArmstrong(int n) {
    if (n < 0) {
      return false;
    }
    int original = n;
    int temp = n;

    // Count number of digits
    int digitsCount = 0;
    int countTemp = n;
    if (countTemp == 0) {
      digitsCount = 1;
    } else {
      while (countTemp > 0) {
        digitsCount++;
        countTemp = countTemp ~/ 10;
      }
    }

    // Sum of each digit raised to power of digitsCount
    num sum = 0;
    while (temp > 0) {
      int digit = temp % 10;
      sum = sum + pow(digit, digitsCount);
      temp = temp ~/ 10;
    }

    return original == sum;
  }
}

class NumberCheckerScreen extends StatefulWidget {
  const NumberCheckerScreen({super.key});

  @override
  State<NumberCheckerScreen> createState() => _NumberCheckerScreenState();
}

class _NumberCheckerScreenState extends State<NumberCheckerScreen> {
  final TextEditingController numberController = TextEditingController();

  // Result variables
  int? checkedNumber;
  bool? isEven;
  bool? isPrime;
  bool? isPalindrome;
  bool? isArmstrong;
  String errorMessage = '';

  void checkNumberProperties() {
    String input = numberController.text.trim();
    int? n = int.tryParse(input);

    if (n == null) {
      setState(() {
        errorMessage = 'Please enter a valid integer.';
        checkedNumber = null;
      });
      return;
    }

    setState(() {
      errorMessage = '';
      checkedNumber = n;
      isEven = NumberChecker.isEven(n);
      isPrime = NumberChecker.isPrime(n);
      isPalindrome = NumberChecker.isPalindrome(n);
      isArmstrong = NumberChecker.isArmstrong(n);
    });
  }

  void clearFields() {
    numberController.clear();
    setState(() {
      checkedNumber = null;
      errorMessage = '';
    });
  }

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  Widget buildResultRow(String title, String result) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Text(
            result,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Number Property Checker'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter a number to check its properties:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('numberInput'),
              controller: numberController,
              decoration: const InputDecoration(
                labelText: 'Enter Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calculate),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            if (errorMessage.isNotEmpty)
              Text(
                errorMessage,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('checkButton'),
                    onPressed: checkNumberProperties,
                    child: const Text('Check Number'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('clearButton'),
                    onPressed: clearFields,
                    child: const Text('Clear'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (checkedNumber != null)
              Card(
                key: const Key('resultCard'),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Results for Number: $checkedNumber',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      buildResultRow('Even / Odd:', isEven! ? 'Even' : 'Odd'),
                      buildResultRow('Prime Number:', isPrime! ? 'Yes, Prime' : 'No, Not Prime'),
                      buildResultRow('Palindrome:', isPalindrome! ? 'Yes, Palindrome' : 'No, Not Palindrome'),
                      buildResultRow('Armstrong Number:', isArmstrong! ? 'Yes, Armstrong' : 'No, Not Armstrong'),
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

