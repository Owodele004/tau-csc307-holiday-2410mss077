
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SpendWiseApp());
}

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SpendWise',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}

// TRANSACTION MODEL

class Transaction {
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime date;

  Transaction({
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      type: json['type'],
      category: json['category'],
      date: DateTime.parse(json['date']),
    );
  }
}

// DASHBOARD SCREEN

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<Transaction> transactions = [];

  int selectedIndex = 0;
  String selectedFilter = 'All';
  String selectedCategoryFilter = 'All';

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  // LOAD SAVED TRANSACTIONS

  Future<void> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTransactions = prefs.getString('transactions');

    if (savedTransactions == null) return;

    try {
      final List<dynamic> decodedData = jsonDecode(savedTransactions);

      final loadedTransactions = decodedData.map((item) {
        return Transaction.fromJson(
          item as Map<String, dynamic>,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        transactions.addAll(loadedTransactions);
      });
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  // SAVE TRANSACTIONS

  Future<void> saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      transactions.map((transaction) => transaction.toJson()).toList(),
    );

    await prefs.setString('transactions', encodedData);
  }

  // CALCULATE TOTALS

  double get totalIncome {
    return transactions
        .where((t) => t.type == 'Income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return transactions
        .where((t) => t.type == 'Expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalBalance => totalIncome - totalExpenses;

  String money(double amount) {
    return '₦${amount.toStringAsFixed(2)}';
  }

  // ADD TRANSACTION

  Future<void> addTransaction() async {
    final result = await showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => const AddTransactionForm(),
    );

    if (result != null) {
      setState(() {
        transactions.insert(0, result);
      });

      await saveTransactions();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transaction added successfully!'),
        ),
      );
    }
  }

  // DELETE TRANSACTION WITH UNDO

  Future<void> deleteTransaction(int index) async {
    if (index < 0 || index >= transactions.length) return;

    final deletedTransaction = transactions[index];

    setState(() {
      transactions.removeAt(index);
    });

    await saveTransactions();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedTransaction.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              final restoreIndex = index > transactions.length
                  ? transactions.length
                  : index;

              transactions.insert(restoreIndex, deletedTransaction);
            });

            saveTransactions();
          },
        ),
      ),
    );
  }

  // CATEGORY ICONS

  IconData categoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_bus;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Bills':
        return Icons.receipt;
      case 'Salary':
        return Icons.work;
      default:
        return Icons.category;
    }
  }

  // CATEGORY COLORS

  Color categoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transport':
        return Colors.blue;
      case 'Shopping':
        return Colors.purple;
      case 'Bills':
        return Colors.red;
      case 'Salary':
        return Colors.green;
      default:
        return Colors.teal;
    }
  }

  // TRANSACTION TILE

  Widget transactionTile(
      Transaction transaction, {
        bool showDelete = false,
        VoidCallback? onDelete,
      }) {
    final isIncome = transaction.type == 'Income';

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: categoryColor(transaction.category)
              .withValues(alpha: 0.12),
          child: Icon(
            categoryIcon(transaction.category),
            color: categoryColor(transaction.category),
          ),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${transaction.category} • '
              '${transaction.date.day}/${transaction.date.month}/${transaction.date.year}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${isIncome ? '+' : '-'}${money(transaction.amount)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isIncome ? Colors.green : Colors.red,
              ),
            ),
            if (showDelete)
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }

  // HOME DASHBOARD

  Widget dashboardBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome back!',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 5),
          const Text(
            'Your financial overview',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // BALANCE CARD

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 10),
                Text(
                  money(totalBalance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // INCOME AND EXPENSE CARDS

          Row(
            children: [
              Expanded(
                child: summaryCard(
                  'Income',
                  money(totalIncome),
                  Icons.arrow_downward,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: summaryCard(
                  'Expenses',
                  money(totalExpenses),
                  Icons.arrow_upward,
                  Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          if (transactions.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 45,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No transactions yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Tap + to add your first transaction.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            ...transactions.take(5).map(
                  (transaction) => transactionTile(transaction),
            ),
        ],
      ),
    );
  }

  // TRANSACTION HISTORY SCREEN

  Widget transactionHistoryScreen() {
    final filteredTransactions = transactions.where((transaction) {
      final matchesType = selectedFilter == 'All' ||
          transaction.type == selectedFilter;

      final matchesCategory = selectedCategoryFilter == 'All' ||
          transaction.category == selectedCategoryFilter;

      return matchesType && matchesCategory;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manage all your transactions',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 18),

              // FILTER BUTTONS

              // TYPE FILTERS

              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: ['All', 'Income', 'Expense'].map((filter) {
                  return ChoiceChip(
                    label: Text(filter),
                    selected: selectedFilter == filter,
                    onSelected: (selected) {
                      setState(() {
                        selectedFilter = filter;
                      });
                    },
                    selectedColor: const Color(0xFFDBEAFE),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

// CATEGORY FILTERS

              const Text(
                'Filter by category',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'All',
                  'Food',
                  'Transport',
                  'Shopping',
                  'Bills',
                  'Salary',
                  'Other',
                ].map((category) {
                  return ChoiceChip(
                    label: Text(category),
                    selected: selectedCategoryFilter == category,
                    onSelected: (selected) {
                      setState(() {
                        selectedCategoryFilter = category;
                      });
                    },
                    selectedColor: const Color(0xFFDBEAFE),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        // TRANSACTION LIST

        Expanded(
          child: filteredTransactions.isEmpty
              ? const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 55,
                  color: Colors.grey,
                ),
                SizedBox(height: 12),
                Text(
                  'No transactions found.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: filteredTransactions.length,
            itemBuilder: (context, index) {
              final transaction = filteredTransactions[index];

              final originalIndex =
              transactions.indexOf(transaction);

              // SWIPE TO DELETE WITH UNDO

              return Dismissible(
                key: ValueKey(transaction),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                onDismissed: (direction) {
                  deleteTransaction(originalIndex);
                },
                child: transactionTile(
                  transaction,
                  showDelete: true,
                  onDelete: () {
                    deleteTransaction(originalIndex);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // SUMMARY CARD

  Widget summaryCard(
      String title,
      String amount,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 5),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FB),
        title: Text(
          selectedIndex == 0 ? 'SpendWise' : 'Transaction History',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Color(0xFFDBEAFE),
              child: Icon(Icons.person, color: Color(0xFF2563EB)),
            ),
          ),
        ],
      ),

      body: selectedIndex == 0
          ? dashboardBody()
          : transactionHistoryScreen(),

      floatingActionButton: FloatingActionButton(
        onPressed: addTransaction,
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: const Color(0xFF2563EB),
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
        ],
      ),
    );
  }
}

// ADD TRANSACTION FORM

class AddTransactionForm extends StatefulWidget {
  const AddTransactionForm({super.key});

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final amountController = TextEditingController();

  String selectedType = 'Expense';
  String selectedCategory = 'Food';
  DateTime selectedDate = DateTime.now();

  final List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Salary',
    'Other',
  ];

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // DATE PICKER

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // SAVE TRANSACTION

  void saveTransaction() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(amountController.text.trim());

    if (amount == null || amount <= 0) return;

    final transaction = Transaction(
      title: titleController.text.trim(),
      amount: amount,
      type: selectedType,
      category: selectedCategory,
      date: selectedDate,
    );

    Navigator.pop(context, transaction);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Transaction',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Transaction Title',
                  hintText: 'e.g. Grocery shopping',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a transaction title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (₦)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments),
                ),
                validator: (value) {
                  final amount = double.tryParse(value ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Enter a valid amount greater than zero';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Transaction Type',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: ['Income', 'Expense'].map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedType = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              const Text(
                'Category',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: chooseDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Text('Save Transaction'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
