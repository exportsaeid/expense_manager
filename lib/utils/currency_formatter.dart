import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;

String formatCurrency(double amount) {
  final formatter = intl.NumberFormat('#,###', 'en_US');
  return formatter.format(amount);
}

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final number = int.parse(cleanText);
    final formatter = intl.NumberFormat('#,###', 'en_US');
    final newText = formatter.format(number);

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
