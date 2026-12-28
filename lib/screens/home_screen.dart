import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import '../providers/expense_provider.dart';
import '../utils/currency_formatter.dart';
import '../utils/persian_date_helper.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _accentColor = Color(0xFF0D7377);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  void _editExpense(Expense expense) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
    );
  }

  Future<void> _deleteExpense(Expense expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف هزینه؟'),
        content: Text(expense.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('لغو'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (shouldDelete == true && expense.id != null && mounted) {
      await Provider.of<ExpenseProvider>(context, listen: false)
          .deleteExpense(expense.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7F7),
        appBar: AppBar(
          title: const Text(
            'هزینه‌های روزانه',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: const Color(0xFFF5F7F7),
          foregroundColor: const Color(0xFF183536),
          elevation: 0,
          actions: [
            IconButton(
              tooltip: 'گزارش‌ها',
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportScreen()),
              ),
            ),
            IconButton(
              tooltip: 'تنظیمات',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: Consumer<ExpenseProvider>(
          builder: (context, provider, child) {
            final now = Jalali.now();
            final monthlyTotal = provider.getTotalForJalaliMonth(
              now.year,
              now.month,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _buildMonthlySummary(now, monthlyTotal),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'تراکنش‌های اخیر',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF183536),
                        ),
                      ),
                    ),
                    Text(
                      '${provider.expenses.length} مورد',
                      style: TextStyle(
                        color: Colors.blueGrey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.expenses.isEmpty)
                  _buildEmptyState()
                else
                  _buildExpenseTable(provider.expenses),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const Text('ثبت هزینه'),
        ),
      ),
    );
  }

  Widget _buildMonthlySummary(Jalali now, double monthlyTotal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _accentColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined,
                  size: 19, color: Colors.white70),
              const SizedBox(width: 8),
              Text(
                '${now.formatter.mN} ${now.year}',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'مجموع هزینه‌های این ماه',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            formatCurrency(monthlyTotal),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 2),
          const Text('تومان', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 42, color: Colors.blueGrey.shade300),
          const SizedBox(height: 12),
          const Text(
            'هنوز هزینه‌ای ثبت نشده است',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'با زدن دکمهٔ «ثبت هزینه» اولین مورد را اضافه کنید.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseTable(List<Expense> expenses) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE3EBEA)),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: const Color(0xFFEDF4F3),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
            child: _buildTableColumns(
              details: const Text(
                'شرح',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              amount: const Text(
                'مبلغ',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              date: const Text(
                'تاریخ',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              actions: const SizedBox(width: 36),
            ),
          ),
          for (var index = 0; index < expenses.length; index++) ...[
            if (index > 0) const Divider(height: 1, indent: 12, endIndent: 12),
            _buildExpenseRow(expenses[index]),
          ],
        ],
      ),
    );
  }

  Widget _buildExpenseRow(Expense expense) {
    final time = '${expense.date.hour.toString().padLeft(2, '0')}:'
        '${expense.date.minute.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: () => _editExpense(expense),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: _buildTableColumns(
          details: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF183536),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                expense.description.isEmpty
                    ? 'بدون توضیحات'
                    : expense.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 11),
              ),
            ],
          ),
          amount: Column(
            children: [
              Text(
                formatCurrency(expense.amount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFB54747),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const Text(
                'تومان',
                style: TextStyle(color: Colors.blueGrey, fontSize: 10),
              ),
            ],
          ),
          date: Column(
            children: [
              Text(
                PersianDateHelper.format(expense.date),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11),
              ),
              Text(
                time,
                style: TextStyle(
                  color: Colors.blueGrey.shade500,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          actions: SizedBox(
            width: 36,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              iconSize: 19,
              icon: const Icon(Icons.more_vert),
              onSelected: (action) {
                if (action == 'edit') {
                  _editExpense(expense);
                } else {
                  _deleteExpense(expense);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableColumns({
    required Widget details,
    required Widget amount,
    required Widget date,
    required Widget actions,
  }) {
    return Row(
      children: [
        Expanded(flex: 3, child: details),
        Expanded(flex: 2, child: amount),
        Expanded(flex: 2, child: date),
        actions,
      ],
    );
  }
}
