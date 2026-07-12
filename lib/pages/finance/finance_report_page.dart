import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/transaction_service.dart';

class FinanceReportPage extends StatefulWidget {
  const FinanceReportPage({super.key});

  @override
  State<FinanceReportPage> createState() => _FinanceReportPageState();
}

class _FinanceReportPageState extends State<FinanceReportPage> {
  bool _isLoading = true;
  List<_DailyData> _dailyData = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await TransactionService.instance.loadTransactions();
    if (!mounted) return;
    _processData();
    setState(() => _isLoading = false);
  }

  void _processData() {
    try {
      final transactions = TransactionService.instance.transactions;
      final map = <String, _DailyData>{};

      for (final t in transactions) {
        final dateKey = t.date;
        if (!map.containsKey(dateKey)) {
          map[dateKey] = _DailyData(date: dateKey);
        }
        if (t.type == 'income') {
          map[dateKey]!.income += t.amount;
        } else {
          map[dateKey]!.expense += t.amount;
        }
      }

      _dailyData = map.values.toList()..sort((a, b) {
        final da = DateTime.tryParse(a.date) ?? DateTime(2000);
        final db = DateTime.tryParse(b.date) ?? DateTime(2000);
        return da.compareTo(db);
      });

      if (_dailyData.length > 7) {
        _dailyData = _dailyData.sublist(_dailyData.length - 7);
      }
    } catch (e) {
      debugPrint('FinanceReport._processData error: $e');
      _dailyData = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = TransactionService.instance;
    final income = service.totalIncome;
    final expense = service.totalExpense;
    final balance = service.netBalance;

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan & Statistik'), backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.chevron_left, color: AppColors.textSecondary),
                      Text(
                        'Semua Data',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF8B3A62)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 6))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Saldo Bersih', style: TextStyle(fontSize: 13, color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text(
                        'Rp ${balance.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _MiniStat(label: 'Pemasukan', value: 'Rp ${income.toStringAsFixed(0)}', color: const Color(0xFF86EFAC)),
                          const SizedBox(width: 32),
                          _MiniStat(label: 'Pengeluaran', value: 'Rp ${expense.toStringAsFixed(0)}', color: const Color(0xFFFCA5A5)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Text('Grafik Pemasukan vs Pengeluaran', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Container(
                  height: 240,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: _dailyData.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.show_chart, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.4)),
                              const SizedBox(height: 8),
                              const Text('Belum ada data untuk ditampilkan', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        )
                      : _LineChart(data: _dailyData),
                ),
                const SizedBox(height: 16),

                if (_dailyData.isNotEmpty) ...[
                  Row(
                    children: [
                      _Legend(color: AppColors.success, label: 'Pemasukan'),
                      const SizedBox(width: 16),
                      _Legend(color: AppColors.danger, label: 'Pengeluaran'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                    child: Column(
                      children: [
                        for (int i = _dailyData.length - 1; i >= 0; i--) ...[
                          _DailyRow(data: _dailyData[i]),
                          if (i > 0) const Divider(height: 1, color: AppColors.border),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _DailyData {
  final String date;
  double income = 0;
  double expense = 0;

  _DailyData({required this.date});
}

class _LineChart extends StatelessWidget {
  final List<_DailyData> data;
  const _LineChart({required this.data});

  @override
  Widget build(BuildContext context) {
    try {
      return _buildChart(context);
    } catch (e) {
      debugPrint('FinanceReport._LineChart build error: $e');
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 32, color: AppColors.danger),
            const SizedBox(height: 8),
            const Text('Gagal memuat grafik', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      );
    }
  }

  Widget _buildChart(BuildContext context) {
    final incomeSpots = <FlSpot>[];
    final expenseSpots = <FlSpot>[];

    double maxVal = 0;
    for (int i = 0; i < data.length; i++) {
      incomeSpots.add(FlSpot(i.toDouble(), data[i].income));
      expenseSpots.add(FlSpot(i.toDouble(), data[i].expense));
      if (data[i].income > maxVal) maxVal = data[i].income;
      if (data[i].expense > maxVal) maxVal = data[i].expense;
    }

    if (maxVal == 0) maxVal = 1000;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxVal / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.border.withValues(alpha: 0.5),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              interval: maxVal / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const Text('0', style: TextStyle(fontSize: 10, color: AppColors.textSecondary));
                if (value >= 1000000) return Text('${(value / 1000000).toStringAsFixed(0)}jt', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary));
                if (value >= 1000) return Text('${(value / 1000).toStringAsFixed(0)}rb', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary));
                return Text(value.toStringAsFixed(0), style: const TextStyle(fontSize: 10, color: AppColors.textSecondary));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) return const SizedBox();
                final d = DateTime.tryParse(data[idx].date);
                if (d == null) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${d.day}/${d.month}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: incomeSpots,
            isCurved: true,
            color: AppColors.success,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeColor: AppColors.success,
                strokeWidth: 2,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.success.withValues(alpha: 0.1),
            ),
          ),
          LineChartBarData(
            spots: expenseSpots,
            isCurved: true,
            color: AppColors.danger,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeColor: AppColors.danger,
                strokeWidth: 2,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.danger.withValues(alpha: 0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final isIncome = spot.barIndex == 0;
                return LineTooltipItem(
                  'Rp ${spot.y.toStringAsFixed(0)}',
                  TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isIncome ? AppColors.success : AppColors.danger),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white60)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _DailyRow extends StatelessWidget {
  final _DailyData data;
  const _DailyRow({required this.data});

  @override
  Widget build(BuildContext context) {
    final d = DateTime.tryParse(data.date);
    final label = d != null ? DateFormat('dd MMM yyyy', 'id_ID').format(d) : data.date;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Text(
            '+Rp ${data.income.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.success),
          ),
          const SizedBox(width: 16),
          Text(
            '-Rp ${data.expense.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.danger),
          ),
        ],
      ),
    );
  }
}
