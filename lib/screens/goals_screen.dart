import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../models/goal_item.dart';
import '../providers/general_providers.dart';
import '../l10n/app_localizations.dart'; // import
import '../widgets/empty_state_widget.dart';
import '../services/universal_transaction_service.dart';
import '../services/haptic_service.dart';
import '../widgets/premium_buttons.dart';
import '../widgets/premium_dialog.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalListProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    // Sort goals by progress (closest to completion first)
    final sortedGoals = List<GoalItem>.from(goals)
      ..sort((a, b) => b.progressPercentage.compareTo(a.progressPercentage));
    
    // Calculate totals
    final totalTarget = goals.fold(0.0, (sum, g) => sum + g.totalCost);
    final totalSaved = goals.fold(0.0, (sum, g) => sum + g.amountSavedSoFar);
    final overallProgress = totalTarget > 0 ? (totalSaved / totalTarget * 100) : 0.0;

    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: true,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar.medium(
                  title: Text(AppLocalizations.of(context)?.translate('goals_title') ?? 'Future Plans'),
                  expandedHeight: 120,
                  floating: true,
                  pinned: true,
                ),
                
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Summary Card
                      if (goals.isNotEmpty)
                        _buildSummaryCard(context, totalTarget, totalSaved, overallProgress)
                            .animate().fadeIn().slideY(begin: -0.1),
                      
                      const SizedBox(height: 24),
                      
                      if (goals.isEmpty)
                        EmptyStateWidget(
                          message: AppLocalizations.of(context)?.translate('no_goals') ?? 'No goals',
                          icon: Icons.flag_outlined,
                          actionLabel: AppLocalizations.of(context)?.translate('add_goal') ?? 'Add Goal',
                          onAction: () => _showDialog(context, null),
                        )
                      else
                        ...sortedGoals.asMap().entries.map((entry) {
                          final index = entry.key;
                          final goal = entry.value;
                          return _buildGoalCard(context, goal, index)
                              .animate(delay: (index * 100).ms)
                              .fadeIn()
                              .slideX(begin: 0.1);
                        }),
                      
                      const SizedBox(height: 80),
                    ]),
                  ),
                ),
              ],
            ),
            
            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                gravity: 0.1,
                colors: const [
                  Colors.green,
                  Colors.blue,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                  Colors.yellow,
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: GradientFloatingActionButton(
        onPressed: () => _showDialog(context, null),
        icon: const Icon(Icons.add),
        label: AppLocalizations.of(context)?.translate('add_goal') ?? 'New Goal',
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, double totalTarget, double totalSaved, double overallProgress) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.tertiary,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(AppLocalizations.of(context)?.translate('total_goals') ?? 'Total Goals', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    totalTarget.toStringAsFixed(0),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Text(
                      '${overallProgress.toStringAsFixed(0)}%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.trending_up, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: overallProgress / 100,
              minHeight: 10,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            (AppLocalizations.of(context)?.translate('saved_of_total') ?? 'Saved {saved} of {total}')
                .replaceAll('{saved}', totalSaved.toStringAsFixed(0))
                .replaceAll('{total}', totalTarget.toStringAsFixed(0)),
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, GoalItem goal, int index) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = goal.progressPercentage / 100;
    final isCompleted = progress >= 1.0;
    final isAlmostDone = progress >= 0.75 && progress < 1.0;
    
    // Calculate required monthly saving
    final monthsRemaining = goal.expectedDate.difference(DateTime.now()).inDays / 30;
    final requiredMonthlySaving = monthsRemaining > 0 ? goal.remainingAmount / monthsRemaining : goal.remainingAmount;
    
    // Determine milestone
    String? milestone;
    Color milestoneColor = Colors.blue;
    if (progress >= 1.0) {
      milestone = AppLocalizations.of(context)?.translate('milestone_completed');
      milestoneColor = Colors.green;
    } else if (progress >= 0.75) {
      milestone = AppLocalizations.of(context)?.translate('milestone_75');
      milestoneColor = Colors.orange;
    } else if (progress >= 0.50) {
      milestone = AppLocalizations.of(context)?.translate('milestone_50');
      milestoneColor = Colors.blue;
    } else if (progress >= 0.25) {
      milestone = AppLocalizations.of(context)?.translate('milestone_25');
      milestoneColor = Colors.purple;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted ? Colors.green.withOpacity(0.5) : colorScheme.outlineVariant.withOpacity(0.3),
          width: isCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                // Priority Badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _getPriorityColor(index).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getPriorityColor(index),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.goalName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      if (goal.source.isNotEmpty)
                        Text(
                          goal.source,
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
                
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${goal.progressPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: isCompleted ? Colors.green : colorScheme.primary,
                      ),
                    ),
                    Text(
                      goal.expectedDate != null ? DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(goal.expectedDate) : (AppLocalizations.of(context)?.translate('not_specified') ?? 'Not Specified'),
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Progress Bar with Milestones
            Stack(
              children: [
                LinearPercentIndicator(
                  lineHeight: 16,
                  percent: progress > 1.0 ? 1.0 : progress,
                  barRadius: const Radius.circular(8),
                  progressColor: isCompleted ? Colors.green : (isAlmostDone ? Colors.orange : colorScheme.primary),
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  padding: EdgeInsets.zero,
                  center: Text(
                    "${goal.amountSavedSoFar.toStringAsFixed(0)} / ${goal.totalCost.toStringAsFixed(0)}",
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                // Milestone markers
                ...List.generate(3, (i) {
                  final position = (i + 1) * 0.25;
                  return Positioned(
                    left: (MediaQuery.of(context).size.width - 64) * position - 4,
                    top: 4,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: progress >= position ? Colors.white : colorScheme.outline,
                        border: Border.all(color: Colors.white, width: 1),
                      ),
                    ),
                  );
                }),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Milestone Badge
            if (milestone != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: milestoneColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: milestoneColor.withOpacity(0.3)),
                ),
                child: Text(
                  milestone,
                  style: TextStyle(fontSize: 12, color: milestoneColor, fontWeight: FontWeight.w600),
                ),
              ),
            
            if (!isCompleted) ...[
              const SizedBox(height: 12),
              
              // Monthly Saving Required
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16, color: colorScheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${AppLocalizations.of(context)?.translate('required_monthly')}: ${requiredMonthlySaving.toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 13, color: colorScheme.primary),
                      ),
                    ),
                    Text(
                      '${monthsRemaining.toStringAsFixed(0)} ${AppLocalizations.of(context)?.translate('months_remaining')}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 12),
            
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showDialog(context, goal),
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(AppLocalizations.of(context)?.translate('edit') ?? 'Edit'),
                  style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
                ),
                const SizedBox(width: 8),
                PremiumButton(
                  onPressed: () => _showDepositDialog(context, goal),
                  icon: Icons.savings,
                  label: AppLocalizations.of(context)?.translate('deposit_label') ?? 'Deposit',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey;
      case 2:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }

  void _showDialog(BuildContext context, GoalItem? goal) {
    final nameCtrl = TextEditingController(text: goal?.goalName ?? '');
    final sourceCtrl = TextEditingController(text: goal?.source ?? '');
    final costCtrl = TextEditingController(text: goal?.totalCost.toString() ?? '');
    final savedCtrl = TextEditingController(text: goal?.amountSavedSoFar.toString() ?? '');
    DateTime selectedDate = goal?.expectedDate ?? DateTime.now().add(const Duration(days: 365));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => PremiumDialog(
          title: goal == null 
              ? (AppLocalizations.of(context)?.translate('add_goal_title') ?? 'Add New Goal') 
              : (AppLocalizations.of(context)?.translate('edit_goal_title') ?? 'Edit Goal'),
          icon: Icons.flag,
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context)?.translate('goal_name_label') ?? 'Goal Name', prefixIcon: const Icon(Icons.flag))),
                const SizedBox(height: 12),
                TextField(controller: sourceCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context)?.translate('source_label') ?? 'Source/Store', prefixIcon: const Icon(Icons.description))),
                const SizedBox(height: 12),
                TextField(controller: costCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context)?.translate('total_cost_label') ?? 'Total Cost', prefixIcon: const Icon(Icons.attach_money)), keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                TextField(controller: savedCtrl, decoration: InputDecoration(labelText: AppLocalizations.of(context)?.translate('saved_amount_label') ?? 'Saved Amount', prefixIcon: const Icon(Icons.savings)), keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(AppLocalizations.of(context)?.translate('expected_date_label') ?? 'Expected Date'),
                  subtitle: Text(DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                      locale: Localizations.localeOf(context),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
            if (goal != null)
              TextButton(
                onPressed: () {
                  ref.read(goalListProvider.notifier).deleteItem(goal);
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(AppLocalizations.of(context)?.translate('delete') ?? 'Delete'),
              ),
            PremiumButton(
              onPressed: () {
                final newGoal = GoalItem(
                  id: goal?.id ?? DateTime.now().toString(),
                  goalName: nameCtrl.text,
                  source: sourceCtrl.text,
                  totalCost: double.tryParse(costCtrl.text) ?? 0.0,
                  amountSavedSoFar: double.tryParse(savedCtrl.text) ?? 0.0,
                  expectedDate: selectedDate,
                );
                
                if (goal == null) {
                  ref.read(goalListProvider.notifier).addItem(newGoal);
                } else {
                  ref.read(goalListProvider.notifier).updateItem(newGoal);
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

  void _showDepositDialog(BuildContext context, GoalItem goal) {
    final amountCtrl = TextEditingController();
    final remaining = goal.remainingAmount;
    
    showDialog(
      context: context,
      builder: (context) => PremiumDialog(
        title: '${AppLocalizations.of(context)?.translate('deposit_label') ?? 'Deposit'}: ${goal.goalName}',
        icon: Icons.savings,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${AppLocalizations.of(context)?.translate('remaining_label') ?? 'Remaining'}: ${remaining.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 16),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)?.translate('deposit_amount') ?? 'Deposit Amount',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [100, 500, 1000].map((amount) => ActionChip(
                label: Text('+$amount'),
                onPressed: () {
                  final current = double.tryParse(amountCtrl.text) ?? 0;
                  amountCtrl.text = (current + amount).toString();
                },
              )).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)?.translate('cancel') ?? 'Cancel')),
          PremiumButton(
            icon: Icons.check,
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text) ?? 0.0;
              if (amount > 0) {
                final newSaved = goal.amountSavedSoFar + amount;
                
                final updatedGoal = goal.copyWith(
                  amountSavedSoFar: newSaved,
                  lastUpdate: DateTime.now(),
                );
                
                ref.read(goalListProvider.notifier).updateItem(updatedGoal);
                ref.read(universalTransactionServiceProvider).logGoalDeposit(goal, amount);
                
                Navigator.pop(context);
                
                // Celebrate if goal is now complete
                if (newSaved >= goal.totalCost) {
                  HapticService.celebration();
                  _confettiController.play();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppLocalizations.of(context)?.translate('goal_achieved') ?? '🎉 Goal Achieved!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  HapticService.success();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppLocalizations.of(context)?.translate('deposit_success') ?? '✓ Deposit Recorded')),
                  );
                }
              }
            },
            label: AppLocalizations.of(context)?.translate('deposit_label') ?? 'Deposit',
          ),
        ],
      ),
    );
  }
}

