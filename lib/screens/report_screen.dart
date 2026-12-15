import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/summary_card.dart';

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
    final list = p.byMonth(month);
    final income = p.total(list, income: true);
    final expense = p.total(list, income: false);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        Text('Laporan bulanan',
            style: Theme.of(context).textTheme.headlineSmall),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(
              onPressed: () => move(-1), icon: const Icon(Icons.chevron_left)),
          Text('${bulan[month.month - 1]} ${month.year}'),
          IconButton(
              onPressed: () => move(1), icon: const Icon(Icons.chevron_right)),
        ]),
        Row(children: [
          Expanded(
              child: SummaryCard(
                  label: 'Pemasukan', amount: income, icon: Icons.south_west)),
          const SizedBox(width: 12),
          Expanded(
              child: SummaryCard(
                  label: 'Pengeluaran',
                  amount: expense,
                  icon: Icons.north_east)),
        ]),
        const SizedBox(height: 12),
        Text('Selisih: ${rupiah(income - expense)}'),
        const SizedBox(height: 24),
        MonthlyChart(end: month),
        const SizedBox(height: 24),
        for (final c in expenseCategories)
          _row(c, p.spent(c, month), p.budgetOf(c), expense),
      ],
    );
  }

  // Ada anggaran: bar = terpakai/anggaran. Tidak ada: porsi dari total.
  Widget _row(String name, int used, int limit, int expense) {
    final base = limit > 0 ? limit : expense;
    final over = limit > 0 && used > limit;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(limit > 0
            ? '${rupiah(used)} dari ${rupiah(limit)}${over ? ' (lewat batas)' : ''}'
            : rupiah(used)),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: base > 0 ? (used / base).clamp(0.0, 1.0) : 0.0,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: over ? Colors.redAccent : lime,
        ),
      ]),
    );
  }
}