import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_item.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  String filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;

    final items = context.watch<TransactionProvider>().items.where(
      (t) => filter == 'Semua' || t.isIncome == (filter == 'Masuk'),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        Text(
          'Riwayat transaksi',
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),

        // Filter Tab Minimalis
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: fg.withValues(alpha: 0.16)),
          ),
          child: Row(
            children: [
              for (final f in ['Semua', 'Masuk', 'Keluar'])
                _filterTab(
                  label: f,
                  selected: filter == f,
                  fg: fg,
                  onTap: () => setState(() => filter = f),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Belum ada transaksi di sini.',
              style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 13),
            ),
          )
        else
          ...items.map((t) => TransactionItem(trx: t)),
      ],
    );
  }

  Widget _filterTab({
    required String label,
    required bool selected,
    required Color fg,
    required VoidCallback onTap,
  }) {
    final Color activeBg = switch (label) {
      'Masuk' => incomeColor.withValues(alpha: 0.16),
      'Keluar' => expenseColor.withValues(alpha: 0.16),
      _ => lime,
    };

    final Color activeText = switch (label) {
      'Masuk' => incomeColor,
      'Keluar' => expenseColor,
      _ => ink,
    };

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? activeText : fg.withValues(alpha: 0.65),
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
