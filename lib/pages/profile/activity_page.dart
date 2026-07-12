import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/transaction_service.dart';
import '../../services/product_service.dart';
import '../../widgets/state_views.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  bool _isLoading = true;
  List<_ActivityItem> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    await TransactionService.instance.loadTransactions();
    await ProductService.instance.loadProducts();

    if (!mounted) return;

    final items = <_ActivityItem>[];

    for (final t in TransactionService.instance.transactions) {
      final isIncome = t.type == 'income';
      items.add(_ActivityItem(
        icon: isIncome ? Icons.arrow_downward : Icons.arrow_upward,
        color: isIncome ? AppColors.success : AppColors.danger,
        title: isIncome ? 'Pemasukan: ${t.description}' : 'Pengeluaran: ${t.description}',
        subtitle: '${t.date} · ${t.category}',
        amount: '${isIncome ? '+' : '-'}Rp ${t.amount.toStringAsFixed(0)}',
        amountColor: isIncome ? AppColors.success : AppColors.danger,
      ));
    }

    for (final p in ProductService.instance.products) {
      items.add(_ActivityItem(
        icon: Icons.inventory_2_outlined,
        color: AppColors.primary,
        title: 'Produk: ${p.name}',
        subtitle: p.category,
        amount: 'Rp ${p.price.toStringAsFixed(0)}',
        amountColor: AppColors.textPrimary,
      ));
    }

    items.sort((a, b) => b.subtitle.compareTo(a.subtitle));

    setState(() {
      _activities = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const LoadingState()
          : _activities.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  message: 'Belum ada aktivitas',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _activities.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
                  itemBuilder: (_, i) {
                    final item = _activities[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.color, size: 20),
                      ),
                      title: Text(item.title, style: const TextStyle(fontSize: 14)),
                      subtitle: Text(item.subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      trailing: Text(
                        item.amount,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: item.amountColor),
                      ),
                    );
                  },
                ),
    );
  }
}

class _ActivityItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  const _ActivityItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
  });
}
