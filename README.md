# مدیریت هزینه‌های روزانه (Expense Manager)

اپلیکیشن Flutter برای مدیریت هزینه‌های روزانه با پشتیبانی از تقویم شمسی، گزارش‌گیری و بکاپ.

## نحوه اجرا

1. پوشه را در Android Studio یا VS Code باز کنید.
2. دستورات زیر را اجرا کنید:

```bash
flutter clean
flutter pub get
flutter run
```

یا برای ساخت APK:

```bash
flutter build apk --release
```

## اطلاعات ورود پیش‌فرض
- نام کاربری: `admin`
- رمز عبور: `123456`

## تغییرات اعمال‌شده نسبت به نسخه قبلی
- اضافه شدن `WidgetsFlutterBinding.ensureInitialized()`
- رفع مشکل بازیابی فایل روی گوشی واقعی (استفاده از bytes به جای path)
- حذف تنظیمات پروکسی از gradle.properties
- استفاده از نسخه‌های پایدارتر AGP و Gradle
- بهبود مدیریت خطا
