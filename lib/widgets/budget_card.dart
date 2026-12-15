import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final now = DateTime.now();
    final categories =
        expenseCategories.where((c) => provider.budgetOf(c) > 0).toList();
    if (categories.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Anggaran bulan ini',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final c in categories)
            _item(c, provider.spent(c, now), provider.budgetOf(c)),
        ],
      ),
    );
  }

  Widget _item(String name, int spent, int limit) {
    final left = limit - spent;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            left >= 0
                ? '$name: sisa ${rupiah(left)} dari ${rupiah(limit)}'
                : '$name: lewat ${rupiah(-left)}',
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: (spent / limit).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: left < 0 ? Colors.redAccent : lime,
          ),
        ],
      ),
    );
  }
}