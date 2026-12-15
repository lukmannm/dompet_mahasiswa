import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../screens/plan_screen.dart';
import '../utils/currency_formatter.dart';
import 'balance_card.dart';

class BudgetCard extends StatelessWidget {
  final VoidCallback? onGoToReport;

  const BudgetCard({super.key, this.onGoToReport});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? ink : white;
    final fg = isDark ? white : ink;
    final now = DateTime.now();

    var limit = 0, spent = 0;
    var overCategory = false;
    for (final c in expenseCategories) {
      final budget = provider.budgetOf(c);
      if (budget == 0) continue;
      final used = provider.spent(c, now);
      limit += budget;
      spent += used;
      if (used > budget) overCategory = true;
    }
    final left = limit - spent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: fg.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Anggaran bulan ini',
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PlanScreen()),
                ),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 14, color: fg),
                      const SizedBox(width: 4),
                      Text(
                        'Atur dengan AI',
                        style: TextStyle(
                          color: fg,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (limit == 0)
            Text(
              'Belum ada anggaran.',
              style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  left >= 0 ? 'Sisa ${rupiah(left)}' : 'Lewat ${rupiah(-left)}',
                  style: TextStyle(
                    color: left < 0 ? expenseColor : fg,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                Text(
                  'dari ${rupiah(limit)}',
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (spent / limit).clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: left < 0 ? expenseColor : lime,
              backgroundColor: fg.withValues(alpha: 0.14),
            ),
            if (overCategory && left >= 0) ...[
              const SizedBox(height: 14),
              Divider(height: 1, color: fg.withValues(alpha: 0.14)),
              const SizedBox(height: 10),
              InkWell(
                onTap: onGoToReport,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 15,
                        color: expenseColor,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Ada kategori lewat batas',
                          style: TextStyle(
                            color: expenseColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'Cek Laporan',
                        style: TextStyle(
                          color: fg,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.chevron_right, size: 16, color: fg),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
