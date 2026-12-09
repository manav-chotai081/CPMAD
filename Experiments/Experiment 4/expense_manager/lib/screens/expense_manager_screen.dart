import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Model class representing a single Expense
class Expense {
  String id;
  double amount;
  String category;
  String description;
  String date;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  // Convert an Expense object into a Map for easy JSON encoding
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date,
    };
  }

  // Create an Expense object from a Map
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] ?? 'Other',
      description: map['description'] ?? '',
      date: map['date'] ?? '',
    );
  }
}

class ExpenseManagerScreen extends StatefulWidget {
  const ExpenseManagerScreen({super.key});

  @override
  State<ExpenseManagerScreen> createState() => _ExpenseManagerScreenState();
}

class _ExpenseManagerScreenState extends State<ExpenseManagerScreen> {
  // List of expenses in memory
  List<Expense> expenses = [];

  // Controllers for the input form
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  String selectedCategory = 'Food';
  final List<String> categories = ['Food', 'Transport', 'Bills', 'Books', 'Other'];

  // Editing state (null when adding, contains expense when editing)
  Expense? editingExpense;

  @override
  void initState() {
    super.initState();
    // Default today's date
    dateController.text = _formatDate(DateTime.now());
    // Load persisted expenses on startup
    loadExpenses();
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  // 1. Local Persistence: Load saved expenses from SharedPreferences
  Future<void> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? expenseJsonList = prefs.getStringList('saved_expenses');

    if (expenseJsonList != null) {
      List<Expense> loadedList = [];
      for (String item in expenseJsonList) {
        Map<String, dynamic> map = jsonDecode(item);
        loadedList.add(Expense.fromMap(map));
      }
      setState(() {
        expenses = loadedList;
      });
    }
  }

  // 2. Local Persistence: Save current expense list to SharedPreferences
  Future<void> saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> expenseJsonList = [];
    for (Expense exp in expenses) {
      expenseJsonList.add(jsonEncode(exp.toMap()));
    }
    await prefs.setStringList('saved_expenses', expenseJsonList);
  }

  // Calculate total expenditure using a simple loop
  double calculateTotal() {
    double total = 0.0;
    for (int i = 0; i < expenses.length; i++) {
      total = total + expenses[i].amount;
    }
    return total;
  }

  // CRUD Operation: Add or Update an Expense
  void saveOrUpdateExpense() {
    String amountText = amountController.text.trim();
    String descText = descriptionController.text.trim();
    String dateText = dateController.text.trim();

    double? amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid positive amount.')),
      );
      return;
    }

    if (descText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a description.')),
      );
      return;
    }

    setState(() {
      if (editingExpense == null) {
        // ADD NEW EXPENSE
        Expense newExp = Expense(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          amount: amount,
          category: selectedCategory,
          description: descText,
          date: dateText.isEmpty ? _formatDate(DateTime.now()) : dateText,
        );
        expenses.add(newExp);
      } else {
        // UPDATE EXISTING EXPENSE
        editingExpense!.amount = amount;
        editingExpense!.category = selectedCategory;
        editingExpense!.description = descText;
        editingExpense!.date = dateText.isEmpty ? _formatDate(DateTime.now()) : dateText;
        editingExpense = null; // Clear edit mode
      }
    });

    // Clear form inputs
    amountController.clear();
    descriptionController.clear();
    dateController.text = _formatDate(DateTime.now());

    // Persist changes
    saveExpenses();
  }

  // CRUD Operation: Delete an Expense
  void deleteExpense(String id) {
    setState(() {
      expenses.removeWhere((item) => item.id == id);
      if (editingExpense != null && editingExpense!.id == id) {
        editingExpense = null;
        amountController.clear();
        descriptionController.clear();
      }
    });
    saveExpenses();
  }

  // Prepare form for editing
  void startEditing(Expense expense) {
    setState(() {
      editingExpense = expense;
      amountController.text = expense.amount.toString();
      descriptionController.text = expense.description;
      dateController.text = expense.date;
      selectedCategory = expense.category;
    });
  }

  void cancelEditing() {
    setState(() {
      editingExpense = null;
      amountController.clear();
      descriptionController.clear();
      dateController.text = _formatDate(DateTime.now());
    });
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Expense Manager'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Total expenditure overview card
          Card(
            key: const Key('totalCard'),
            margin: const EdgeInsets.all(12.0),
            color: Colors.red.shade50,
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Expenditure:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Rs. ${calculateTotal().toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Add / Edit Expense Form in a collapsible or padded Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      editingExpense == null ? 'Add New Expense' : 'Edit Expense',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Amount Field
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: const Key('amountInput'),
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount (Rs)',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Category Dropdown
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            key: const Key('categoryInput'),
                            value: selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                            items: categories.map((cat) {
                              return DropdownMenuItem(value: cat, child: Text(cat));
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                selectedCategory = val!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Description Field
                        Expanded(
                          flex: 3,
                          child: TextField(
                            key: const Key('descInput'),
                            controller: descriptionController,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Date Field
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: const Key('dateInput'),
                            controller: dateController,
                            decoration: const InputDecoration(
                              labelText: 'Date',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const Key('saveExpenseButton'),
                            onPressed: saveOrUpdateExpense,
                            icon: Icon(editingExpense == null ? Icons.add : Icons.check),
                            label: Text(editingExpense == null ? 'Add Expense' : 'Update Expense'),
                          ),
                        ),
                        if (editingExpense != null) ...[
                          const SizedBox(width: 8),
                          OutlinedButton(
                            key: const Key('cancelEditButton'),
                            onPressed: cancelEditing,
                            child: const Text('Cancel'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ListView displaying all expenses
          Expanded(
            child: expenses.isEmpty
                ? const Center(
                    child: Text(
                      'No expenses added yet.\nAdd an expense above to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    key: const Key('expensesListView'),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final exp = expenses[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.shade100,
                            child: Text(
                              exp.category.substring(0, 1),
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade900),
                            ),
                          ),
                          title: Text(
                            exp.description,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${exp.category} • ${exp.date}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Rs. ${exp.amount.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              IconButton(
                                key: Key('editBtn_${exp.id}'),
                                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                                onPressed: () => startEditing(exp),
                              ),
                              IconButton(
                                key: Key('delBtn_${exp.id}'),
                                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                onPressed: () => deleteExpense(exp.id),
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

