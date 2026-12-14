import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> editBudget(BuildContext context, String category) async {
    final p = context.read<TransactionProvider>();
    var input = p.budgetOf(category).toString();
    final result = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Anggaran $category'),
        content: TextFormField(
          initialValue: input,
          onChanged: (v) => input = v,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: const InputDecoration(
              prefixText: 'Rp ', helperText: 'Isi 0 untuk tanpa batas'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, int.tryParse(input) ?? 0),
              child: const Text('Simpan')),
        ],
      ),
    );
    if (result != null) await p.setSetting('budget_$category', result);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
      children: [
        Text('Profil', style: Theme.of(context).textTheme.headlineSmall),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mode gelap'),
          value: p.isDark,
          onChanged: (v) => p.setSetting('dark', v ? 1 : 0),
        ),
        const Divider(),
        Text('Anggaran bulanan',
            style: Theme.of(context).textTheme.titleMedium),
        for (final c in expenseCategories)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(c),
            subtitle: Text(
                p.budgetOf(c) > 0 ? rupiah(p.budgetOf(c)) : 'Belum diatur'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => editBudget(context, c),
          ),
      ],
    );
  }
}
