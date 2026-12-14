import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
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
    final items = context.watch<TransactionProvider>().items.where((t) =>
        filter == 'Semua' || t.isIncome == (filter == 'Masuk'));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        Text('Riwayat transaksi',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: [
            for (final f in ['Semua', 'Masuk', 'Keluar'])
              ButtonSegment(value: f, label: Text(f)),
          ],
          selected: {filter},
          onSelectionChanged: (s) => setState(() => filter = s.first),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty) const Text('Belum ada transaksi di sini.'),
        ...items.map((t) => TransactionItem(trx: t)),
      ],
    );
  }
}
