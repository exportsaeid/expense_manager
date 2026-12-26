import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import '../providers/expense_provider.dart';
import '../utils/currency_formatter.dart';
import '../utils/persian_date_helper.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final now = Jalali.now();
    // ابتدای ماه شمسی جاری
    _startDate = PersianDateHelper.dateOnly(
      Jalali(now.year, now.month, 1).toDateTime(),
    );
    _endDate = PersianDateHelper.dateOnly(DateTime.now());
  }

  Future<void> _pickJalaliDate({required bool isStart}) async {
    final picked = await PersianDateHelper.pickDate(
      context,
      initialDate: isStart ? _startDate : _endDate,
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_startDate.isAfter(_endDate)) {
          _endDate = picked;
        }
      } else {
        _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
        if (_endDate.isBefore(_startDate)) {
          _startDate = PersianDateHelper.dateOnly(picked);
        }
      }
    });
  }

  Widget _buildDateFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickJalaliDate(isStart: true),
                icon: const Icon(Icons.date_range),
                label: Text(
                  'از: ${PersianDateHelper.format(_startDate)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickJalaliDate(isStart: false),
                icon: const Icon(Icons.event),
                label: Text(
                  'تا: ${PersianDateHelper.format(_endDate)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('گزارش هزینه‌ها'),
          backgroundColor: const Color(0xFF0D7377),
          foregroundColor: Colors.white,
        ),
        body: Consumer<ExpenseProvider>(
          builder: (context, provider, child) {
            final categories = provider.getCategoryTotals(
              start: _startDate,
              end: _endDate,
            );
            final filteredTotal =
                categories.values.fold(0.0, (sum, v) => sum + v);

            if (categories.isEmpty) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildDateFilters(),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('در این بازه هزینه‌ای ثبت نشده است'),
                    ),
                  ),
                ],
              );
            }

            final colors = [
              Colors.teal,
              Colors.orange,
              Colors.blue,
              Colors.purple,
              Colors.red,
              Colors.green,
              Colors.indigo,
              Colors.brown,
            ];

            final pieSections = categories.entries.map((e) {
              final index =
                  categories.keys.toList().indexOf(e.key) % colors.length;
              return PieChartSectionData(
                value: e.value,
                title: '${e.key}\n${formatCurrency(e.value)}',
                color: colors[index],
                radius: 80,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildDateFilters(),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          'مجموع بازه انتخابی: ${formatCurrency(filteredTotal)} تومان',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'نمودار دسته‌بندی‌ها',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 300,
                    child: PieChart(
                      PieChartData(
                        sections: pieSections,
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'خلاصه',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  ...categories.entries.map(
                    (e) => ListTile(
                      title: Text(e.key),
                      trailing: Text('${formatCurrency(e.value)} تومان'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
