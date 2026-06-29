import 'package:flutter/material.dart';
import 'package:personal_budget/presentation/pages/dashboard/dashboard_page.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
      ),
      body: const Center(
        child: Text('Transaction history with filtering & search'),
      ),
    );
  }
}
