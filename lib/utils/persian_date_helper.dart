import 'package:flutter/material.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'dart:ui' as ui;

/// هلپر تاریخ شمسی — مشابه پروژه Smart Agro Transport
/// از Jalali.fromDateTime استفاده می‌کند تا با extensionهای تکراری
/// shamsi_date و persian_datetime_picker تداخل نداشته باشد.
class PersianDateHelper {
  static const Color _primary = Color(0xFF0D7377);

  /// تبدیل امن DateTime به Jalali (بدون extension)
  static Jalali _j(DateTime date) => Jalali.fromDateTime(date);

  /// تاریخ امروز به صورت رشته شمسی
  static String getCurrentDate() {
    final j = Jalali.now();
    return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
  }

  /// تبدیل DateTime میلادی به رشته شمسی با صفر پیش‌رو
  static String format(DateTime date) {
    final j = _j(date);
    return '${j.year}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
  }

  /// نمایش تاریخ، ساعت، دقیقه و ثانیه شمسی
  static String formatWithTime(DateTime date) {
    final dateText = format(date);
    final timeText =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:'
        '${date.second.toString().padLeft(2, '0')}';
    return '$dateText - $timeText';
  }

  /// تبدیل DateTime به رشته کامل شمسی (مثلاً پنجشنبه ۴ دی ۱۴۰۴)
  static String formatFull(DateTime date) {
    return _j(date).formatFullDate();
  }

  /// تبدیل DateTime به Jalali
  static Jalali toJalali(DateTime date) => _j(date);

  /// نرمال‌سازی به نیمه‌شب محلی (بدون ساعت)
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// نام ماه شمسی
  static String monthName(DateTime date) {
    return _j(date).formatter.mN;
  }

  /// انتخاب تاریخ با DatePicker شمسی حرفه‌ای
  static Future<DateTime?> pickDate(
    BuildContext context, {
    DateTime? initialDate,
    Jalali? firstDate,
    Jalali? lastDate,
  }) async {
    final Jalali initial = _j(initialDate ?? DateTime.now());
    final Jalali first = firstDate ?? Jalali(1390, 1);
    final Jalali last = lastDate ?? Jalali(1450, 12);

    Jalali? picked = await showPersianDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            datePickerTheme: DatePickerThemeData(
              headerBackgroundColor: _primary,
              headerForegroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: _primary,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          child: Directionality(
            textDirection: ui.TextDirection.rtl,
            child: child!,
          ),
        );
      },
    );

    if (picked == null) return null;

    final dt = picked.toDateTime();
    return DateTime(dt.year, dt.month, dt.day);
  }

  /// آیا دو تاریخ در یک ماه شمسی هستند؟
  static bool isSameJalaliMonth(DateTime a, DateTime b) {
    final ja = _j(a);
    final jb = _j(b);
    return ja.year == jb.year && ja.month == jb.month;
  }

  /// آیا تاریخ در ماه شمسی مشخص است؟
  static bool isInJalaliMonth(DateTime date, int jalaliYear, int jalaliMonth) {
    final j = _j(date);
    return j.year == jalaliYear && j.month == jalaliMonth;
  }
}
