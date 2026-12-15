import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/balance_card.dart';
import '../widgets/monthly_chart.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportState();
}

class _ReportState extends State<ReportScreen> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  void move(int step) =>
      setState(() => month = DateTime(month.year, month.month + step));

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? white : ink;

    final list = p.byMonth(month);
    final income = p.total(list, income: true);
    final expense = p.total(list, income: false);
    final diff = income - expense;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        Text(
          'Laporan bulanan',
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => move(-1),
              icon: Icon(Icons.chevron_left, color: fg),
              style: IconButton.styleFrom(
                backgroundColor: fg.withValues(alpha: 0.06),
              ),
            ),
            Text(
              '${bulan[month.month - 1]} ${month.year}',
              style: TextStyle(
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              onPressed: () => move(1),
              icon: Icon(Icons.chevron_right, color: fg),
              style: IconButton.styleFrom(
                backgroundColor: fg.withValues(alpha: 0.06),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: lime,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _flow(Icons.south_west, 'Pemasukan', income, incomeColor),
                  Container(
                    height: 36,
                    width: 1,
                    color: ink.withValues(alpha: 0.12),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  _flow(Icons.north_east, 'Pengeluaran', expense, expenseColor),
                ],
              ),
              const SizedBox(height: 18),
              Divider(height: 1, color: ink.withValues(alpha: 0.12)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selisih bulan ini',
                    style: TextStyle(
                      color: ink.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${diff >= 0 ? '+' : '-'}${rupiah(diff.abs())}',
                    style: TextStyle(
                      color: diff < 0 ? expenseColor : ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        MonthlyChart(end: month),
        const SizedBox(height: 32),
        Text(
          'Rincian kategori',
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        for (final c in expenseCategories)
          _row(c, p.spent(c, month), p.budgetOf(c), expense, fg),
      ],
    );
  }

  Widget _flow(IconData icon, String label, int amount, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: ink.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              rupiah(amount),
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String name, int used, int limit, int expense, Color fg) {
    final base = limit > 0 ? limit : expense;
    final over = limit > 0 && used > limit;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                limit > 0 ? '${rupiah(used)} / ${rupiah(limit)}' : rupiah(used),
                style: TextStyle(
                  color: over ? expenseColor : fg.withValues(alpha: 0.7),
                  fontSize: 12,
                  fontWeight: over ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
          if (over)
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Text(
                'Melebihi batas anggaran',
                style: TextStyle(
                  color: expenseColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: base > 0 ? (used / base).clamp(0.0, 1.0) : 0.0,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            color: over ? expenseColor : lime,
            backgroundColor: fg.withValues(alpha: 0.12),
          ),
        ],
      ),
    );
  }
}
