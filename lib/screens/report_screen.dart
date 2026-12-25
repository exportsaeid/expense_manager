import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../providers/expense_provider.dart';
import '../utils/currency_formatter.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late DateTime _startDate;
  late DateTime _endDate;

  static const _monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  @override
  void initState() {
    super.initState();
    final now = Jalali.now();
    _startDate = Jalali(now.year, now.month, 1).toDateTime();
    _endDate = DateTime.now();
  }

  String _formatJalali(DateTime date) {
    final jalali = date.toJalali();
    return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickJalaliDate({required bool isStart}) async {
    final initial = (isStart ? _startDate : _endDate).toJalali();
    var year = initial.year;
    var month = initial.month;
    var day = initial.day;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final monthLength = Jalali(year, month).monthLength;
            if (day > monthLength) day = monthLength;
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title:
                    Text(isStart ? 'انتخاب تاریخ شروع' : 'انتخاب تاریخ پایان'),
                content: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: year,
                        decoration: const InputDecoration(labelText: 'سال'),
                        items: List.generate(
                          Jalali.now().year - 1399,
                          (index) => 1400 + index,
                        )
                            .map((value) => DropdownMenuItem(
                                  value: value,
                                  child: Text('$value'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => year = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: month,
                        decoration: const InputDecoration(labelText: 'ماه'),
                        items: List.generate(12, (index) => index + 1)
                            .map((value) => DropdownMenuItem(
                                  value: value,
                                  child: Text(_monthNames[value - 1]),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => month = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: day,
                        decoration: const InputDecoration(labelText: 'روز'),
                        items: List.generate(monthLength, (index) => index + 1)
                            .map((value) => DropdownMenuItem(
                                  value: value,
                                  child: Text('$value'),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => day = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('لغو'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('تأیید'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result == true) {
      final picked = Jalali(year, month, day).toDateTime();
      setState(() {
        if (isStart) {
          _startDate = DateTime(picked.year, picked.month, picked.day);
          if (_startDate.isAfter(_endDate)) {
            _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59);
          }
        } else {
          _endDate = DateTime(picked.year, picked.month, picked.day, 23, 59);
          if (_endDate.isBefore(_startDate)) {
            _startDate = DateTime(picked.year, picked.month, picked.day);
          }
        }
      });
    }
  }

  Widget _buildDateFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text(
              'بازه گزارش',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickJalaliDate(isStart: true),
                    icon: const Icon(Icons.date_range),
                    label: Text('از: ${_formatJalali(_startDate)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickJalaliDate(isStart: false),
                    icon: const Icon(Icons.event),
                    label: Text('تا: ${_formatJalali(_endDate)}'),
                  ),
                ),
              ],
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
          title: const Text('گزارش‌ها'),
          backgroundColor: const Color(0xFF0D7377),
          foregroundColor: Colors.white,
        ),
        body: Consumer<ExpenseProvider>(
          builder: (context, provider, _) {
            final categories = provider.getCategoryTotals(
              start: _startDate,
              end: _endDate,
            );
            final filteredTotal = categories.values.fold<double>(
              0,
              (sum, value) => sum + value,
            );
            if (categories.isEmpty) {
              return Column(
                children: [
                  _buildDateFilters(),
                  const Expanded(
                    child: Center(
                        child: Text('داده‌ای برای بازه انتخابی وجود ندارد')),
                  ),
                ],
              );
            }

            final colors = [
              Colors.teal,
              Colors.orange,
              Colors.blue,
              Colors.purple,
              Colors.green,
              Colors.red,
              Colors.amber,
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
