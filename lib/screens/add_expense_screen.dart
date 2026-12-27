import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/currency_formatter.dart';
import '../utils/persian_date_helper.dart';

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
    _selectedDate = widget.expense != null
        ? PersianDateHelper.dateOnly(widget.expense!.date)
        : PersianDateHelper.dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await PersianDateHelper.pickDate(
      context,
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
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
      final originalDate = widget.expense?.date;
      final timeSource = originalDate ?? DateTime.now();
      final dateToSave = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        timeSource.hour,
        timeSource.minute,
        timeSource.second,
        timeSource.millisecond,
        timeSource.microsecond,
      );
      final expense = Expense(
        id: widget.expense?.id,
        amount: amount,
        category: _category,
        description: desc.isEmpty ? _category : desc,
        date: dateToSave,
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
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                decoration: const InputDecoration(
                  labelText: 'مبلغ (تومان)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'مبلغ را وارد کنید';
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
                  'تاریخ: ${PersianDateHelper.format(_selectedDate)}',
                ),
                subtitle: Text(
                  PersianDateHelper.formatFull(_selectedDate),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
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
