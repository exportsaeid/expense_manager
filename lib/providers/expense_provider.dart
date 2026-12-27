import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/db_helper.dart';
import '../utils/persian_date_helper.dart';

class ExpenseProvider with ChangeNotifier {
  List<Expense> _expenses = [];
  final DBHelper _dbHelper = DBHelper.instance;

  List<Expense> get expenses => _expenses;

  Future<void> loadExpenses() async {
    try {
      _expenses = await _dbHelper.getAllExpenses();
      _expenses.sort((a, b) {
        final dateComparison = b.date.compareTo(a.date);
        if (dateComparison != 0) return dateComparison;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading expenses: $e');
      _expenses = [];
      notifyListeners();
    }
  }

  Future<void> addExpense(Expense expense) async {
    await _dbHelper.insertExpense(expense);
    await loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _dbHelper.updateExpense(expense);
    await loadExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await _dbHelper.deleteExpense(id);
    await loadExpenses();
  }

  /// مجموع هزینه‌های یک ماه شمسی (سال و ماه جلالی)
  double getTotalForJalaliMonth(int jalaliYear, int jalaliMonth) {
    return _expenses
        .where((e) =>
            PersianDateHelper.isInJalaliMonth(e.date, jalaliYear, jalaliMonth))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// سازگاری با کد قدیمی
  double getTotalForMonth(int year, int month) {
    return getTotalForJalaliMonth(year, month);
  }

  Map<String, double> getCategoryTotals({DateTime? start, DateTime? end}) {
    Map<String, double> totals = {};
    for (var expense in _expenses) {
      if (start != null && expense.date.isBefore(start)) continue;
      if (end != null && expense.date.isAfter(end)) continue;
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }
}
