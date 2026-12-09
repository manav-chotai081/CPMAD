import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Model for an Income or Expense transaction
class TransactionItem {
  String id;
  String title;
  double amount;
  String type; // 'Income' or 'Expense'

  TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] ?? 'Expense',
    );
  }
}

class IncomeExpenseScreen extends StatefulWidget {
  const IncomeExpenseScreen({super.key});

  @override
  State<IncomeExpenseScreen> createState() => _IncomeExpenseScreenState();
}

class _IncomeExpenseScreenState extends State<IncomeExpenseScreen> {
  List<TransactionItem> transactions = [];

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  String selectedType = 'Income'; // Income or Expense

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  // Load from SharedPreferences
  Future<void> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? list = prefs.getStringList('saved_transactions');
    if (list != null) {
      List<TransactionItem> loaded = [];
      for (String item in list) {
        loaded.add(TransactionItem.fromMap(jsonDecode(item)));
      }
      setState(() {
        transactions = loaded;
      });
    }
  }

  // Save to SharedPreferences
  Future<void> saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> list = [];
    for (var tx in transactions) {
      list.add(jsonEncode(tx.toMap()));
    }
    await prefs.setStringList('saved_transactions', list);
  }

  // Calculate Total Income
  double calculateTotalIncome() {
    double total = 0.0;
    for (int i = 0; i < transactions.length; i++) {
      if (transactions[i].type == 'Income') {
        total = total + transactions[i].amount;
      }
    }
    return total;
  }

  // Calculate Total Expense
  double calculateTotalExpense() {
    double total = 0.0;
    for (int i = 0; i < transactions.length; i++) {
      if (transactions[i].type == 'Expense') {
        total = total + transactions[i].amount;
      }
    }
    return total;
  }

  // Calculate Balance = Income - Expense
  double calculateBalance() {
    return calculateTotalIncome() - calculateTotalExpense();
  }

  void addTransaction() {
    String title = titleController.text.trim();
    double? amount = double.tryParse(amountController.text.trim());

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid title and positive amount.')),
      );
      return;
    }

    setState(() {
      transactions.add(TransactionItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        type: selectedType,
      ));
    });

    titleController.clear();
    amountController.clear();
    saveTransactions();
  }

  void deleteTransaction(String id) {
    setState(() {
      transactions.removeWhere((item) => item.id == id);
    });
    saveTransactions();
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome = calculateTotalIncome();
    double totalExpense = calculateTotalExpense();
    double balance = calculateBalance();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Income & Expense Tracker'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Summary Overview Card
          Card(
            key: const Key('summaryCard'),
            margin: const EdgeInsets.all(12.0),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('Total Income', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                          Text(
                            'Rs. ${totalIncome.toStringAsFixed(2)}',
                            key: const Key('incomeTotalText'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Total Expense', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                          Text(
                            'Rs. ${totalExpense.toStringAsFixed(2)}',
                            key: const Key('expenseTotalText'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Net Balance: ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(
                        'Rs. ${balance.toStringAsFixed(2)}',
                        key: const Key('balanceText'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: balance >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Add Transaction Form
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: const Key('titleInput'),
                            controller: titleController,
                            decoration: const InputDecoration(
                              labelText: 'Title / Source',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            key: const Key('amountInput'),
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Radio for Income
                        Radio<String>(
                          key: const Key('typeIncomeRadio'),
                          value: 'Income',
                          groupValue: selectedType,
                          onChanged: (val) {
                            setState(() {
                              selectedType = val!;
                            });
                          },
                        ),
                        const Text('Income'),
                        const SizedBox(width: 10),
                        // Radio for Expense
                        Radio<String>(
                          key: const Key('typeExpenseRadio'),
                          value: 'Expense',
                          groupValue: selectedType,
                          onChanged: (val) {
                            setState(() {
                              selectedType = val!;
                            });
                          },
                        ),
                        const Text('Expense'),
                        const Spacer(),
                        ElevatedButton(
                          key: const Key('addTransactionButton'),
                          onPressed: addTransaction,
                          child: const Text('Add Entry'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // List of Transactions
          Expanded(
            child: transactions.isEmpty
                ? const Center(
                    child: Text('No transactions recorded yet.', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final item = transactions[index];
                      bool isIncome = item.type == 'Income';
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: Icon(
                            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(item.type),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${isIncome ? "+" : "-"} Rs. ${item.amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isIncome ? Colors.green : Colors.red,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.grey, size: 20),
                                onPressed: () => deleteTransaction(item.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

