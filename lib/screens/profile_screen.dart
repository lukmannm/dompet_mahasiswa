import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> editBudget(BuildContext context, String category) async {
    final p = context.read<TransactionProvider>();
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    var input = formatThousands(p.budgetOf(category));
    final result = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: fg.withValues(alpha: 0.16)),
        ),
        title: Text(
          'Anggaran $category',
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextFormField(
          initialValue: input,
          onChanged: (v) => input = v,
          style: TextStyle(color: fg, fontWeight: FontWeight.w600),
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsSeparatorInputFormatter()],
          decoration: InputDecoration(
            prefixText: 'Rp ',
            prefixStyle: TextStyle(color: fg, fontWeight: FontWeight.w600),
            hintText: '0',
            hintStyle: TextStyle(color: fg.withValues(alpha: 0.3)),
            helperText: 'Kosongkan atau isi 0 untuk tanpa batas',
            helperStyle: TextStyle(color: fg.withValues(alpha: 0.6)),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: fg.withValues(alpha: 0.2)),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: lime, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(
              'Batal',
              style: TextStyle(color: fg.withValues(alpha: 0.7)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, parseCurrency(input)),
            child: Text(
              'Simpan',
              style: TextStyle(
                color: isDark ? lime : ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (result != null) await p.setSetting('budget_$category', result);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      children: [
        Text(
          'Profil',
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Anggaran bulanan',
          style: TextStyle(
            color: fg,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final c in expenseCategories)
          Padding(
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
                onTap: () => editBudget(context, c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c,
                              style: TextStyle(
                                color: fg,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              p.budgetOf(c) > 0
                                  ? rupiah(p.budgetOf(c))
                                  : 'Belum diatur',
                              style: TextStyle(
                                color: fg.withValues(alpha: 0.65),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: fg.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
