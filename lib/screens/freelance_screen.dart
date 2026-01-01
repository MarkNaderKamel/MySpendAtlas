import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/freelance_project.dart';
import '../l10n/app_localizations.dart'; // import
import '../providers/general_providers.dart';
import '../services/universal_transaction_service.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/animated_widgets.dart';
import '../widgets/premium_buttons.dart';
import '../widgets/premium_dialog.dart';

class FreelanceScreen extends ConsumerStatefulWidget {
  const FreelanceScreen({super.key});

  @override
  ConsumerState<FreelanceScreen> createState() => _FreelanceScreenState();
}

class _FreelanceScreenState extends ConsumerState<FreelanceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(freelanceListProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Filter Lists
    final activeProjects = projects.where((p) => p.remainingAmount > 0).toList();
    final completedProjects = projects.where((p) => p.remainingAmount <= 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.translate('freelance_title') ?? 'Projects & Freelance'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: AppLocalizations.of(context)?.translate('tab_active') ?? 'Active'),
            Tab(text: AppLocalizations.of(context)?.translate('tab_completed') ?? 'Completed'),
            Tab(text: AppLocalizations.of(context)?.translate('tab_all') ?? 'All'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildProjectList(activeProjects, isActive: true),
            _buildProjectList(completedProjects, isActive: false),
            _buildProjectList(projects, isActive: false),
          ],
        ),
      ),
      floatingActionButton: GradientFloatingActionButton(
        onPressed: () => _showEditDialog(context, null),
        icon: const Icon(Icons.add),
        label: null, // Icon only for this one? Or "Add Project"
      ),
    );
  }

  Widget _buildProjectList(List<FreelanceProject> projects, {required bool isActive}) {
    if (projects.isEmpty) {
      return EmptyStateWidget(
        message: isActive 
            ? (AppLocalizations.of(context)?.translate('no_active_projects') ?? 'No active projects')
            : (AppLocalizations.of(context)?.translate('no_projects') ?? 'No projects'),
        icon: Icons.work_outline,
        actionLabel: isActive ? (AppLocalizations.of(context)?.translate('add_new_project') ?? 'Add New Project') : null,
        onAction: isActive ? () => _showEditDialog(context, null) : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return _buildProjectCard(project).animate().fadeIn().slideY(begin: 0.1, delay: (index * 50).ms);
      },
    );
  }

  Widget _buildProjectCard(FreelanceProject project) {
    final progress = (project.advancePayment / project.agreedAmount).clamp(0.0, 1.0);
    final isOverdue = project.deliveryDate.isBefore(DateTime.now()) && project.remainingAmount > 0;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.projectName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      Text(
                        project.clientName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: project.remainingAmount <= 0 ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: project.remainingAmount <= 0 ? Colors.green : Colors.orange),
                  ),
                  child: Text(
                    project.remainingAmount <= 0 
                      ? (AppLocalizations.of(context)?.translate('tab_completed') ?? 'Completed')
                      : (AppLocalizations.of(context)?.translate('tab_active') ?? 'Active'),
                    style: TextStyle(
                      color: project.remainingAmount <= 0 ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Financial Progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${AppLocalizations.of(context)?.translate('paid_amount') ?? 'Paid'}: ${project.advancePayment.toStringAsFixed(0)}'),
                Text('${AppLocalizations.of(context)?.translate('total_amount') ?? 'Total'}: ${project.agreedAmount.toStringAsFixed(0)}'),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedGradientProgress(
              progress: progress,
              height: 10,
              colors: const [Colors.blue, Colors.purple],
            ),
            
            const SizedBox(height: 16),
            
            // Dates and Actions
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: isOverdue ? Colors.red : Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${AppLocalizations.of(context)?.translate('due_date_label') ?? 'Due'}: ${DateFormat('yyyy-MM-dd').format(project.deliveryDate)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isOverdue ? Colors.red : Colors.grey,
                  ),
                ),
                const Spacer(),
                if (project.remainingAmount > 0)
                  TextButton.icon(
                    onPressed: () => _showPaymentDialog(project),
                    icon: const Icon(Icons.attach_money, size: 18),
                    label: Text(AppLocalizations.of(context)?.translate('record_payment') ?? 'Record Payment'),
                    style: TextButton.styleFrom(foregroundColor: colorScheme.primary),
                  ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => _showEditDialog(context, project),
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentDialog(FreelanceProject project) {
    final amountCtrl = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)?.translate('record_payment') ?? 'Record Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text((AppLocalizations.of(context)?.translate('remaining_balance') ?? 'Remaining: {amount}').replaceAll('{amount}', project.remainingAmount.toStringAsFixed(2))),
            const SizedBox(height: 16),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)?.translate('received_amount') ?? 'Received Amount',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text) ?? 0.0;
              if (amount > 0) {
                // Update Project
                project.advancePayment += amount;
                if (project.remainingAmount <= 0) {
                  project.paymentStatus = 'Completed';
                }
                // Using ref.read to get notifier and update
                ref.read(freelanceListProvider.notifier).updateItem(project);
                
                // Log Income
                ref.read(universalTransactionServiceProvider).logFreelanceIncome(project, amountOverride: amount);
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)?.translate('payment_success') ?? 'Payment recorded successfully')));
              }
            },
            child: Text(AppLocalizations.of(context)?.translate('confirm') ?? 'Confirm'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, FreelanceProject? project) {
    final nameCtrl = TextEditingController(text: project?.projectName ?? '');
    final clientCtrl = TextEditingController(text: project?.clientName ?? '');
    final amountCtrl = TextEditingController(text: project?.agreedAmount.toString() ?? '');
    final paidCtrl = TextEditingController(text: project?.advancePayment.toString() ?? '');
    DateTime deliveryDates = project?.deliveryDate ?? DateTime.now().add(const Duration(days: 30));
    String status = project?.paymentStatus ?? 'In Progress';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => PremiumDialog(
          title: project == null
              ? (AppLocalizations.of(context)?.translate('add_project') ?? 'Add Project')
              : (AppLocalizations.of(context)?.translate('edit_project') ?? 'Edit Project'),
          icon: Icons.work,
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('project_name') ?? 'Project Name',
                        prefixIcon: const Icon(Icons.work))),
                const SizedBox(height: 12),
                TextField(
                    controller: clientCtrl,
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('client_name') ?? 'Client Name',
                        prefixIcon: const Icon(Icons.person))),
                const SizedBox(height: 12),
                TextField(
                    controller: amountCtrl,
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('agreed_amount') ?? 'Agreed Amount',
                        prefixIcon: const Icon(Icons.attach_money)),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                TextField(
                    controller: paidCtrl,
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.translate('advance_payment') ?? 'Advance Payment',
                        prefixIcon: const Icon(Icons.check_circle_outline)),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)?.translate('status') ?? 'Status',
                      prefixIcon: const Icon(Icons.info)),
                  items: [
                    'Pending',
                    'In Progress',
                    'Completed',
                    'Paid in Full'
                  ]
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (val) => setState(() => status = val!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
            if (project != null)
              TextButton(
                onPressed: () {
                  ref.read(freelanceListProvider.notifier).deleteItem(project);
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
              ),
            PremiumButton(
              onPressed: () {
                final newProject = FreelanceProject(
                  id: project?.id ?? DateTime.now().toString(),
                  projectName: nameCtrl.text,
                  clientName: clientCtrl.text,
                  agreedAmount: double.tryParse(amountCtrl.text) ?? 0.0,
                  advancePayment: double.tryParse(paidCtrl.text) ?? 0.0,
                  paymentStatus: status,
                  startDate:
                      project?.startDate ?? DateTime.now(), // Simplified
                  deliveryDate: project?.deliveryDate ??
                      DateTime.now().add(const Duration(days: 30)),
                  // isCompleted removed as it is not in the model
                );

                if (project == null) {
                  ref.read(freelanceListProvider.notifier).addItem(newProject);
                } else {
                  ref.read(freelanceListProvider.notifier).updateItem(newProject);
                }
                Navigator.pop(context);
              },
              label: AppLocalizations.of(context)?.translate('save') ?? 'Save',
            ),
          ],
        ),
      ),
    );
  }
}
