import 'package:material_ui/material_ui.dart';
import '../main.dart';
import '../utils/currency_formatter.dart';

class BalanceCard extends StatelessWidget {
  final int balance;
  const BalanceCard({super.key, required this.balance});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: lime, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total saldo', style: TextStyle(color: ink)),
          const SizedBox(height: 8),
          FittedBox(
            child: Text(rupiah(balance),
                style: const TextStyle(
                    color: ink, fontSize: 40, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
