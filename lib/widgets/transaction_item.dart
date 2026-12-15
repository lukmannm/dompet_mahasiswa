import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../main.dart';
import '../screens/add_transaction_screen.dart';
import '../utils/currency_formatter.dart';
import 'balance_card.dart';

const _icons = {
  'Makanan': Icons.restaurant,
  'Transportasi': Icons.directions_bus,
  'Kuliah': Icons.school,
};

class TransactionItem extends StatelessWidget {
  final Trx trx;
  const TransactionItem({super.key, required this.trx});

  @override
  Widget build(BuildContext context) {
    final color = trx.isIncome ? incomeColor : expenseColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? ink : white;
    final fg = isDark ? white : ink;
    final d = trx.date;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: bg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: fg.withValues(alpha: 0.16)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTransactionScreen(trx: trx)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    trx.isIncome
                        ? Icons.south_west
                        : _icons[trx.category] ?? Icons.north_east,
                    color: color,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trx.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${trx.category} • ${d.day}/${d.month}/${d.year}',
                        style: TextStyle(
                          color: fg.withValues(alpha: 0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${trx.isIncome ? '+' : '-'}${rupiah(trx.amount)}',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
