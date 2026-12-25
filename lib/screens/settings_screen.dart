import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../database/db_helper.dart';
import '../providers/expense_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _oldPassController.dispose();
    _newPassController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString('password') ?? '123456';
    if (_oldPassController.text == current) {
      if (_newPassController.text.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('رمز جدید نمی‌تواند خالی باشد')),
          );
        }
        return;
      }
      if (_newPassController.text.length < 3) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('رمز جدید باید حداقل ۳ کاراکتر باشد')),
          );
        }
        return;
      }
      await prefs.setString('password', _newPassController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('رمز عبور تغییر کرد')),
        );
        _oldPassController.clear();
        _newPassController.clear();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('رمز فعلی اشتباه است')),
        );
      }
    }
  }

  Future<void> _backup() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await DBHelper.instance.close();
      final dbPath = await DBHelper.instance.getDbPath();
      final file = File(dbPath);
      if (await file.exists()) {
        final timestamp = DateTime.now()
            .toIso8601String()
            .replaceAll(':', '-')
            .split('.')
            .first;
        final savedPath = await FilePicker.platform.saveFile(
          dialogTitle: 'ذخیره فایل بکاپ',
          fileName: 'expense_backup_$timestamp.db',
          type: FileType.custom,
          allowedExtensions: const ['db'],
          bytes: await file.readAsBytes(),
        );
        if (savedPath != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('بکاپ در محل انتخابی ذخیره شد')),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فایل دیتابیس یافت نشد')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در بکاپ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restore() async {
    if (_isBusy) return;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        final pickedFile = File(result.files.single.path!);

        if (!mounted) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('بازیابی اطلاعات'),
            content: const Text(
              'با بازیابی اطلاعات، تمامی هزینه‌های فعلی با فایل پشتیبان جایگزین خواهند شد. ادامه می‌دهید؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('لغو'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child:
                    const Text('بازیابی', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );

        if (confirm == true) {
          setState(() => _isBusy = true);
          await DBHelper.instance.close();
          final dbPath = await DBHelper.instance.getDbPath();

          await pickedFile.copy(dbPath);

          if (!mounted) return;
          final messenger = ScaffoldMessenger.of(context);
          await Provider.of<ExpenseProvider>(context, listen: false)
              .loadExpenses();
          if (!mounted) return;
          messenger.showSnackBar(
            const SnackBar(content: Text('بازیابی اطلاعات با موفقیت انجام شد')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا در بازیابی: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تنظیمات'),
          backgroundColor: const Color(0xFF0D7377),
          foregroundColor: Colors.white,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'تغییر رمز عبور',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _oldPassController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'رمز فعلی',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _newPassController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'رمز جدید',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _isBusy ? null : _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0D7377),
              ),
              child: const Text(
                'تغییر رمز',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const Divider(height: 32),
            const Text(
              'بکاپ و بازیابی دیتابیس',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isBusy ? null : _backup,
              icon: const Icon(Icons.backup, color: Colors.white),
              label: const Text(
                'بکاپ دستی (انتخاب محل ذخیره)',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isBusy ? null : _restore,
              icon: const Icon(Icons.restore, color: Colors.white),
              label: const Text(
                'بازیابی از فایل',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            const SizedBox(height: 16),
            const Text(
              'نکته: پس از بازیابی، برنامه را کاملاً ببندید و دوباره باز کنید.',
              style: TextStyle(color: Colors.grey),
            ),
            const Divider(height: 32),
            const ListTile(
              title: Text('درباره برنامه'),
              subtitle: Text('مدیریت هزینه‌های روزانه\nنسخه 1.0.0'),
            ),
          ],
        ),
      ),
    );
  }
}
