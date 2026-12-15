import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/exchange_rate_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_item.dart';
import 'plan_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final month = p.byMonth(DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        Text('Dompet Mahasiswa',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        BalanceCard(balance: p.balance),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: SummaryCard(
                  label: 'Masuk bulan ini',
                  amount: p.total(month, income: true),
                  icon: Icons.south_west)),
          const SizedBox(width: 12),
          Expanded(
              child: SummaryCard(
                  label: 'Keluar bulan ini',
                  amount: p.total(month, income: false),
                  icon: Icons.north_east)),
        ]),
        const BudgetCard(),
        const SizedBox(height: 16),
        ExchangeRateCard(balance: p.balance),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const PlanScreen())),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Buat rencana anggaran AI'),
        ),
        const SizedBox(height: 24),
        Text('Transaksi terbaru',
            style: Theme.of(context).textTheme.titleMedium),
        if (p.items.isEmpty)
          const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Belum ada transaksi. Tekan + untuk mencatat.')),
        ...p.items.take(5).map((t) => TransactionItem(trx: t)),
      ],
    );
  }
}