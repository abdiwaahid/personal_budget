import 'package:flutter/material.dart';
import 'package:personal_budget/presentation/pages/dashboard/dashboard_page.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
      ),
      body: const Center(
        child: Text('Spending charts & insights'),
      ),
    );
  }
}
