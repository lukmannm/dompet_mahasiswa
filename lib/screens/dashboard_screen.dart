import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/transaction_item.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onGoToReport;

  const DashboardScreen({super.key, this.onGoToReport});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final thisMonth = provider.byMonth(DateTime.now());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? white : ink;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Dompet Mahasiswa',
                style: TextStyle(
                  color: fg,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: provider.isDark ? 'Mode terang' : 'Mode gelap',
              onPressed: () =>
                  provider.setSetting('dark', provider.isDark ? 0 : 1),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: Tween(begin: 0.75, end: 1.0).animate(anim),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  provider.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  key: ValueKey(provider.isDark),
                  color: fg,
                  size: 20,
                ),
              ),
              style: IconButton.styleFrom(
                side: BorderSide(color: fg.withValues(alpha: 0.16)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        BalanceCard(
          balance: provider.balance,
          income: provider.total(thisMonth, income: true),
          expense: provider.total(thisMonth, income: false),
        ),
        const SizedBox(height: 20),
        BudgetCard(onGoToReport: onGoToReport),
        const SizedBox(height: 28),
        Text(
          'Transaksi terbaru',
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (provider.items.isEmpty)
          Text(
            'Belum ada transaksi. Tekan + untuk mencatat.',
            style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 13),
          )
        else
          ...provider.items.take(3).map((t) => TransactionItem(trx: t)),
      ],
    );
  }
}
