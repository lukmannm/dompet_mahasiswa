import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';

class AddTransactionScreen extends StatefulWidget {
  final Trx? trx; // null = tambah, ada isinya = edit
  const AddTransactionScreen({super.key, this.trx});

  @override
  State<AddTransactionScreen> createState() => _AddState();
}

class _AddState extends State<AddTransactionScreen> {
  late final title = TextEditingController(text: widget.trx?.title);
  late final amount =
      TextEditingController(text: widget.trx?.amount.toString());
  late bool isIncome = widget.trx?.isIncome ?? false;
  late String category = widget.trx?.category ?? expenseCategories.first;
  late DateTime date = widget.trx?.date ?? DateTime.now();

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final value = int.tryParse(amount.text) ?? 0;
    final messenger = ScaffoldMessenger.of(context);
    if (value <= 0) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Isi nominal lebih dari 0')));
      return;
    }
    final p = context.read<TransactionProvider>();
    final navigator = Navigator.of(context);
    await p.save(Trx(
      id: widget.trx?.id,
      title: title.text.trim().isEmpty ? category : title.text.trim(),
      category: category,
      amount: value,
      isIncome: isIncome,
      date: date,
    ));
    final limit = p.budgetOf(category);
    if (!isIncome && limit > 0 && p.spent(category, date) > limit) {
      messenger.showSnackBar(
          SnackBar(content: Text('Anggaran $category terlampaui!')));
    }
    navigator.pop();
  }

  Future<void> remove() async {
    final p = context.read<TransactionProvider>();
    final navigator = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus transaksi ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (yes != true) return;
    await p.delete(widget.trx!.id!);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = isIncome ? incomeCategories : expenseCategories;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trx == null ? 'Tambah transaksi' : 'Edit transaksi'),
        actions: [
          if (widget.trx != null)
            IconButton(
                tooltip: 'Hapus',
                onPressed: remove,
                icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Pengeluaran')),
              ButtonSegment(value: true, label: Text('Pemasukan')),
            ],
            selected: {isIncome},
            onSelectionChanged: (s) => setState(() {
              isIncome = s.first;
              category =
                  (isIncome ? incomeCategories : expenseCategories).first;
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: const InputDecoration(
                labelText: 'Nominal', prefixText: 'Rp '),
          ),
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: [
            for (final c in categories)
              ChoiceChip(
                label: Text(c),
                selected: c == category,
                onSelected: (_) => setState(() => category = c),
              ),
          ]),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today),
            title: Text(tanggal(date)),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null && mounted) setState(() => date = picked);
            },
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
