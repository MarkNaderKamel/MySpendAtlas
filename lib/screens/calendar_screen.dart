import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/expense_provider.dart';
import '../models/expense_item.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/app_localizations.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<ExpenseItem> _getEventsForDay(DateTime day, List<ExpenseItem> allItems) {
    return allItems.where((item) => isSameDay(item.date, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = ref.watch(expenseListProvider);

    // Grouping for markers can be optimized but simple filter is fine for < 1000 items
    
    final selectedTransactions = _getEventsForDay(_selectedDay!, allTransactions);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)?.translate('financial_calendar') ?? 'Financial Calendar')),
      body: SafeArea(
        child: Column(
          children: [
            TableCalendar<ExpenseItem>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: (day) => _getEventsForDay(day, allTransactions),
              startingDayOfWeek: StartingDayOfWeek.saturday,
              calendarStyle: const CalendarStyle(
                markerDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(color: Colors.tealAccent, shape: BoxShape.circle),
                selectedDecoration: BoxDecoration(color: Colors.teal, shape: BoxShape.circle),
              ),
              onDaySelected: (selectedDay, focusedDay) {
                if (!isSameDay(_selectedDay, selectedDay)) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                }
              },
              onFormatChanged: (format) {
                if (_calendarFormat != format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                }
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events.isEmpty) return null;
                  final hasIncome = events.any((e) => e.type == 'income');
                  final hasExpense = events.any((e) => e.type == 'expense');
                  
                  return Positioned(
                    bottom: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasIncome) _buildDot(Colors.green),
                        if (hasIncome && hasExpense) const SizedBox(width: 2),
                        if (hasExpense) _buildDot(Colors.red),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Expanded(
              child: selectedTransactions.isEmpty
                  ? EmptyStateWidget(
                      message: AppLocalizations.of(context)?.translate('no_transactions_today') ?? 'No transactions on this day',
                      icon: Icons.calendar_today_outlined,
                      actionLabel: '',
                      onAction: null,
                    )
                  : ListView.builder(
                      itemCount: selectedTransactions.length,
                      itemBuilder: (context, index) {
                        final item = selectedTransactions[index];
                        final isExpense = item.type == 'expense';
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isExpense ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                            child: Icon(
                              isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                              color: isExpense ? Colors.red : Colors.green,
                            ),
                          ),
                          title: Text(item.category),
                          subtitle: Text(item.notes ?? ''),
                          trailing: Text(
                            '${item.amount.toStringAsFixed(2)} ${item.currency}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isExpense ? Colors.red : Colors.green,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(Color color) {
    return Container(
      width: 6, height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
