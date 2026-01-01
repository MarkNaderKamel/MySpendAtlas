import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'freelance_screen.dart';
import 'debts_screen.dart';
import 'savings_screen.dart';
import 'goals_screen.dart';
import 'settings_screen.dart';
import 'reports_screen.dart';
import 'financial_health_screen.dart';
import 'debt_strategy_screen.dart';
import 'net_worth_screen.dart';
import '../l10n/app_localizations.dart';
import 'ai_advisor_screen.dart';
import 'subscription_screen.dart';
import 'achievements_screen.dart';
import 'receipt_scanner_screen.dart';
import 'bybit_card_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/settings_service.dart';
import '../utils/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Premium Gradient Header
          SliverAppBar.medium(
            title: Text(
              AppLocalizations.of(context)?.translate('nav_more') ?? 'More',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            expandedHeight: 100,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.premiumGradient,
              ),
            ),
            actions: [
              // Language Toggle
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      locale.languageCode == 'ar' ? 'EN' : 'عربي',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  onPressed: () {
                    ref.read(localeProvider.notifier).setLocale(
                      Locale(locale.languageCode == 'ar' ? 'en' : 'ar'),
                    );
                  },
                ),
              ),
            ],
          ),

          // Quick Actions Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    AppLocalizations.of(context)?.translate('quick_actions') ?? 'Quick Actions',
                    Icons.flash_on,
                    const Color(0xFFF59E0B),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          AppLocalizations.of(context)?.translate('scan_receipt') ?? 'Scan',
                          Icons.document_scanner,
                          const Color(0xFF10B981),
                          const ReceiptScannerScreen(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          AppLocalizations.of(context)?.translate('ai_advisor') ?? 'AI',
                          Icons.auto_awesome,
                          const Color(0xFF7C3AED),
                          const AiAdvisorScreen(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          AppLocalizations.of(context)?.translate('achievements') ?? 'Badges',
                          Icons.emoji_events,
                          const Color(0xFFF59E0B),
                          const AchievementsScreen(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          AppLocalizations.of(context)?.translate('reports') ?? 'Reports',
                          Icons.bar_chart,
                          const Color(0xFF06B6D4),
                          const ReportsScreen(),
                        ),
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: 0.1),
                ],
              ),
            ),
          ),

          // Analytics & Insights Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    AppLocalizations.of(context)?.translate('analytics') ?? 'Analytics & Insights',
                    Icons.insights,
                    const Color(0xFF7C3AED),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              delegate: SliverChildListDelegate([
                _buildGridCard(
                  context,
                  AppLocalizations.of(context)?.translate('financial_health') ?? 'Health Score',
                  Icons.favorite,
                  const Color(0xFFF43F5E),
                  const FinancialHealthScreen(),
                  0,
                ),
                _buildGridCard(
                  context,
                  AppLocalizations.of(context)?.translate('net_worth') ?? 'Net Worth',
                  Icons.account_balance_wallet,
                  const Color(0xFF10B981),
                  const NetWorthScreen(),
                  1,
                ),
                _buildGridCard(
                  context,
                  AppLocalizations.of(context)?.translate('subscriptions') ?? 'Subscriptions',
                  Icons.subscriptions,
                  const Color(0xFF7C3AED),
                  const SubscriptionScreen(),
                  2,
                ),
                _buildGridCard(
                  context,
                  AppLocalizations.of(context)?.translate('debts') ?? 'Debt Strategy',
                  Icons.trending_down,
                  const Color(0xFFF59E0B),
                  const DebtStrategyScreen(),
                  3,
                ),
              ]),
            ),
          ),

          // Money Management Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    AppLocalizations.of(context)?.translate('money_management') ?? 'Money Management',
                    Icons.account_balance,
                    const Color(0xFF06B6D4),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildListItem(
                context,
                AppLocalizations.of(context)?.translate('debts') ?? 'Debts & Obligations',
                AppLocalizations.of(context)?.translate('payoff_plan') ?? 'Track & Pay Off',
                Icons.money_off,
                const Color(0xFFF43F5E),
                const DebtsScreen(),
                0,
              ),
              _buildListItem(
                context,
                AppLocalizations.of(context)?.translate('savings_log') ?? 'Savings',
                AppLocalizations.of(context)?.translate('track_savings') ?? 'Track Your Savings',
                Icons.savings,
                const Color(0xFF10B981),
                const SavingsScreen(),
                1,
              ),
              _buildListItem(
                context,
                AppLocalizations.of(context)?.translate('future_plans') ?? 'Goals',
                AppLocalizations.of(context)?.translate('goals_dreams') ?? 'Dreams & Milestones',
                Icons.flag,
                const Color(0xFFF59E0B),
                const GoalsScreen(),
                2,
              ),
              _buildListItem(
                context,
                AppLocalizations.of(context)?.translate('freelance_work') ?? 'Freelance',
                AppLocalizations.of(context)?.translate('income_projects') ?? 'Projects & Income',
                Icons.work,
                const Color(0xFF06B6D4),
                const FreelanceScreen(),
                3,
              ),
              _buildListItem(
                context,
                AppLocalizations.of(context)?.translate('bybit_card') ?? 'Bybit Card',
                AppLocalizations.of(context)?.translate('bybit_card_subtitle') ?? 'Track shared card expenses',
                Icons.credit_card,
                const Color(0xFFF7931A),
                const BybitCardScreen(),
                4,
              ),
            ]),
          ),

          // Settings Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(
                    context,
                    AppLocalizations.of(context)?.translate('settings') ?? 'Settings',
                    Icons.settings,
                    Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingsCard(context, ref, locale),
                ],
              ),
            ),
          ),

          // Developer Footer
          SliverToBoxAdapter(
            child: _buildDeveloperFooter(context),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)), // Bottom padding for NavigationBar
        ],
      ),
    );
  }

  Widget _buildDeveloperFooter(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final Uri url = Uri.parse('https://www.linkedin.com/in/mark-nader-kamel/');
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF7C3AED).withOpacity(0.1),
              const Color(0xFF06B6D4).withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF7C3AED).withOpacity(0.2),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0A66C2).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.code,
                color: Color(0xFF0A66C2),
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)?.translate('developed_by') ?? 'Developed By',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)?.translate('developer_name') ?? 'Mark Nader',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.open_in_new,
                      size: 14,
                      color: Colors.grey[500],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.7)],
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.05);
  }

  Widget _buildQuickAction(BuildContext context, String label, IconData icon, Color color, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, String title, IconData icon, Color color, Widget page, int index) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.15),
              color.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 14, color: color),
              ],
            ),
          ],
        ),
      ),
    ).animate(delay: (index * 50).ms).fadeIn().scale(begin: const Offset(0.95, 0.95));
  }

  Widget _buildListItem(BuildContext context, String title, String subtitle, IconData icon, Color color, Widget page, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        trailing: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.arrow_forward_ios, size: 12, color: color),
        ),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      ),
    ).animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.03);
  }

  Widget _buildSettingsCard(BuildContext context, WidgetRef ref, Locale locale) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.language, color: Color(0xFF7C3AED)),
            ),
            title: Text(AppLocalizations.of(context)?.translate('language') ?? 'Language'),
            subtitle: Text(locale.languageCode == 'ar' ? 'العربية' : 'English'),
            trailing: Switch(
              value: locale.languageCode == 'en',
              activeColor: const Color(0xFF7C3AED),
              onChanged: (val) {
                ref.read(localeProvider.notifier).setLocale(Locale(val ? 'en' : 'ar'));
              },
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.settings, color: Colors.grey),
            ),
            title: Text(AppLocalizations.of(context)?.translate('settings') ?? 'Settings'),
            subtitle: Text(AppLocalizations.of(context)?.translate('app_preferences') ?? 'App Preferences'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.05);
  }
}
