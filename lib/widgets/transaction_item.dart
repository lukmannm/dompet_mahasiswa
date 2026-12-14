import 'package:material_ui/material_ui.dart';
import '../database/database_helper.dart';
import '../main.dart';
import '../screens/add_transaction_screen.dart';
import '../utils/currency_formatter.dart';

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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: lime,
        foregroundColor: ink,
        child: Icon(trx.isIncome
            ? Icons.south_west
            : _icons[trx.category] ?? Icons.more_horiz),
      ),
      title: Text(trx.title),
      subtitle: Text('${trx.category}, ${tanggal(trx.date)}'),
      trailing: Text('${trx.isIncome ? '+' : '-'}${rupiah(trx.amount)}',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AddTransactionScreen(trx: trx))),
    );
  }
}
