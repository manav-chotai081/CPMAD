import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BudgetPlannerScreen extends StatefulWidget {
  const BudgetPlannerScreen({super.key});

  @override
  State<BudgetPlannerScreen> createState() => _BudgetPlannerScreenState();
}

class _BudgetPlannerScreenState extends State<BudgetPlannerScreen> {
  // Categories and their budgets & actual spends
  final List<String> categories = ['Food', 'Transport', 'Shopping', 'Bills'];

  Map<String, double> budgets = {
    'Food': 5000.0,
    'Transport': 2000.0,
    'Shopping': 3000.0,
    'Bills': 2500.0,
  };

  Map<String, double> expenses = {
    'Food': 3200.0,
    'Transport': 1800.0,
    'Shopping': 3500.0,
    'Bills': 2100.0,
  };

  final TextEditingController budgetInputController = TextEditingController();
  String selectedCategory = 'Food';

  @override
  void initState() {
    super.initState();
    loadBudgets();
  }

  // Load budgets from SharedPreferences
  Future<void> loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    for (String cat in categories) {
      double? saved = prefs.getDouble('budget_$cat');
      if (saved != null) {
        budgets[cat] = saved;
      }
    }
    setState(() {});
  }

  // Save budget to SharedPreferences
  Future<void> setCategoryBudget() async {
    double? val = double.tryParse(budgetInputController.text.trim());
    if (val == null || val <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid budget amount.')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('budget_$selectedCategory', val);

    setState(() {
      budgets[selectedCategory] = val;
    });

    budgetInputController.clear();
  }

  // Find the highest expense category
  String getHighestExpenseCategory() {
    String highestCategory = categories.first;
    double maxSpent = expenses[highestCategory] ?? 0.0;

    for (String cat in categories) {
      double spent = expenses[cat] ?? 0.0;
      if (spent > maxSpent) {
        maxSpent = spent;
        highestCategory = cat;
      }
    }
    return highestCategory;
  }

  @override
  void dispose() {
    budgetInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String topCategory = getHighestExpenseCategory();
    double topCategoryExpense = expenses[topCategory] ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Budget Planner'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Highest Spending Alert Card
            Card(
              key: const Key('highestSpendingCard'),
              color: Colors.amber.shade100,
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Highest Expense Category',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            '$topCategory: Rs. ${topCategoryExpense.toStringAsFixed(2)}',
                            key: const Key('highestCategoryText'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Form to update monthly budget
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Define Monthly Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: const Key('categorySelectDropdown'),
                            value: selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const Key('budgetAmountField'),
                            controller: budgetInputController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Budget (Rs)',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        key: const Key('setBudgetButton'),
                        onPressed: setCategoryBudget,
                        child: const Text('Update Budget'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Category-wise Breakdown Cards
            const Text('Category-wise Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            for (String cat in categories) ...[
              Builder(
                builder: (context) {
                  double budget = budgets[cat] ?? 0.0;
                  double spent = expenses[cat] ?? 0.0;
                  bool isOverBudget = spent > budget;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(
                                isOverBudget ? 'Over Budget!' : 'Within Budget',
                                style: TextStyle(
                                  color: isOverBudget ? Colors.red : Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Budget: Rs. ${budget.toStringAsFixed(0)}'),
                              Text('Spent: Rs. ${spent.toStringAsFixed(0)}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

