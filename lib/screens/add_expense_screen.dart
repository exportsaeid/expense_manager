import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/currency_formatter.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descController;
  late final TextEditingController _noteController;
  late String _category;
  late DateTime _selectedDate;

  static const int _lastSelectableJalaliYear = 1410;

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

  final List<String> _categories = [
    'غذا',
    'حمل و نقل',
    'خرید',
    'قبوض',
    'سرگرمی',
    'بهداشت',
    'سایر',
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text:
          widget.expense != null ? formatCurrency(widget.expense!.amount) : '',
    );
    _descController = TextEditingController(
      text: widget.expense != null ? widget.expense!.description : '',
    );
    _noteController = TextEditingController(
      text: widget.expense != null ? (widget.expense!.note ?? '') : '',
    );
    _category =
        widget.expense != null && _categories.contains(widget.expense!.category)
            ? widget.expense!.category
            : _categories[0];
    _selectedDate =
        widget.expense != null ? widget.expense!.date : DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final initial = _selectedDate.toJalali();
    var selectedYear = initial.year;
    var selectedMonth = initial.month;
    var selectedDay = initial.day;
    var visibleYear = initial.year;
    var visibleMonth = initial.month;

    final picked = await showDialog<Jalali>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final monthLength = Jalali(visibleYear, visibleMonth).monthLength;
            final firstWeekday =
                (Jalali(visibleYear, visibleMonth, 1).toDateTime().weekday +
                        1) %
                    7;
            final cells = firstWeekday + monthLength;
            final rowCount = (cells / 7).ceil();
            const weekDays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('انتخاب تاریخ شمسی'),
                content: SizedBox(
                  width: 320,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'ماه قبل',
                            onPressed: visibleYear == 1399 && visibleMonth == 1
                                ? null
                                : () {
                                    setDialogState(() {
                                      if (visibleMonth == 1) {
                                        visibleMonth = 12;
                                        visibleYear--;
                                      } else {
                                        visibleMonth--;
                                      }
                                    });
                                  },
                            icon: const Icon(Icons.chevron_right),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: visibleMonth,
                                    items: List.generate(
                                      12,
                                      (index) => DropdownMenuItem(
                                        value: index + 1,
                                        child: Text(_monthNames[index]),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setDialogState(
                                            () => visibleMonth = value);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: visibleYear,
                                    items: List.generate(
                                      _lastSelectableJalaliYear - 1398,
                                      (index) => DropdownMenuItem(
                                        value: 1399 + index,
                                        child: Text('${1399 + index}'),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setDialogState(
                                            () => visibleYear = value);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'ماه بعد',
                            onPressed:
                                visibleYear == _lastSelectableJalaliYear &&
                                        visibleMonth == 12
                                    ? null
                                    : () {
                                        setDialogState(() {
                                          if (visibleMonth == 12) {
                                            visibleMonth = 1;
                                            visibleYear++;
                                          } else {
                                            visibleMonth++;
                                          }
                                        });
                                      },
                            icon: const Icon(Icons.chevron_left),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: weekDays
                            .map((name) => Expanded(
                                  child: Text(
                                    name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 4),
                      for (var row = 0; row < rowCount; row++)
                        Row(
                          children: List.generate(7, (column) {
                            final index = row * 7 + column;
                            final day = index - firstWeekday + 1;
                            if (day < 1 || day > monthLength) {
                              return const Expanded(
                                  child: SizedBox(height: 44));
                            }

                            final isSelected = visibleYear == selectedYear &&
                                visibleMonth == selectedMonth &&
                                day == selectedDay;

                            return Expanded(
                              child: SizedBox(
                                height: 44,
                                child: Material(
                                  color: isSelected
                                      ? const Color(0xFF0D7377)
                                      : Colors.transparent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () {
                                      setDialogState(() {
                                        selectedYear = visibleYear;
                                        selectedMonth = visibleMonth;
                                        selectedDay = day;
                                      });
                                    },
                                    child: Center(
                                      child: Text(
                                        '$day',
                                        style: TextStyle(
                                          color:
                                              isSelected ? Colors.white : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('لغو'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final monthLength =
                          Jalali(visibleYear, visibleMonth).monthLength;
                      Navigator.pop(
                        dialogContext,
                        Jalali(
                          visibleYear,
                          visibleMonth,
                          selectedDay > monthLength ? monthLength : selectedDay,
                        ),
                      );
                    },
                    child: const Text('تأیید'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (picked != null) {
      final normalizedPicked = picked.toDateTime();
      final normalized = DateTime(
        normalizedPicked.year,
        normalizedPicked.month,
        normalizedPicked.day,
      );
      setState(() => _selectedDate = normalized);
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final amount =
          double.tryParse(_amountController.text.replaceAll(',', ''));
      if (amount == null || amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('مبلغ معتبر وارد کنید')),
        );
        return;
      }
      final desc = _descController.text.trim();
      final expense = Expense(
        id: widget.expense?.id,
        amount: amount,
        category: _category,
        description: desc.isEmpty ? _category : desc,
        date: _selectedDate,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
      if (widget.expense == null) {
        Provider.of<ExpenseProvider>(context, listen: false)
            .addExpense(expense);
      } else {
        Provider.of<ExpenseProvider>(context, listen: false)
            .updateExpense(expense);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jalali = _selectedDate.toJalali();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.expense == null ? 'افزودن هزینه' : 'ویرایش هزینه'),
          backgroundColor: const Color(0xFF0D7377),
          foregroundColor: Colors.white,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [CurrencyInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'مبلغ (تومان)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'مبلغ را وارد کنید';
                  if (double.tryParse(v.replaceAll(',', '')) == null) {
                    return 'عدد معتبر وارد کنید';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'دسته‌بندی',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'توضیحات (اختیاری)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'یادداشت (اختیاری)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'تاریخ: ${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _selectDate,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade400),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7377),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  'ذخیره',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
