import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/settings_service.dart';
import '../services/biometric_service.dart';
import '../services/export_service.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';
import 'category_management_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late Future<bool> _biometricSupportFuture;

  @override
  void initState() {
    super.initState();
    _biometricSupportFuture = ref.read(biometricServiceProvider).isDeviceSupported();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final currency = ref.watch(currencyProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        top: false, // SliverAppBar handles top
        bottom: true, // We want safe area at bottom
        child: CustomScrollView(
          slivers: [
            // Premium App Bar
            SliverAppBar.medium(
              title: Text(AppLocalizations.of(context)?.translate('settings_title') ?? 'Settings'),
              expandedHeight: 100,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary.withOpacity(0.1),
                        colorScheme.secondary.withOpacity(0.05),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ═══════════════════════════════════════════════════════════
                  // APPEARANCE SECTION
                  // ═══════════════════════════════════════════════════════════
                  _buildSectionHeader(context, AppLocalizations.of(context)?.translate('appearance') ?? 'Appearance', Icons.palette),
                  const SizedBox(height: 8),
                  
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.brightness_6,
                    iconColor: AppTheme.primaryColor,
                    title: AppLocalizations.of(context)?.translate('theme_title') ?? 'Theme',
                    subtitle: themeMode == ThemeMode.system 
                        ? (AppLocalizations.of(context)?.translate('theme_system') ?? 'System')
                        : (themeMode == ThemeMode.dark ? (AppLocalizations.of(context)?.translate('theme_dark') ?? 'Dark') : (AppLocalizations.of(context)?.translate('theme_light') ?? 'Light')),
                    onTap: () => _showThemeDialog(context, ref, themeMode),
                    index: 0,
                  ),
                  
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.currency_exchange,
                    iconColor: AppTheme.secondaryColor,
                    title: AppLocalizations.of(context)?.translate('base_currency') ?? 'Base Currency',
                    subtitle: currency,
                    onTap: () => _showCurrencyDialog(context, ref, currency),
                    index: 1,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // ═══════════════════════════════════════════════════════════
                  // DATA SECTION
                  // ═══════════════════════════════════════════════════════════
                  _buildSectionHeader(context, AppLocalizations.of(context)?.translate('data') ?? 'Data', Icons.folder_outlined),
                  const SizedBox(height: 8),
                  
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.category,
                    iconColor: AppTheme.tertiaryColor,
                    title: AppLocalizations.of(context)?.translate('manage_categories') ?? 'Manage Categories',
                    subtitle: AppLocalizations.of(context)?.translate('manage_categories_subtitle') ?? 'Customize categories',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryManagementScreen())),
                    index: 2,
                  ),
                  
                  _buildSettingsTile(
                    context: context,
                    icon: Icons.file_download,
                    iconColor: AppTheme.infoColor,
                    title: AppLocalizations.of(context)?.translate('export_data') ?? 'Export Data',
                    subtitle: AppLocalizations.of(context)?.translate('export_subtitle') ?? 'PDF / CSV',
                    onTap: () => _showExportDialog(context, ref),
                    index: 3,
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // ═══════════════════════════════════════════════════════════
                  // SECURITY SECTION
                  // ═══════════════════════════════════════════════════════════
                  _buildSectionHeader(context, AppLocalizations.of(context)?.translate('security') ?? 'Security', Icons.security),
                  const SizedBox(height: 8),
                  
                  FutureBuilder<bool>(
                    future: _biometricSupportFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data == true) {
                        return Consumer(
                          builder: (context, ref, _) {
                            final useBiometrics = ref.watch(biometricsEnabledProvider);
                            return _buildSwitchTile(
                              context: context,
                              icon: Icons.fingerprint,
                              iconColor: AppTheme.accentPurple,
                              title: AppLocalizations.of(context)?.translate('biometrics_title') ?? 'Use Biometrics',
                              subtitle: AppLocalizations.of(context)?.translate('biometrics_subtitle') ?? 'Secure app with Fingerprint/FaceID',
                              value: useBiometrics,
                              onChanged: (val) async {
                                if (val) {
                                  final success = await ref.read(biometricServiceProvider).authenticate();
                                  if (success) {
                                    ref.read(biometricsEnabledProvider.notifier).setEnabled(true);
                                  }
                                } else {
                                  ref.read(biometricsEnabledProvider.notifier).setEnabled(false);
                                }
                              },
                              index: 4,
                            );
                          }
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // App Info & Developer Footer
                  Center(
                    child: Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)?.translate('app_name') ?? 'My Spend Atlas',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)?.translate('app_version') ?? 'Version 2.0.0',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white54 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 300.ms).fadeIn(),
                  
                  const SizedBox(height: 16),
                  
                  // Developer Footer with LinkedIn
                  GestureDetector(
                    onTap: () async {
                      final Uri url = Uri.parse('https://www.linkedin.com/in/mark-nader-kamel/');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF7C3AED).withOpacity(0.1),
                            const Color(0xFF06B6D4).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF7C3AED).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A66C2).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.code,
                              color: Color(0xFF0A66C2),
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)?.translate('developed_by') ?? 'Developed By',
                                style: TextStyle(fontSize: 10, color: isDark ? Colors.white54 : Colors.grey),
                              ),
                              Row(
                                children: [
                                  Text(
                                    AppLocalizations.of(context)?.translate('developer_name') ?? 'Mark Nader',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF7C3AED),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.open_in_new,
                                    size: 12,
                                    color: isDark ? Colors.white38 : Colors.grey[500],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1),
                  
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    ).animate().fadeIn().slideX(begin: -0.05);
  }
  
  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: isDark ? Colors.white30 : Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.05);
  }
  
  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required int index,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: iconColor,
            ),
          ],
        ),
      ),
    ).animate(delay: (index * 50).ms).fadeIn().slideX(begin: 0.05);
  }

  void _showExportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context)?.translate('export_dialog_title') ?? 'Export'),
        children: [
          SimpleDialogOption(
            onPressed: () async {
               Navigator.pop(context); // Close dialog first
               // In a real app show loading indicator
               await ref.read(exportServiceProvider).generateAndShareMonthlyReport(DateTime.now());
            },
            child: Text(AppLocalizations.of(context)?.translate('export_monthly_pdf') ?? 'Monthly Report (PDF)'),
          ),
           SimpleDialogOption(
            onPressed: () async {
               Navigator.pop(context);
               await ref.read(exportServiceProvider).exportExpensesToCSV();
            },
            child: Text(AppLocalizations.of(context)?.translate('export_expenses_csv') ?? 'Export Expenses (CSV)'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref, ThemeMode current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)?.translate('select_theme') ?? 'Select Theme',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...ThemeMode.values.map((mode) {
                final isSelected = mode == current;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3) : null,
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected ? Border.all(color: Theme.of(context).colorScheme.primary) : null,
                  ),
                  child: ListTile(
                    leading: Icon(
                      mode == ThemeMode.system ? Icons.brightness_auto : (mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode),
                      color: isSelected ? Theme.of(context).colorScheme.primary : null,
                    ),
                    title: Text(
                      mode == ThemeMode.system 
                          ? (AppLocalizations.of(context)?.translate('theme_system') ?? 'System')
                          : (mode == ThemeMode.dark 
                              ? (AppLocalizations.of(context)?.translate('theme_dark') ?? 'Dark') 
                              : (AppLocalizations.of(context)?.translate('theme_light') ?? 'Light')),
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Theme.of(context).colorScheme.primary : null,
                      ),
                    ),
                    trailing: isSelected ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
                    onTap: () {
                      ref.read(themeModeProvider.notifier).setMode(mode);
                      Navigator.pop(context);
                    },
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context, WidgetRef ref, String current) {
    final currencies = ['EGP', 'USD', 'EUR', 'SAR', 'AED'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(
              AppLocalizations.of(context)?.translate('select_currency') ?? 'Select Currency',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: currencies.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final c = currencies[index];
                  final isSelected = c == current;
                  return Container(
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3) : null,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: Theme.of(context).colorScheme.primary) : null,
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      title: Text(c),
                      trailing: isSelected ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary) : null,
                      onTap: () {
                        ref.read(currencyProvider.notifier).setCurrency(c);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
