import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';
import 'balance_card.dart';

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

class MonthlyChart extends StatelessWidget {
  final DateTime end;
  const MonthlyChart({super.key, required this.end});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final data =
        [for (var i = 5; i >= 0; i--) DateTime(end.year, end.month - i)]
            .map((m) {
              final list = p.byMonth(m);
              return (
                month: m.month,
                income: p.total(list, income: true),
                expense: p.total(list, income: false),
              );
            })
            .toList();
    final top = data.fold(1, (a, d) => max(a, max(d.income, d.expense)));

    Widget bar(int value, Color color, String label) => Tooltip(
      message: '$label: ${rupiah(value)}',
      triggerMode: TooltipTriggerMode.tap,
      child: Container(
        width: 14,
        height: 120 * value / top,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Grafik 6 bulan', style: Theme.of(context).textTheme.titleMedium),
        Row(
          children: [
            const Icon(Icons.square, color: incomeColor, size: 12),
            const Text(' Pemasukan   '),
            const Icon(Icons.square, color: expenseColor, size: 12),
            const Text(' Pengeluaran'),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final d in data)
              Column(
                children: [
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        bar(d.income, incomeColor, 'Pemasukan'),
                        const SizedBox(width: 3),
                        bar(d.expense, expenseColor, 'Pengeluaran'),
                      ],
                    ),
                  ),
                  Text(_months[d.month - 1]),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
