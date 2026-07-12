import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/transaction.dart';
import '../../services/transaction_service.dart';
import '../../services/notification_service.dart';

class AddIncomePage extends StatefulWidget {
  const AddIncomePage({super.key});

  @override
  State<AddIncomePage> createState() => _AddIncomePageState();
}

class _AddIncomePageState extends State<AddIncomePage> {
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _categoryController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _nameError;
  String? _dateError;
  String? _categoryError;
  String? _amountError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: now, firstDate: DateTime(2020), lastDate: now);
    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _save() async {
    if (_isSubmitting) return;

    setState(() {
      _nameError = null;
      _dateError = null;
      _categoryError = null;
      _amountError = null;
    });

    final name = _nameController.text.trim();
    final date = _dateController.text.trim();
    final category = _categoryController.text.trim();
    final amountText = _amountController.text.trim();
    final description = _noteController.text.trim();

    if (name.isEmpty) { setState(() => _nameError = 'Nama wajib diisi'); return; }
    if (date.isEmpty) { setState(() => _dateError = 'Tanggal wajib diisi'); return; }
    if (category.isEmpty) { setState(() => _categoryError = 'Kategori wajib diisi'); return; }
    if (amountText.isEmpty) { setState(() => _amountError = 'Nominal harus berupa angka lebih dari 0'); return; }
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) { setState(() => _amountError = 'Nominal harus berupa angka lebih dari 0'); return; }

    setState(() => _isSubmitting = true);

    final desc = description.isEmpty ? name : description;

    try {
      await TransactionService.instance.addTransaction(Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        ownerId: '',
        type: 'income',
        amount: amount,
        category: category,
        date: date,
        description: desc,
      ));

      if (!mounted) return;

      NotificationService.instance.addFromSystem(
        'Pemasukan Baru',
        'Pemasukan sebesar Rp ${amount.toStringAsFixed(0)} telah dicatat.',
        'transaction',
        targetRoute: '/finance',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pemasukan berhasil dicatat'), backgroundColor: AppColors.success),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: AppColors.danger),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pemasukan'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Field(label: 'Nama', controller: _nameController, hint: 'Contoh: Penjualan produk', error: _nameError),
            const SizedBox(height: 16),
            _Field(
              label: 'Tanggal',
              controller: _dateController,
              hint: 'Pilih tanggal',
              error: _dateError,
              readOnly: true,
              onTap: _pickDate,
              suffixIcon: const Icon(Icons.calendar_today, size: 20),
            ),
            const SizedBox(height: 16),
            _Field(
              label: 'Kategori',
              controller: _categoryController,
              hint: 'Pilih kategori',
              error: _categoryError,
            ),
            const SizedBox(height: 16),
            _Field(label: 'Jumlah', controller: _amountController, hint: 'Rp 0', error: _amountError, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _Field(label: 'Catatan (opsional)', controller: _noteController, hint: 'Deskripsi transaksi', maxLines: 3),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _save,
              child: _isSubmitting
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Simpan Pemasukan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final String? error;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final int maxLines;
  final TextInputType? keyboardType;
  const _Field({required this.label, required this.controller, required this.hint, this.error, this.readOnly = false, this.onTap, this.suffixIcon, this.maxLines = 1, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
