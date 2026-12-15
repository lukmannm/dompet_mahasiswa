import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../database/database_helper.dart';
import '../main.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/balance_card.dart';

class AddTransactionScreen extends StatefulWidget {
  final Trx? trx;
  const AddTransactionScreen({super.key, this.trx});

  @override
  State<AddTransactionScreen> createState() => _AddState();
}

class _AddState extends State<AddTransactionScreen> {
  late final title = TextEditingController(text: widget.trx?.title);
  late final amount = TextEditingController(
    text: formatThousands(widget.trx?.amount),
  );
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
    final value = parseCurrency(amount.text);
    final messenger = ScaffoldMessenger.of(context);
    if (value <= 0) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Isi nominal lebih dari 0')),
      );
      return;
    }
    final p = context.read<TransactionProvider>();
    final navigator = Navigator.of(context);
    await p.save(
      Trx(
        id: widget.trx?.id,
        title: title.text.trim().isEmpty ? category : title.text.trim(),
        category: category,
        amount: value,
        isIncome: isIncome,
        date: date,
      ),
    );
    final limit = p.budgetOf(category);
    if (!isIncome && limit > 0 && p.spent(category, date) > limit) {
      messenger.showSnackBar(
        SnackBar(content: Text('Anggaran $category terlampaui!')),
      );
    }
    navigator.pop();
  }

  Future<void> remove() async {
    final p = context.read<TransactionProvider>();
    final navigator = Navigator.of(context);
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;

    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: fg.withValues(alpha: 0.16)),
        ),
        title: Text(
          'Hapus transaksi ini?',
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(
              'Batal',
              style: TextStyle(color: fg.withValues(alpha: 0.7)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: expenseColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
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
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        title: Text(
          widget.trx == null ? 'Tambah transaksi' : 'Edit transaksi',
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (widget.trx != null)
            IconButton(
              tooltip: 'Hapus',
              onPressed: remove,
              icon: const Icon(Icons.delete_outline, color: expenseColor),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: fg.withValues(alpha: 0.16)),
            ),
            child: Row(
              children: [
                _typeTab(
                  label: 'Pengeluaran',
                  selected: !isIncome,
                  activeColor: expenseColor,
                  fg: fg,
                  onTap: () => setState(() {
                    isIncome = false;
                    category = expenseCategories.first;
                  }),
                ),
                _typeTab(
                  label: 'Pemasukan',
                  selected: isIncome,
                  activeColor: incomeColor,
                  fg: fg,
                  onTap: () => setState(() {
                    isIncome = true;
                    category = incomeCategories.first;
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Nominal',
            style: TextStyle(
              color: fg.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: amount,
            keyboardType: TextInputType.number,
            style: TextStyle(
              color: fg,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
            inputFormatters: [ThousandsSeparatorInputFormatter()],
            decoration: InputDecoration(
              prefixText: 'Rp ',
              prefixStyle: TextStyle(
                color: fg.withValues(alpha: 0.7),
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
              hintText: '0',
              hintStyle: TextStyle(color: fg.withValues(alpha: 0.3)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: fg.withValues(alpha: 0.16)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: lime, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Catatan (opsional)',
            style: TextStyle(
              color: fg.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: title,
            style: TextStyle(color: fg, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Contoh: Makan siang, Kopi, dll.',
              hintStyle: TextStyle(
                color: fg.withValues(alpha: 0.4),
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: fg.withValues(alpha: 0.16)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: lime, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Kategori',
            style: TextStyle(
              color: fg.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(c),
                  selected: c == category,
                  showCheckmark: false,
                  backgroundColor: bg,
                  selectedColor: lime,
                  labelStyle: TextStyle(
                    color: c == category ? ink : fg,
                    fontSize: 13,
                    fontWeight: c == category
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: c == category ? lime : fg.withValues(alpha: 0.16),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (_) => setState(() => category = c),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Tanggal',
            style: TextStyle(
              color: fg.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            color: bg,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: fg.withValues(alpha: 0.16)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  builder: (context, child) => Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme(
                        brightness: isDark ? Brightness.dark : Brightness.light,
                        primary: lime,
                        onPrimary: ink,
                        secondary: lime,
                        onSecondary: ink,
                        error: expenseColor,
                        onError: white,
                        surface: bg,
                        onSurface: fg,
                      ),
                    ),
                    child: child!,
                  ),
                );
                if (picked != null && mounted) setState(() => date = picked);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: fg.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tanggal(date),
                        style: TextStyle(
                          color: fg,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: fg.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: save,
            style: FilledButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: ink,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Simpan',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeTab({
    required String label,
    required bool selected,
    required Color activeColor,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? activeColor : fg.withValues(alpha: 0.65),
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
