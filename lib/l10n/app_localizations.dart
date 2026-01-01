import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'My Spend Atlas',
      // Navigation
      'nav_home': 'Dashboard',
      'nav_budget': 'Budget',
      'nav_expenses': 'Expenses',
      'nav_investment': 'Invest',
      'nav_more': 'More',
      
      // Dashboard
      'total_balance': 'Total Balance',
      'income': 'Income',
      'expense': 'Expenses',
      'recent_transactions': 'Recent Transactions',
      'view_all': 'View All',
      'add_transaction': 'Add Transaction',
      'no_transactions': 'No transactions yet',
      'add_first_transaction': 'Add your first transaction!',
      'new_transaction_subtitle': 'New Income or Expense',
      'new_asset_subtitle': 'New Asset in Portfolio',
      'add_debt': 'Add Debt',
      'add_debt_subtitle': 'Track a new debt',
      
      // Common
      'cancel': 'Cancel',
      'save': 'Save',
      'edit': 'Edit',
      'delete': 'Delete',
      'select_date': 'Select Date',
      
      // Expenses Screen
      'search_hint': 'Search transactions...',
      'filter_all': 'All',
      'filter_income': 'Income',
      'filter_expense': 'Expense',
      
      // More Screen
      'settings_title': 'Settings',
      'language': 'Language',
      'change_language': 'Change Language',
      'debts': 'Debts',
      'freelance': 'Freelance',
      'goals': 'Goals',
      'savings': 'Savings',
      'future_plans': 'Future Plans',
      'financial_health': 'Financial Health',
      'reports': 'Reports & Analytics',
      'net_worth': 'Net Worth',
      'notifications': 'Notifications',
      'security': 'Security',
      'contact_us': 'Contact Us',
      'privacy_policy': 'Privacy Policy',
      
      // Debt Strategy
      'avalanche': 'Avalanche (Highest Interest)',
      'snowball': 'Snowball (Loweest Balance)',
      'payoff_plan': 'Payoff Plan',
      'months_to_freedom': 'Months to Freedom',
      
      // Reports
      'date_range': 'Date Range',
      'export_pdf': 'Export PDF',
      'health_score': 'Financial Health Score',
      'insights': 'Smart Insights',
      'ai_advisor': 'Gemini AI Advisor',
      'net_savings': 'Net Savings',
      'annual_income': 'Total Income',
      'total_expenses': 'Total Expenses',
      'investments': 'Investments',
      'remaining_debt': 'Remaining Debt',
      'expense_analysis': 'Expense Analysis',
      'expense_breakdown': 'Expense Breakdown',
      'financial_overview': 'Financial Overview',
      'cash_flow': 'Cash Flow',
      'no_data': 'No Data',
      
      // Expenses Screen
      'transaction_log': 'Transaction Log',
      'pick_month': 'Select Month',
      'add_new': 'Add New',
      'edit_transaction': 'Edit Transaction',
      
      // Debts Screen
      'total_remaining': 'Total Remaining',
      'payoff_progress': 'Payoff Progress',

      // Debt Strategy
      'debt_strategy_title': 'Debt Payoff Strategy',
      'strategy_snowball': 'Snowball (Smallest Balance First)',
      'strategy_avalanche': 'Avalanche (Highest Interest First)',
      'extra_payment': 'Monthly Extra Payment',
      'payoff_results': 'Payoff Results',
      'total_interest': 'Total Interest Paid',
      'time_to_freedom': 'Time to Debt Freedom',
      'months': 'months',
      'saved_interest': 'Interest Saved',
      'original_amount': 'Original',
      'paid_amount': 'Paid',
      'remaining_amount': 'Remaining',
      'overdue': 'Overdue',
      'paid_status': 'Paid',
      'due_date_label': 'Due',
      'no_debts': 'No debts registered',
      'add_debt_button': 'Add Debt', 
      'grade': 'Grade',
      'health_score_msg': 'Your financial health is looking good!',
      'investment_saved': 'Investment Saved Successfully',
      'investment_deleted': 'Investment Deleted Successfully',
      
      // Budget Screen
      'monthly_budget': 'Monthly Budget',
      'planned': 'Planned',
      'actual': 'Actual',
      'budget_items': 'Budget Items',
      'income_planned': 'Planned Income',
      'expense_planned': 'Planned Expense',
      'add_budget_item': 'Add Budget Item',
      'edit_budget_item': 'Edit Budget Item',
      'item_name': 'Item Name',
      'item_type': 'Type',
      'expected_monthly': 'Expected Monthly',
      
      // Investment Screen
      'investment_portfolio': 'Investment Portfolio',
      'assets': 'Assets',
      'distribution': 'Distribution',
      'total_value': 'Total Value',
      'add_investment': 'Add Investment',
      
      // Savings Screen
      'total_savings': 'Total Savings',
      'no_savings': 'No savings goals yet',
      'add_savings_button': 'Add Savings Goal',
      'new_savings_title': 'New Savings Goal',
      'edit_savings_title': 'Edit Savings Goal',
      'goal_label': 'Goal Name (e.g. Car, Home)',
      'savings_type_label': 'Type',
      'current_saved_label': 'Current Saved Amount',
      'target_amount_label': 'Target Amount',
      'start_date_label': 'Start Date',
      'end_date_label': 'Target Date',
      'delete_savings': 'Delete Goal',
      'save_savings': 'Save Goal',
      'savings_added': 'Savings goal added',
      
      // Investment Screen Stats
      'assets_count': 'Assets Count',
      'asset_types': 'Types',
      'capital': 'Capital',
      'no_investments': 'No investments yet',
      'new_asset_button': 'New Asset',
      'add_investment_button': 'Add Investment',
      'investment_saved': 'Investment saved successfully',
      
      // Net Worth
      'net_worth_trend': 'Net Worth Trend',
      'asset_liability_dist': 'Assets vs Liabilities Distribution',
      'relative_dist': 'Relative Distribution',
      'current_net_worth_label': 'Current Net Worth',
      'last_n_months': 'Last {count} Months',
      'legend_investments': 'Investments',
      'legend_savings': 'Savings',
      'legend_debts': 'Debts',
      'tip_liability_high': 'Liabilities exceed assets. Focus on debt payoff.',
      'tip_debt_high': 'High debt ratio. Increase savings and pay down debt.',
      'tip_good': 'Good financial standing! Keep investing.',
      'tip_emergency': 'Build an emergency fund for 3-6 months expenses.',
      
      // Reports
      'reports_title': 'Reports & Analytics',
      
      // Settings Screen
      'settings_title': 'Settings',
      'theme_title': 'Theme',
      'theme_system': 'System',
      'theme_dark': 'Dark',
      'theme_light': 'Light',
      'base_currency': 'Base Currency',
      'manage_categories': 'Manage Categories',
      'manage_categories_subtitle': 'Customize expense and income categories',
      'biometrics_title': 'Use Biometrics',
      'biometrics_subtitle': 'Secure the app',
      'export_data': 'Export Data',
      'export_subtitle': 'PDF / CSV',
      'export_dialog_title': 'Export',
      'export_monthly_pdf': 'Monthly Report (PDF)',
      'export_expenses_csv': 'Export Expenses (CSV)',
      'select_theme': 'Select Theme',
      'select_currency': 'Select Currency',

      // Freelance Screen
      'freelance_title': 'Projects & Freelance',
      'tab_active': 'Active',
      'tab_completed': 'Completed',
      'tab_all': 'All',
      'no_active_projects': 'No active projects',
      'no_projects': 'No projects',
      'add_new_project': 'Add New Project',
      'record_payment': 'Record Payment',
      'remaining_balance': 'Remaining: {amount}',
      'received_amount': 'Received Amount',
      'confirm': 'Confirm',
      'payment_success': 'Payment recorded successfully',
      'project_name': 'Project Name',
      'client_name': 'Client Name',
      'total_amount': 'Total Amount',
      'edit_project': 'Edit Project',

      // Debts
      'debts_title': 'Debts',
      'add_debt_title': 'Add New Debt',
      'edit_debt_title': 'Edit Debt',
      'creditor_label': 'Creditor',
      'reason_label': 'Reason',
      'due_date_label': 'Due Date',

      // Goals
      'add_goal_title': 'Add New Goal',
      'edit_goal_title': 'Edit Goal',
      'goal_name_label': 'Goal Name',
      'source_label': 'Source/Store',
      'total_cost_label': 'Total Cost',
      'saved_amount_label': 'Saved Amount',
      'expected_date_label': 'Expected Date',


      // Insights
      'insight_spending_up': 'Spending is up',
      'insight_spending_up_msg': 'Spending is up by {rate}% from last month. Review your expenses.',
      'insight_spending_down': 'Great Improvement! 🎉',
      'insight_spending_down_msg': 'Spending is down by {rate}% from last month. Keep it up!',
      'insight_high_concentration': 'High Concentration',
      'insight_high_concentration_msg': 'Category "{category}" consumes {rate}% of your spending. Diversify.',
      'insight_weekend_spending': 'Weekend Spending',
      'insight_weekend_spending_msg': '{rate}% of your spending is on weekends. Plan ahead!',
      'insight_budget_over': 'Budget Exceeded',
      'insight_budget_over_msg': 'Spending exceeds expected by {rate}%.',
      'insight_budget_ok': 'Budget on Track ✓',
      'insight_budget_ok_msg': 'Spending is less than planned. You are on track!',
      'insight_savings_low': 'Low Savings Rate',
      'insight_savings_low_msg': 'You are saving only {rate}%. Aim for at least 20%.',
      'insight_savings_high': 'Great Savings! 💰',
      'insight_savings_high_msg': 'Your savings rate is {rate}% - Excellent!',
      'insight_emergency_weak': 'Weak Emergency Fund',
      'insight_emergency_weak_msg': 'Savings cover only {months} months. Aim for 6 months.',
      'insight_overdue_debt': 'Overdue Debts!',
      'insight_overdue_debt_msg': 'You have {count} overdue debts totaling {amount}. Pay immediately!',
      'insight_upcoming_debt': 'Upcoming Debts',
      'insight_upcoming_debt_msg': '{count} debts due within a week.',
      'insight_debt_free': 'Debt Free! 🎊',
      'insight_debt_free_msg': 'Congratulations! You paid off all your debts.',
      'insight_goal_near': 'Goal Near! 🎯',
      'insight_goal_near_msg': '"{goal}" reached {rate}%. Final push!',
      'insight_goal_behind': 'Goal Behind',
      'insight_goal_behind_msg': '"{goal}" is behind schedule. Increase deposit.',
      'insight_income_volatile': 'Volatile Income',
      'insight_income_volatile_msg': 'Your income varies by {rate}%. Build a larger emergency fund.',
      'insight_income_drop': 'Income Drop',
      'insight_income_drop_msg': 'Income dropped by {rate}% from last month.',
      
      'review_expenses': 'Review Expenses',
      'review_budget': 'Review Budget',
      'savings_plan': 'Savings Plan',
      'start_saving': 'Start Saving',
      'pay_now': 'Pay Now',
      'deposit_now': 'Deposit Now',

      // More Screen Items
      'financial_health': 'Financial Health',
      'health_score': 'Comprehensive Assessment',
      'ai_advisor': 'AI Advisor',
      'insights': 'Smart Insights',
      'net_worth': 'Net Worth',
      'assets': 'Track Assets',
      'debts': 'Debts',
      'payoff_plan': 'Payoff Plan',
      'reports': 'Reports',
      'expense_analysis': 'Detailed Analysis',
      'freelance_work': 'Freelance Work',
      'income_projects': 'Income & Projects',
      'savings_log': 'Savings Log',
      'track_savings': 'Track Savings',
      'future_plans': 'Future Plans',
      'goals_dreams': 'Goals & Dreams',
      'settings': 'Settings',
      'app_preferences': 'App Preferences',
      'language': 'Language',

      // Goals Screen
      'goals_title': 'Future Plans',
      'no_goals': 'No goals',
      'add_goal': 'Add Goal',
      'total_goals': 'Total Goals',
      'goal_achieved': '🎉 Congratulations! Goal Achieved!',
      'deposit_success': '✓ Deposit Recorded',
      'deposit_label': 'Deposit',
      'remaining_label': 'Remaining',
      'deposit_amount': 'Deposit Amount',
      
      // Category Management
      'manage_categories_title': 'Manage Categories',
      'tab_expenses': 'Expenses',
      'tab_income': 'Income',
      'no_categories': 'No categories',
      'add_expense_category': 'Add Expense Category',
      'add_income_category': 'Add Income Category',
      'category_name': 'Category Name',
      'add_action': 'Add',
      'delete_category_title': 'Delete Category',
      'delete_category_confirm': 'Are you sure you want to delete "{category}"?',

      // Transaction Sheet
      'add_transaction_title': 'Add New Transaction',
      'edit_transaction_title': 'Edit Transaction',
      'amount_label': 'Amount',
      'category_label': 'Category',
      'date_label': 'Date',
      'notes_label': 'Notes',
      'save_button': 'Save',
      'cancel_button': 'Cancel',
      'income_type': 'Income',
      'expense_type': 'Expense',
      'paid_expense_toggle': 'Paid',
      'received_income_toggle': 'Received',
      'recurring_toggle': 'Recurring',
      'income_added': 'Income added successfully',
      'expense_added': 'Expense added successfully',

      // Dashboard
      'score_label': 'Score: {score} / 100',
      'cash_flow': 'Cash Flow',

      // Financial Health Service
      'health_grade_A_plus': 'Excellent! You are in the best financial shape 🌟',
      'health_grade_A': 'Great! Your financial health is excellent 💪',
      'health_grade_B': 'Very Good! Keep improving 👍',
      'health_grade_C': 'Average - There is room for improvement 📈',
      'health_grade_D': 'Needs Attention - Review your expenses ⚠️',
      'health_grade_F': 'Critical Condition - Start with small steps today 🚨',
      'liabilities': 'Liabilities',
      
      'rec_increase_savings': 'Increase Savings Rate',
      'rec_increase_savings_msg': 'Your savings rate is {rate}%. Try to reach at least 20%.',
      'rec_excellent_savings': 'Excellent Savings Rate!',
      'rec_excellent_savings_msg': 'You are saving {rate}% of your income. Keep it up!',
      'rec_reduce_debt': 'Reduce Debt',
      'rec_reduce_debt_msg': 'Debt-to-income ratio is {ratio}%. It should be less than 36%.',
      'rec_emergency_fund': 'Emergency Fund',
      'rec_emergency_fund_msg': 'You have coverage for {months} months only. Aim for at least 6 months.',
      'rec_strong_emergency': 'Strong Emergency Fund!',
      'rec_strong_emergency_msg': 'You have coverage for {months} months. Excellent financial security!',
      'rec_diversify_invest': 'Diversify Investments',
      'rec_diversify_invest_msg': 'You have only {count} investment types. Diversification reduces risk.',
      'rec_budget_adherence': 'Budget Adherence',
      'rec_budget_adherence_msg': 'Your spending exceeds the planned budget. Review your spending items.',

      // Report Service (PDF)
      'pdf_financial_report': 'Financial Report',
      'pdf_period': 'Period',
      'pdf_income': 'Income',
      'pdf_expense': 'Expenses',
      'pdf_net': 'Net',
      'pdf_date': 'Date',
      'pdf_category': 'Category',
      'pdf_desc': 'Description',
      'pdf_amount': 'Amount',
      'pdf_type': 'Type',
      
      // Investment Sheet
      'add_investment_title': 'Add Investment',
      'edit_investment_title': 'Edit Investment',
      'asset_name': 'Asset Name',
      'platform_wallet': 'Platform/Wallet',
      'quantity': 'Quantity',
      'purchased_value': 'Purchased Value (Total)',
      'purchased_hint': 'How much did you pay?',
      'current_value': 'Current Value (Total)',
      'current_hint': 'How much is it worth now?',
      'save_investment': 'Save Investment',
      'delete_investment': 'Delete Investment',
      'not_specified': 'Not Specified',

      // Recurring & Notifications
      'auto_bill': 'Auto Bill',
      'bill_reminder_title': 'Bill Reminder',
      'bill_reminder_body': 'You have {count} bills due soon',
      
      // Missing Keys Fixed
      'add_debt': 'Add Debt',
      'total_debt_label': 'Total Debt',
      'months_to_payoff': 'Months to Freedom',
      'extra_payment_hint': 'Example: 500',
      'monthly_suffix': 'monthly',
      'required_monthly': 'Required Monthly',
      'months_remaining': 'months remaining',
      'saved_of_total': 'Saved {saved} of {total}',
      'deposit_label': 'Deposit',
      'milestone_completed': '🎉 Goal Achieved!',
      'milestone_75': '🔥 75% - Almost There!',
      'milestone_50': '✨ 50% - Halfway!',
      'milestone_25': '💪 25% - Strong Start!',
      'expected_date_label': 'Expected Date',
      'record_payment': 'Record Payment',
      'confirm': 'Confirm',
      
      // AI
      'ai_advisor_desc': 'Get personalized financial advice',
      'ai_welcome': 'Ask me anything about your finances!',
      'ask_ai_hint': 'Type your question...',
      
      'legend_investments': 'Investments',
      'legend_savings': 'Savings',
      'legend_debts': 'Debts',
      'tip_liability_high': 'Liabilities exceed assets. Focus on debt repayment.',
      'tip_debt_high': 'High debt ratio. Increase savings and reduce debt.',
      'tip_good': 'Good financial standing! Keep investing.',
      'tip_emergency': 'Start building an emergency fund (3-6 months).',
      'payment_amount_label': 'Payment Amount',

      // Missing Net Worth Periods
      'period_3m': '3 Months',
      'period_6m': '6 Months',
      'period_1y': '1 Year',

      // Debt Strategy Keys
      'strategy_snowball_subtitle': 'Start Small',
      'strategy_snowball_desc': 'Pay off smallest debts first for quick wins.',
      'strategy_avalanche_subtitle': 'Highest Interest',
      'strategy_avalanche_desc': 'Pay off highest interest debts first.',
      'payoff_order': 'Payoff Order',
      'order_snowball_desc': 'Smallest to Largest',
      'order_avalanche_desc': 'Highest Interest First',
      'payoff_schedule': 'Payoff Schedule',
      'select_strategy': 'Select Strategy',
      'min_monthly': 'Min Monthly',
      'months_payoff': 'Months to Payoff',

      // Onboarding
      'onboarding_title_1': 'Welcome to\nMy Money Manager',
      'onboarding_desc_1': 'Your personal app for managing money easily and professionally.',
      'onboarding_title_2': 'Track your expenses',
      'onboarding_desc_2': 'Record every transaction, categorize it, and know exactly where your money is going.',
      'onboarding_title_3': 'Achieve your goals',
      'onboarding_desc_3': 'Make plans for the future, save for big goals, and track your wealth as it grows.',
      'start_now': 'Start Now',
      'next': 'Next',

      // Upcoming Bills
      'upcoming_bills': 'Upcoming Bills',
      'due_late': 'Overdue {days} days',
      'due_future': 'Due in {days} days',
      'due_today': 'Due Today',
      'pending': 'Pending',
      
      // Subscriptions
      'subscriptions': 'Subscriptions',
      'monthly': 'Monthly',
      'yearly': 'Yearly',
      'upcoming': 'Due Soon',
      'all': 'All',
      'no_subscriptions': 'No subscriptions yet',
      'add': 'Add',
      'weekly': 'Weekly',
      
      // Achievements & Gamification
      'achievements': 'Achievements',
      'unlocked': 'Unlocked',
      'locked': 'Locked',
      'streak': 'Streak',
      'points': 'Points',
      'level': 'Level',
      'your_level': 'Your Level',
      
      // Forecasting
      'forecast': 'Forecast',
      'cash_flow_forecast': 'Cash Flow Forecast',
      'predicted_balance': 'Predicted Balance',
      'balance_warning': 'Balance Warning',
      
      // Receipt Scanner
      'scan_receipt': 'Scan Receipt',
      'scan_receipt_desc': 'Take a photo of your receipt to auto-extract expense data',
      'tap_to_capture': 'Tap to capture or select a receipt',
      'gallery': 'Gallery',
      'camera': 'Camera',
      'processing': 'Processing receipt...',
      'data_extracted': 'Data Extracted',
      'merchant': 'Merchant',
      'create_expense': 'Create Expense',
      'expense_created': 'Expense created successfully!',
      
      // More Screen Section Headers
      'quick_actions': 'Quick Actions',
      'analytics': 'Analytics & Insights',
      'money_management': 'Money Management',
      
      // Missing Keys
      'add_project': 'Add Project',
      'advance_payment': 'Advance Payment',
      'agreed_amount': 'Agreed Amount',
      'appearance': 'Appearance',
      'data': 'Data',
      'date': 'Date',
      'interest_rate': 'Interest Rate',
      'savings_title': 'Savings',
      'status': 'Status',
      
      // Budget Screen Missing Keys
      'planned_income': 'Planned Income',
      'planned_expenses': 'Planned Expenses',
      'planned_savings': 'Target Savings',
      'budget_vs_actual': 'Budget vs Actual',
      'expense_allocation': 'Expense Allocation',
      'add_item': 'Add',
      'income_sources': 'Income Sources',
      'expense_categories': 'Expense Categories',
      'carryover_from_previous': 'Carryover from Previous Month',
      'available_balance': 'Available',
      'expenses': 'Expenses',
      
      // Calendar Screen
      'financial_calendar': 'Financial Calendar',
      'no_transactions_today': 'No transactions on this day',
      
      // Budget Add Dialog
      'monthly_amount': 'Monthly Amount',
      'apply_all_months': 'Apply to all months',
      'same_amount_monthly': 'Same amount every month',
      'current_month_only': 'Current month only',
      'item_name': 'Item Name',
      
      // Hardcoded strings fixes
      'interest_label': 'Interest',
      'months_suffix': 'months',
      'interest_paid': 'interest',
      'strategy_comparison': 'Strategy Comparison',
      'snowball_label': 'Snowball',
      'avalanche_label': 'Avalanche',
      'developed_by': 'Developed By',
      'developer_name': 'Mark Nader',
      'app_name': 'My Spend Atlas',
      'app_version': 'Version 2.0.0',
      'bybit_card': 'Bybit Card',
      'bybit_card_subtitle': 'Track shared card expenses',
      'no_transactions_yet': 'No transactions yet',
      'type_to_search': 'Type to search...',
      'no_results': 'No results found',
      'no_expense_data': 'No expense data',
    },
    'ar': {
      // Navigation
      'nav_home': 'الرئيسية',
      'nav_budget': 'الميزانية',
      'nav_expenses': 'المصروفات',
      'nav_investment': 'الاستثمار',
      'nav_more': 'المزيد',
      
      // AI Advisor
      'ai_advisor': 'المستشار الذكي',
      'ask_ai_hint': 'اطلب نصيحة مالية...',
      'ai_welcome': 'مرحباً! أنا مساعدك المالي الذكي. اسألني عن الميزانية، الادخار، أو الاستثمار.',

      // Dashboard
      'total_balance': 'الرصيد الكلي',
      'income': 'الدخل',
      'expense': 'المصروفات',
      'recent_transactions': 'أحدث المعاملات',
      'view_all': 'عرض الكل',
      'add_transaction': 'إضافة معاملة',
      'no_transactions': 'لا توجد معاملات بعد',
      'add_first_transaction': 'أضف معاملتك الأولى!',
      'new_transaction_subtitle': 'مصروف أو دخل جديد',
      'new_asset_subtitle': 'أصل جديد في المحفظة',
      'add_debt': 'إضافة دين',
      'add_debt_subtitle': 'تسجيل دين جديد',
      
      // Common
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'edit': 'تعديل',
      'delete': 'حذف',
      'select_date': 'اختر التاريخ',
      'add_new': 'إضافة جديد',

      // Expenses Screen
      'search_hint': 'ابحث في المعاملات...',
      'filter_all': 'الكل',
      'filter_income': 'دخل',
      'filter_expense': 'مصروف',
      'transaction_log': 'سجل المعاملات',
      'pick_month': 'اختر الشهر',
      'edit_transaction': 'تعديل المعاملة',
      
      // More Screen
      'settings_title': 'الإعدادات',
      'language': 'اللغة',
      'change_language': 'تغيير اللغة',
      'debts': 'الديون',
      'freelance': 'العمل الحر',
      'goals': 'الأهداف المالية',
      'savings': 'ادخار وطوارئ',
      'future_plans': 'خطط المستقبل',
      'financial_health': 'الصحة المالية',
      'reports': 'التقارير والتحليلات',
      'net_worth': 'صافي الثروة',
      'notifications': 'الإشعارات',
      'security': 'الأمان',
      'contact_us': 'تواصل معنا',
      'privacy_policy': 'سياسة الخصوصية',

      // Debt Strategy
      'avalanche': 'الانهيار (الأعلى فائدة أولاً)',
      'snowball': 'كرة الثلج (الأقل رصيد أولاً)',
      'payoff_plan': 'خطة السداد',
      'months_to_freedom': 'أشهر حتى الحرية المالية',
      
      // Reports
      'date_range': 'الفترة الزمنية',
      'export_pdf': 'تصدير PDF',
      'health_score': 'نقاط الصحة المالية',
      'insights': 'رؤى ذكية',
      'ai_advisor': 'مستشار الذكاء الاصطناعي',
      'net_savings': 'صافي الادخار',
      'annual_income': 'الدخل السنوي',
      'total_expenses': 'المصاريف',
      'investments': 'الاستثمارات',
      'remaining_debt': 'الديون المتبقية',
      'expense_analysis': 'تحليل المصاريف',
      'expense_breakdown': 'توزيع المصاريف',
      'financial_overview': 'نظرة مالية عامة',
      'category_analysis': 'تحليل الفئات',
      'cash_flow': 'التدفق النقدي',
      'no_data': 'لا توجد بيانات',
      'from_date': 'من تاريخ',
      'to_date': 'إلى تاريخ',
      'reports_title': 'التقارير والتحليلات',

      // Settings Screen
      'settings_title': 'الإعدادات',
      'theme_title': 'المظهر',
      'theme_system': 'نظام',
      'theme_dark': 'داكن',
      'theme_light': 'فاتح',
      'base_currency': 'العملة الأساسية',
      'manage_categories': 'إدارة الفئات',
      'manage_categories_subtitle': 'تخصيص بنود المصروفات والإيرادات',
      'biometrics_title': 'استخدام البصمة',
      'biometrics_subtitle': 'تأمين التطبيق',
      'export_data': 'تصدير البيانات',
      'export_subtitle': 'PDF / CSV',
      'export_dialog_title': 'تصدير',
      'export_monthly_pdf': 'تقرير شهري (PDF)',
      'export_expenses_csv': 'تصدير المصاريف (CSV)',
      'select_theme': 'اختر المظهر',
      'select_currency': 'اختر العملة',

      // Freelance Screen
      'freelance_title': 'المشاريع والعمل الحر',
      'tab_active': 'الجاري',
      'tab_completed': 'المكتمل',
      'tab_all': 'الكل',
      'no_active_projects': 'لا توجد مشاريع جارية',
      'no_projects': 'لا توجد مشاريع',

      'add_new_project': 'أضف مشروع جديد',
      'record_payment': 'تسجيل دفعة',
      'remaining_balance': 'المتبقي: {amount}',
      'received_amount': 'المبلغ المستلم',
      'confirm': 'تأكيد',
      'payment_success': 'تم تسجيل الدفعة بنجاح',

      // Insights
      'insight_spending_up': 'ارتفاع حاد في الإنفاق',
      'insight_spending_up_msg': 'إنفاقك ارتفع بنسبة {rate}% عن الشهر الماضي. راجع مصاريفك.',
      'insight_spending_down': 'تحسن ممتاز! 🎉',
      'insight_spending_down_msg': 'إنفاقك انخفض بنسبة {rate}% عن الشهر الماضي. استمر!',
      'insight_high_concentration': 'تركز عالي في فئة واحدة',
      'insight_high_concentration_msg': 'فئة "{category}" تستهلك {rate}% من إنفاقك. نوّع مصاريفك.',
      'insight_weekend_spending': 'إنفاق عطلة نهاية الأسبوع',
      'insight_weekend_spending_msg': '{rate}% من إنفاقك في عطلة نهاية الأسبوع. خطط مسبقاً!',
      'insight_budget_over': 'تجاوز الميزانية المتوقعة',
      'insight_budget_over_msg': 'إنفاقك يتجاوز المتوقع لهذا الوقت من الشهر بنسبة {rate}%.',
      'insight_budget_ok': 'ميزانية تحت السيطرة ✓',
      'insight_budget_ok_msg': 'إنفاقك أقل من المخطط. أنت في المسار الصحيح!',
      'insight_savings_low': 'معدل ادخار منخفض',
      'insight_savings_low_msg': 'أنت تدخر {rate}% فقط. حاول الوصول لـ 20% على الأقل.',
      'insight_savings_high': 'ادخار رائع! 💰',
      'insight_savings_high_msg': 'معدل ادخارك {rate}% - ممتاز!',
      'insight_emergency_weak': 'صندوق طوارئ ضعيف',
      'insight_emergency_weak_msg': 'مدخراتك تغطي {months} شهر فقط. استهدف 6 أشهر.',
      'insight_overdue_debt': 'ديون متأخرة!',
      'insight_overdue_debt_msg': 'لديك {count} دين متأخر بقيمة {amount}. سدد فوراً!',
      'insight_upcoming_debt': 'ديون قادمة قريباً',
      'insight_upcoming_debt_msg': '{count} دين يستحق خلال أسبوع. جهز المبلغ!',
      'insight_debt_free': 'خالي من الديون! 🎊',
      'insight_debt_free_msg': 'تهانينا! لقد سددت جميع ديونك. استثمر الآن!',
      'insight_goal_near': 'قريب من الهدف! 🎯',
      'insight_goal_near_msg': '"{goal}" وصلت لـ {rate}%. دفعة أخيرة!',
      'insight_goal_behind': 'هدف متأخر',
      'insight_goal_behind_msg': '"{goal}" متأخر عن الجدول. زد الإيداع الشهري.',
      'insight_income_volatile': 'دخل متذبذب',
      'insight_income_volatile_msg': 'دخلك يتغير بنسبة {rate}%. ابنِ صندوق طوارئ أكبر.',
      'insight_income_drop': 'انخفاض في الدخل',
      'insight_income_drop_msg': 'دخلك انخفض بنسبة {rate}% عن الشهر الماضي.',
      
      'review_expenses': 'راجع المصاريف',
      'review_budget': 'راجع الميزانية',
      'savings_plan': 'خطة ادخار',
      'start_saving': 'ابدأ الادخار',
      'pay_now': 'سدد الآن',
      'deposit_now': 'إيداع الآن',
      
      // More Screen Items
      'financial_health': 'الصحة المالية',
      'health_score': 'تقييم شامل',
      'ai_advisor': 'مستشار الذكاء الاصطناعي',
      'insights': 'رؤى ذكية',
      'net_worth': 'صافي الثروة',
      'assets': 'تتبع الأصول',
      'debts': 'الديون',
      'payoff_plan': 'خطة السداد',
      'reports': 'التقارير',
      'expense_analysis': 'تحليل مفصل',
      'freelance_work': 'العمل الحر',
      'income_projects': 'الدخل والمشاريع',
      'savings_log': 'سجل الادخار',
      'track_savings': 'تتبع المدخرات',
      'future_plans': 'الخطط المستقبلية',
      'goals_dreams': 'الأهداف والأحلام',
      'settings': 'الإعدادات',
      'app_preferences': 'تفضيلات التطبيق',
      'language': 'اللغة',

      // Goals Screen
      'goals_title': 'الخطط المستقبلية',
      'no_goals': 'لا توجد أهداف',
      'add_goal': 'أضف هدف',
      'total_goals': 'إجمالي الأهداف',
      'goal_achieved': '🎉 تهانينا! لقد حققت هدفك!',
      'deposit_success': '✓ تم تسجيل الإيداع',
      'deposit_label': 'إيداع',
      'remaining_label': 'المتبقي',
      'deposit_amount': 'مبلغ الإيداع',
      
      // Category Management
      'manage_categories_title': 'إدارة الفئات',
      'tab_expenses': 'مصروفات',
      'tab_income': 'إيرادات',
      'no_categories': 'لا توجد فئات',
      'add_expense_category': 'أضف فئة مصروفات',
      'add_income_category': 'أضف فئة إيرادات',
      'category_name': 'اسم الفئة',
      'add_action': 'إضافة',
      'delete_category_title': 'حذف الفئة',
      'delete_category_confirm': 'هل أنت متأكد من حذف "{category}"؟',

      // Transaction Sheet
      'add_transaction_title': 'إضافة معاملة جديدة',
      'edit_transaction_title': 'تعديل المعاملة',
      'amount_label': 'المبلغ',
      'category_label': 'الفئة',
      'date_label': 'التاريخ',
      'notes_label': 'ملاحظات',
      'save_button': 'حفظ',
      'cancel_button': 'إلغاء',
      'income_type': 'دخل',
      'expense_type': 'مصروف',
      'paid_expense_toggle': 'تم الدفع',
      'received_income_toggle': 'تم الاستلام',
      'recurring_toggle': 'متكرر',
      'income_added': 'تم إضافة الدخل بنجاح',
      'expense_added': 'تم إضافة المصروف بنجاح',

      // Dashboard
      'score_label': 'النتيجة: {score} من 100',
      'cash_flow': 'التدفق النقدي',

      // Financial Health Service
      'health_grade_A_plus': 'ممتاز! أنت في أفضل حالة مالية 🌟',
      'health_grade_A': 'رائع! صحتك المالية ممتازة 💪',
      'health_grade_B': 'جيد جداً! استمر في التحسين 👍',
      'health_grade_C': 'متوسط - هناك مجال للتحسين 📈',
      'health_grade_D': 'تحتاج للانتباه - راجع نفقاتك ⚠️',
      'health_grade_F': 'حالة حرجة - ابدأ بخطوات صغيرة اليوم 🚨',
      'liabilities': 'الالتزامات',
      
      'rec_increase_savings': 'زيادة معدل الادخار',
      'rec_increase_savings_msg': 'معدل ادخارك الحالي {rate}%. حاول الوصول لـ 20% على الأقل.',
      'rec_excellent_savings': 'معدل ادخار ممتاز!',
      'rec_excellent_savings_msg': 'أنت تدخر {rate}% من دخلك. استمر!',
      'rec_reduce_debt': 'تقليل الديون',
      'rec_reduce_debt_msg': 'نسبة الدين للدخل {ratio}%. يجب أن تكون أقل من 36%.',
      'rec_emergency_fund': 'صندوق الطوارئ',
      'rec_emergency_fund_msg': 'لديك تغطية {months} أشهر فقط. استهدف 6 أشهر على الأقل.',
      'rec_strong_emergency': 'صندوق طوارئ قوي!',
      'rec_strong_emergency_msg': 'لديك تغطية {months} أشهر. أمان مالي ممتاز!',
      'rec_diversify_invest': 'تنويع الاستثمارات',
      'rec_diversify_invest_msg': 'لديك {count} نوع استثمار فقط. التنويع يقلل المخاطر.',
      'rec_budget_adherence': 'الالتزام بالميزانية',
      'rec_budget_adherence_msg': 'إنفاقك يتجاوز الميزانية المخططة. راجع بنود الإنفاق.',

      // Report Service (PDF)
      'pdf_financial_report': 'تقرير مالي',
      'pdf_period': 'الفترة',
      'pdf_income': 'الدخل',
      'pdf_expense': 'المصاريف',
      'pdf_net': 'الصافي',
      'pdf_date': 'التاريخ',
      'pdf_category': 'الفئة',
      'pdf_desc': 'الوصف',
      'pdf_amount': 'المبلغ',
      'pdf_type': 'النوع',
      
      // Investment Sheet
      'add_investment_title': 'إضافة استثمار',
      'edit_investment_title': 'تعديل الاستثمار',
      'asset_name': 'اسم الأصل',
      'platform_wallet': 'المنصة/المحفظة',
      'quantity': 'الكمية',
      'purchased_value': 'القيمة المشتراة (الإجمالي)',
      'purchased_hint': 'كم دفعت؟',
      'current_value': 'القيمة الحالية (الإجمالي)',
      'current_hint': 'كم تساوي الآن؟',
      'save_investment': 'حفظ الاستثمار',
      'delete_investment': 'حذف الاستثمار',
      'not_specified': 'غير محدد',

      // Recurring & Notifications
      'auto_bill': 'فاتورة تلقائية',
      'bill_reminder_title': 'تذكير الفواتير',
      'bill_reminder_body': 'لديك {count} فواتير تستحق قريباً',
      
      // Debts Screen
      'total_remaining': 'إجمالي الديون المتبقية',
      'payoff_progress': 'التقدم في السداد',

      // Debt Strategy
      'debt_strategy_title': 'استراتيجية سداد الديون',
      'strategy_snowball': 'كرة الثلج (الأصغر رصيداً أولاً)',
      'strategy_avalanche': 'الانهيار الجليدي (الأعلى فائدة أولاً)',
      'extra_payment': 'دفعة شهرية إضافية',
      'payoff_results': 'نتائج السداد',
      'total_interest': 'إجمالي الفوائد المدفوعة',
      'time_to_freedom': 'الزمن حتى الحرية المالية',
      'months': 'شهر',

      'saved_interest': 'الفوائد الموفـرة',
      'original_amount': 'المبلغ الأصلي',
      'paid_amount': 'المسدد',
      'remaining_amount': 'المتبقي',
      'overdue': 'متأخر',
      'paid_status': 'مسدد',
      'due_date_label': 'استحقاق',
      'no_debts': 'لا توجد ديون',
      'add_debt_button': 'أضف دين',

      // Missing Debt Strategy Keys Fixed
      'strategy_snowball_subtitle': 'ابدأ بالأصغر',
      'strategy_snowball_desc': 'سدد أصغر الديون أولاً لتحقيق انتصارات سريعة.',
      'strategy_avalanche_subtitle': 'الفائدة الأعلى',
      'strategy_avalanche_desc': 'سدد الديون ذات الفائدة الأعلى أولاً لتوفير المال.',
      'payoff_order': 'ترتيب السداد',
      'order_snowball_desc': 'من الأصغر إلى الأكبر',
      'order_avalanche_desc': 'الأعلى فائدة أولاً',
      'payoff_schedule': 'جدول السداد',
      'select_strategy': 'اختر الاستراتيجية',
      'min_monthly': 'الحد الأدنى الشهري',
      'months_payoff': 'أشهر حتى السداد',
      
      // Budget Screen
      'monthly_budget': 'الميزانية الشهرية',
      'planned': 'مخطط',
      'actual': 'فعلي',
      'budget_items': 'بنود الميزانية',
      'income_planned': 'دخل مخطط',
      'expense_planned': 'مصروف مخطط',
      'add_budget_item': 'إضافة بند ميزانية',
      'edit_budget_item': 'تعديل البند',
      'item_name': 'اسم البند',
      'item_type': 'النوع',
      'expected_monthly': 'القيمة الشهرية المتوقعة',
      
      // Investment Screen
      'investment_portfolio': 'المحفظة الاستثمارية',
      'assets': 'الأصول',
      'distribution': 'التوزيع',
      'total_value': 'القيمة الإجمالية',
      'add_investment': 'إضافة استثمار',
      
      // Savings Screen
      'total_savings': 'إجمالي المدخرات',
      'no_savings': 'لا توجد مدخرات',
      'add_savings_button': 'أضف هدف ادخار',
      'new_savings_title': 'هدف ادخار جديد',
      'edit_savings_title': 'تعديل الهدف',
      'goal_label': 'اسم الهدف (مثال: سيارة)',
      'savings_type_label': 'نوع الادخار',
      'current_saved_label': 'المبلغ المدخر حالياً',
      'target_amount_label': 'المبلغ المستهدف',
      'start_date_label': 'تاريخ البدء',
      'end_date_label': 'تاريخ الانتهاء',
      'delete_savings': 'حذف الهدف',
      'save_savings': 'حفظ الهدف',
      'savings_added': 'تم إضافة هدف الادخار',

      // Investment Screen Stats
      'assets_count': 'عدد الأصول/span>',
      'asset_types': 'الأنواع',
      'capital': 'رأس المال',
      'no_investments': 'لا توجد استثمارات',
      'new_asset_button': 'أصل جديد',
      'add_investment_button': 'أضف استثمار',
      'investment_saved': 'تم حفظ الاستثمار بنجاح',

      // Net Worth
      'net_worth_trend': 'اتجاه صافي الثروة',
      'asset_liability_dist': 'توزيع الأصول والالتزامات',
      'relative_dist': 'التوزيع النسبي',
      'current_net_worth_label': 'صافي الثروة الحالي',
      'last_n_months': 'آخر {count} أشهر',
      'legend_investments': 'استثمارات',
      'legend_savings': 'مدخرات',
      'legend_debts': 'ديون',
      'tip_liability_high': 'التزاماتك تتجاوز أصولك. ركز على سداد الديون.',
      'tip_debt_high': 'نسبة الديون مرتفعة. حاول زيادة المدخرات.',
      'tip_good': 'أنت في وضع مالي جيد! استمر في الاستثمار.',
      'payment_success': 'تم تسجيل الدفعة بنجاح',
      'project_name': 'اسم المشروع',
      'client_name': 'اسم العميل',
      'total_amount': 'المبلغ الإجمالي',
      'paid_amount': 'المبلغ المدفوع',
      'edit_project': 'تعديل المشروع',
      'delete': 'حذف',

      // Debts
      'debts_title': 'الديون',
      'add_debt_title': 'إضافة دين جديد',
      'edit_debt_title': 'تعديل الدين',
      'creditor_label': 'الدائن',
      'reason_label': 'السبب',
      'due_date_label': 'تاريخ الاستحقاق',

      // Goals
      'add_goal_title': 'إضافة هدف جديد',
      'edit_goal_title': 'تعديل الهدف',
      'goal_name_label': 'اسم الهدف',
      'source_label': 'المصدر/المكان',
      'total_cost_label': 'التكلفة الإجمالية',
      'saved_amount_label': 'المبلغ المدخر',
      'expected_date_label': 'التاريخ المتوقع',

      // Debt Strategy
      'select_strategy': 'اختر الاستراتيجية',
      'strategy_snowball_subtitle': 'ابدأ بالأصغر',
      'strategy_snowball_desc': 'سدد الديون الأصغر أولاً لتحقيق انتصارات سريعة.',
      'strategy_avalanche_subtitle': 'الفائدة الأعلى',
      'strategy_avalanche_desc': 'سدد الديون ذات الفائدة الأعلى أولاً لتوفير المال.',
      'payoff_schedule': 'جدول السداد',
      'payoff_order': 'ترتيب السداد',
      'order_snowball_desc': 'من الأصغر للأكبر (دافع نفسي)',
      'order_avalanche_desc': 'من الأعلى فائدة للأقل (توفير مالي)',
      
      // Net Worth
      'period_3m': '3 أشهر',
      'period_6m': '6 أشهر',
      'period_1y': 'سنة',
      'legend_investments': 'الاستثمارات',
      'legend_savings': 'المدخرات',
      'legend_debts': 'الديون',
      'tip_liability_high': 'التزاماتك تتجاوز أصولك. ركز على سداد الديون أولاً.',
      'tip_debt_high': 'نسبة الديون مرتفعة. حاول زيادة مدخراتك وتقليل الديون.',
      'tip_good': 'أنت في وضع مالي جيد! استمر في الاستثمار والادخار.',
      'tip_emergency': 'ابدأ ببناء صندوق طوارئ يغطي 3-6 أشهر من نفقاتك.',
      'payment_amount_label': 'مبلغ الدفعة',
      'record_payment': 'تسجيل دفعة',
      'confirm': 'تأكيد',
      'grade': 'التقدير',
      'health_score_msg': 'وضعك المالي يبدو جيداً!',
      'investment_saved': 'تم حفظ الاستثمار بنجاح',
      'investment_deleted': 'تم حذف الاستثمار بنجاح',

      // AI
      'ai_advisor_desc': 'احصل على نصائح مالية مخصصة',
      'ai_welcome': 'اسألني أي شيء عن وضعك المالي!',
      'ask_ai_hint': 'اكتب سؤالك هنا...',
      
      // Missing Keys Fixed
      'total_debt_label': 'إجمالي الديون',
      'months_to_payoff': 'شهر للسداد',
      'extra_payment_hint': 'مثال: 500',
      'monthly_suffix': 'شهرياً',
      'required_monthly': 'المطلوب شهرياً',
      'months_remaining': 'شهر متبقي',
      'saved_of_total': 'تم توفير {saved} من {total}',
      'deposit_label': 'إيداع',
      'milestone_completed': '🎉 تم تحقيق الهدف!',
      'milestone_75': '🔥 75% - دفعة أخيرة!',
      'milestone_50': '✨ 50% - نصف الطريق!',
      'milestone_25': '💪 25% - بداية قوية!',

      // Onboarding
      'onboarding_title_1': 'مرحباً بك في\nمدير أموالي',
      'onboarding_desc_1': 'تطبيقك الشخصي لإدارة الأموال بسهولة واحترافية.',
      'onboarding_title_2': 'تتبع مصروفاتك',
      'onboarding_desc_2': 'سجل كل معاملة، صنفها، واعرف أين تذهب أموالك بالضبط.',
      'onboarding_title_3': 'حقق أهدافك',
      'onboarding_desc_3': 'خطط للمستقبل، ادخر لأهداف كبيرة، وراقب نمو ثروتك.',
      'start_now': 'ابدأ الآن',
      'next': 'التالي',

      // Upcoming Bills
      'upcoming_bills': 'فواتير مستحقة',
      'due_late': 'متاخر {days} يوم',
      'due_future': 'بعد {days} يوم',
      'due_today': 'اليوم',
      'pending': 'معلق',
      
      // Subscriptions
      'subscriptions': 'الاشتراكات',
      'monthly': 'شهري',
      'yearly': 'سنوي',
      'upcoming': 'قريباً',
      'all': 'الكل',
      'no_subscriptions': 'لا توجد اشتراكات',
      'add': 'إضافة',
      'weekly': 'أسبوعي',
      
      // Achievements & Gamification
      'achievements': 'الإنجازات',
      'unlocked': 'مفتوح',
      'locked': 'مقفل',
      'streak': 'سلسلة',
      'points': 'نقاط',
      'level': 'المستوى',
      'your_level': 'مستواك',
      
      // Forecasting
      'forecast': 'التوقعات',
      'cash_flow_forecast': 'توقعات التدفق النقدي',
      'predicted_balance': 'الرصيد المتوقع',
      'balance_warning': 'تحذير الرصيد',
      
      // Receipt Scanner
      'scan_receipt': 'مسح الإيصال',
      'scan_receipt_desc': 'التقط صورة للإيصال لاستخراج بيانات المصروف تلقائياً',
      'tap_to_capture': 'اضغط لالتقاط أو اختيار إيصال',
      'gallery': 'المعرض',
      'camera': 'الكاميرا',
      'processing': 'جاري معالجة الإيصال...',
      'data_extracted': 'تم استخراج البيانات',
      'merchant': 'التاجر',
      'create_expense': 'إنشاء مصروف',
      'expense_created': 'تم إنشاء المصروف بنجاح!',
      
      // More Screen Section Headers
      'quick_actions': 'إجراءات سريعة',
      'analytics': 'التحليلات والرؤى',
      'money_management': 'إدارة الأموال',
      
      // Missing Keys
      'add_project': 'إضافة مشروع',
      'advance_payment': 'دفعة مقدمة',
      'agreed_amount': 'المبلغ المتفق عليه',
      'appearance': 'المظهر',
      'data': 'البيانات',
      'date': 'التاريخ',
      'interest_rate': 'معدل الفائدة',
      'savings_title': 'المدخرات',
      'status': 'الحالة',
      
      // Budget Screen Missing Keys
      'planned_income': 'الدخل المخطط',
      'planned_expenses': 'المصروفات المخططة',
      'planned_savings': 'الادخار المستهدف',
      'budget_vs_actual': 'الميزانية مقابل الفعلي',
      'expense_allocation': 'توزيع المصروفات',
      'add_item': 'إضافة',
      'income_sources': 'مصادر الدخل',
      'expense_categories': 'فئات المصروفات',
      'carryover_from_previous': 'مرحّل من الشهر السابق',
      'available_balance': 'الرصيد المتاح',
      'expenses': 'المصروفات',
      
      // Calendar Screen
      'financial_calendar': 'التقويم المالي',
      'no_transactions_today': 'لا توجد معاملات في هذا اليوم',
      
      // Budget Add Dialog
      'monthly_amount': 'المبلغ الشهري',
      'apply_all_months': 'تطبيق على جميع الأشهر',
      'same_amount_monthly': 'نفس المبلغ كل شهر',
      'current_month_only': 'الشهر الحالي فقط',
      'item_name': 'اسم البند',
      
      // Hardcoded strings fixes
      'interest_label': 'فائدة',
      'months_suffix': 'شهر',
      'interest_paid': 'فوائد',
      'strategy_comparison': 'مقارنة الاستراتيجيات',
      'snowball_label': 'كرة الثلج',
      'avalanche_label': 'الانهيار',
      'developed_by': 'تم التطوير بواسطة',
      'developer_name': 'مارك نادر',
      'app_name': 'ماي سبند أطلس',
      'app_version': 'الإصدار 2.0.0',
      'bybit_card': 'بطاقة Bybit',
      'bybit_card_subtitle': 'تتبع مصاريف البطاقة المشتركة',
      'no_transactions_yet': 'لا توجد معاملات بعد',
      'type_to_search': 'اكتب للبحث...',
      'no_results': 'لا توجد نتائج',
      'no_expense_data': 'لا توجد بيانات مصاريف',
    },
  };


  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
