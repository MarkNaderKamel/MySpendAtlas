import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../l10n/app_localizations.dart';
import 'dashboard_screen.dart';
import 'budget_screen.dart';
import 'expenses_screen.dart';
import 'investment_screen.dart';
import 'more_screen.dart'; // We'll create this
import '../widgets/sheets/add_transaction_sheet.dart';
import '../widgets/sheets/add_investment_sheet.dart';
import '../providers/general_providers.dart';
import '../services/net_worth_service.dart';
import '../services/notification_service.dart';
import '../widgets/premium_buttons.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const BudgetScreen(),
    const ExpensesScreen(),
    const InvestmentScreen(),
    const MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Log Net Worth on App Start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndLogNetWorth();
    });
  }

  void _checkAndLogNetWorth() {
    final investments = ref.read(investmentListProvider);
    final savings = ref.read(savingsListProvider);
    final debts = ref.read(debtListProvider);

    final totalAssets = investments.fold(0.0, (sum, i) => sum + i.currentValue) +
                        savings.fold(0.0, (sum, s) => sum + s.amount);
    final totalLiabilities = debts.fold(0.0, (sum, d) => sum + d.remainingAmount);

    ref.read(netWorthProvider.notifier).logSnapshot(totalAssets, totalLiabilities);
    
    // Check for upcoming bills
    ref.read(notificationServiceProvider).checkUpcomingUnpaidBills();
  }

  @override
  Widget build(BuildContext context) {
    // Use _selectedIndex for the body, as it's the active screen
    // The floating action button logic still relies on the provider's state
    final providerSelectedIndex = ref.watch(mainScreenIndexProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false, // NavigationBar handles bottom SafeArea
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex, // Use _selectedIndex here
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          ref.read(mainScreenIndexProvider.notifier).state = index;
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: AppLocalizations.of(context)?.translate('nav_home') ?? 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline), // Changed icon
            selectedIcon: const Icon(Icons.pie_chart), // Changed icon
            label: AppLocalizations.of(context)?.translate('nav_budget') ?? 'Budget',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: AppLocalizations.of(context)?.translate('nav_expenses') ?? 'Expenses',
          ),
          NavigationDestination(
            icon: const Icon(Icons.trending_up), 
            label: AppLocalizations.of(context)?.translate('nav_investment') ?? 'Invest', // Removed selectedIcon
          ),
          NavigationDestination(
             icon: const Icon(Icons.grid_view), // Changed icon
             label: AppLocalizations.of(context)?.translate('nav_more') ?? 'More', // Removed selectedIcon
          ),
        ],
      ),
      // Only show shared FAB on Dashboard - other screens have their own FABs
      floatingActionButton: providerSelectedIndex == 0
          ? GradientFloatingActionButton(
              onPressed: () => _showQuickActionMenu(context),
              icon: const Icon(Icons.add),
            ).animate().scale(duration: 200.ms) 
          : null,
    );
  }

  void _showQuickActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long), 
                  title: Text(AppLocalizations.of(context)?.translate('add_transaction') ?? 'Add Transaction'), 
                  subtitle: Text(AppLocalizations.of(context)?.translate('new_transaction_subtitle') ?? 'New Income or Expense'),
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (context) => const AddTransactionSheet(), // Direct Open
                    );
                  }
                ),
                ListTile(
                  leading: const Icon(Icons.trending_up), 
                  title: Text(AppLocalizations.of(context)?.translate('add_investment') ?? 'Add Investment'), 
                  subtitle: Text(AppLocalizations.of(context)?.translate('new_asset_subtitle') ?? 'New Asset in Portfolio'),
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (context) => const AddInvestmentSheet(),
                    );
                  }
                ),
                ListTile(
                  leading: const Icon(Icons.money_off), 
                  title: Text(AppLocalizations.of(context)?.translate('add_debt') ?? 'Add Debt'), 
                  subtitle: Text(AppLocalizations.of(context)?.translate('add_debt_subtitle') ?? 'Track a new debt'),
                  onTap: () {
                    Navigator.pop(context);
                     // Push DebtsScreen directly or navigate
                     Navigator.push(context, MaterialPageRoute(builder: (_) => const MoreScreen()));
                  }
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
