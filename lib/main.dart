import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:personal_budget/presentation/theme/app_theme.dart';
import 'package:personal_budget/presentation/pages/dashboard/dashboard_page.dart';
import 'package:personal_budget/presentation/pages/transactions/transactions_page.dart';
import 'package:personal_budget/presentation/pages/reports/reports_page.dart';
import 'package:personal_budget/presentation/pages/settings/settings_page.dart';
import 'package:personal_budget/presentation/bloc/transaction_bloc.dart';
import 'package:personal_budget/presentation/bloc/profile_bloc.dart';
import 'package:personal_budget/domain/usecases/transaction_usecases.dart';
import 'package:personal_budget/data/datasources/local/local_storage_service.dart';
import 'package:personal_budget/data/models/database_schema.dart';
import 'package:personal_budget/data/repositories/local_repositories.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localStorageService = LocalStorageService();
  await localStorageService.init();

  final transactionsBox = Hive.box(DbBoxNames.transactions);
  final profilesBox = Hive.box(DbBoxNames.profiles);

  final transactionRepo = TransactionRepositoryImpl(transactionsBox);
  final profileRepo = ProfileRepositoryImpl(profilesBox);

  final filterUseCase = FilteredTransactionsUseCase(transactionRepo);
  final cashFlowUseCase = CashFlowUseCase(transactionRepo);

  runApp(MainApp(
    transactionBloc: TransactionBloc(filterUseCase, cashFlowUseCase),
    profileBloc: ProfileBloc(profileRepo),
  ));
}

class MainApp extends StatelessWidget {
  final TransactionBloc transactionBloc;
  final ProfileBloc profileBloc;

  const MainApp({
    super.key,
    required this.transactionBloc,
    required this.profileBloc,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: transactionBloc),
        BlocProvider.value(value: profileBloc),
      ],
      child: MaterialApp(
        title: 'BudgetFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: const AppShell(),
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    TransactionsPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_outlined),
            selectedIcon: Icon(Icons.swap_horiz),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
