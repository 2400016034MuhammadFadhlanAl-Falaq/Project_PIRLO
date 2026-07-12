import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/transaction_service.dart';
import '../../widgets/state_views.dart';

class FinanceListPage extends StatefulWidget {
  const FinanceListPage({super.key});

  @override
  State<FinanceListPage> createState() => _FinanceListPageState();
}

class _FinanceListPageState extends State<FinanceListPage> {
  int _selectedTab = 0; // 0 = Pemasukan, 1 = Pengeluaran
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    TransactionService.instance.addListener(_onDataChanged);
    TransactionService.instance.loadTransactions();
  }

  @override
  void dispose() {
    TransactionService.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (_startDate ?? now) : (_endDate ?? now),
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _clearDates() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = TransactionService.instance;
    if (service.isLoading) return const LoadingState();
    if (service.error != null) {
      return ErrorState(message: service.error!, onRetry: () => service.loadTransactions());
    }

    var filtered = service.transactions.where((t) =>
        _selectedTab == 0 ? t.type == 'income' : t.type == 'expense').toList();

    if (_startDate != null || _endDate != null) {
      filtered = filtered.where((t) {
        final txDate = DateTime.tryParse(t.date);
        if (txDate == null) return false;
        if (_startDate != null && txDate.isBefore(_startDate!)) return false;
        if (_endDate != null) {
          final endOfDay = _endDate!.add(const Duration(days: 1));
          if (txDate.isAfter(endOfDay)) return false;
        }
        return true;
      }).toList();
    }

    return Stack(
      children: [
        Column(
      children: [
        // Segmented tab
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          decoration: BoxDecoration(
            color: AppColors.border.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(child: _TabButton(
                label: 'Pemasukan',
                isActive: _selectedTab == 0,
                activeColor: AppColors.success,
                onTap: () => setState(() => _selectedTab = 0),
              )),
              Expanded(child: _TabButton(
                label: 'Pengeluaran',
                isActive: _selectedTab == 1,
                activeColor: AppColors.danger,
                onTap: () => setState(() => _selectedTab = 1),
              )),
            ],
          ),
        ),

        // Date range filter
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              _DateFilterButton(
                label: _startDate != null ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}' : 'Dari Tanggal',
                onTap: () => _pickDate(isStart: true),
              ),
              const SizedBox(width: 8),
              _DateFilterButton(
                label: _endDate != null ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}' : 'Sampai Tanggal',
                onTap: () => _pickDate(isStart: false),
              ),
              if (_startDate != null || _endDate != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _clearDates,
                  child: const Icon(Icons.close, size: 18, color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),

        // Report link
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text('Riwayat Transaksi', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: () => context.push('/finance/report'),
                icon: const Icon(Icons.bar_chart, size: 18),
                label: const Text('Lihat Laporan'),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(
                  icon: _selectedTab == 0 ? Icons.arrow_downward : Icons.arrow_upward,
                  message: _selectedTab == 0 ? 'Belum ada pemasukan' : 'Belum ada pengeluaran',
                  actionLabel: _selectedTab == 0 ? 'Tambah Pemasukan' : 'Tambah Pengeluaran',
                  onAction: () => context.push(_selectedTab == 0 ? '/finance/add-income' : '/finance/add-expense'),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                  itemBuilder: (_, i) {
                    final t = filtered[i];
                    final isIncome = t.type == 'income';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (isIncome ? AppColors.success : AppColors.danger).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isIncome ? AppColors.success : AppColors.danger,
                          size: 20,
                        ),
                      ),
                      title: Text(t.description, style: const TextStyle(fontSize: 14)),
                      subtitle: Text('${t.date} · ${t.category}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      trailing: Text(
                        '${isIncome ? '+' : '-'}Rp ${t.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isIncome ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton(
            backgroundColor: AppColors.primary,
            onPressed: () => context.push(_selectedTab == 0 ? '/finance/add-income' : '/finance/add-expense'),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;
  const _TabButton({required this.label, required this.isActive, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DateFilterButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
