import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../providers/transaction_provider.dart';
import '../services/ai_service.dart';
import '../utils/currency_formatter.dart';
import '../widgets/balance_card.dart';

const _pos = {
  'makan': 'Makan & minum',
  'kuliah': 'Kuliah & kuota',
  'transport': 'Transportasi & darurat',
  'tabungan': 'Tabungan wajib',
};

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanState();
}

class _PlanState extends State<PlanScreen> {
  final saku = TextEditingController();
  final kos = TextEditingController();
  final hari = TextEditingController(text: '30');
  bool loading = false;
  String? error;
  ({int sisa, int hari, Map<String, int> persen, String tips})? plan;

  @override
  void dispose() {
    saku.dispose();
    kos.dispose();
    hari.dispose();
    super.dispose();
  }

  int angka(TextEditingController c) => parseCurrency(c.text);

  Future<void> generate() async {
    final sisa = angka(saku) - angka(kos);
    final days = int.tryParse(hari.text) ?? 0;
    if (sisa <= 0 || days < 1 || days > 92) {
      setState(
        () => error = 'Uang saku harus lebih besar dari biaya kos, dan hari antara 1 sampai 92.',
      );
      return;
    }

    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: fg.withValues(alpha: 0.16)),
        ),
        title: Text(
          'Kirim data ke AI?',
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Yang dikirim ke Google Gemini hanya sisa dana (${rupiah(sisa)}) dan jumlah hari ($days). Di free tier, Google dapat memakainya untuk meningkatkan produknya.',
          style: TextStyle(
            color: fg.withValues(alpha: 0.75),
            fontSize: 13,
            height: 1.4,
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
            child: Text(
              'Setuju',
              style: TextStyle(
                color: isDark ? lime : ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      loading = true;
      error = null;
      plan = null;
    });
    try {
      final r = await buatRencana(sisa, days);
      if (mounted) {
        setState(
          () => plan = (sisa: sisa, hari: days, persen: r.persen, tips: r.tips),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> apply() async {
    final p = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final x = plan!;
    final navigator = Navigator.of(context);

    const target = {
      'Makanan': 'makan',
      'Kuliah': 'kuliah',
      'Transportasi': 'transport',
    };
    for (final e in target.entries) {
      await p.setSetting('budget_${e.key}', x.sisa * x.persen[e.value]! ~/ 100);
    }

    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Anggaran diperbarui')),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required Color fg,
    required List<TextInputFormatter> formatters,
    String? prefixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: fg.withValues(alpha: 0.7),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(
            color: fg,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          inputFormatters: formatters,
          decoration: InputDecoration(
            prefixText: prefixText,
            prefixStyle: TextStyle(
              color: fg.withValues(alpha: 0.7),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            hintText: '0',
            hintStyle: TextStyle(color: fg.withValues(alpha: 0.3)),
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
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final x = plan;
    final harian = x == null ? 0 : x.sisa * x.persen['makan']! ~/ 100 ~/ x.hari;
    final bg = Theme.of(context).colorScheme.surface;
    final fg = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        title: Text(
          'Rencana anggaran AI',
          style: TextStyle(
            color: fg,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        children: [
          _field(
            controller: saku,
            label: 'Uang saku',
            prefixText: 'Rp ',
            fg: fg,
            formatters: [ThousandsSeparatorInputFormatter()],
          ),
          const SizedBox(height: 16),
          _field(
            controller: kos,
            label: 'Biaya kos',
            prefixText: 'Rp ',
            fg: fg,
            formatters: [ThousandsSeparatorInputFormatter()],
          ),
          const SizedBox(height: 16),
          _field(
            controller: hari,
            label: 'Untuk berapa hari',
            fg: fg,
            formatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: loading ? null : generate,
            style: FilledButton.styleFrom(
              backgroundColor: lime,
              foregroundColor: ink,
              disabledBackgroundColor: lime.withValues(alpha: 0.5),
              disabledForegroundColor: ink.withValues(alpha: 0.6),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                ] else ...[
                  const Icon(Icons.auto_awesome, size: 18, color: ink),
                  const SizedBox(width: 8),
                ],
                Text(
                  loading ? 'Sedang menyusun...' : 'Buat rencana',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                error!,
                style: const TextStyle(
                  color: expenseColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          if (x != null) ...[
            const SizedBox(height: 28),
            Divider(height: 1, color: fg.withValues(alpha: 0.14)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sisa dana aktif',
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  rupiah(x.sisa),
                  style: TextStyle(
                    color: fg,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final e in _pos.entries)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: fg.withValues(alpha: 0.16)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.value} (${x.persen[e.key]}%)',
                            style: TextStyle(
                              color: fg,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (e.key == 'makan' || e.key == 'tabungan') ...[
                            const SizedBox(height: 3),
                            Text(
                              e.key == 'makan'
                                  ? 'Maksimal ${rupiah(harian)}/hari'
                                  : 'Sisihkan di awal',
                              style: TextStyle(
                                color: fg.withValues(alpha: 0.65),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      rupiah(x.sisa * x.persen[e.key]! ~/ 100),
                      style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            if (harian < 15000)
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: expenseColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Peringatan: jatah makan sangat kecil. Tetap utamakan makan cukup dan cari tambahan dana atau bantuan.',
                        style: const TextStyle(
                          color: expenseColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              margin: const EdgeInsets.only(top: 8, bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: lime,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 15, color: ink),
                      SizedBox(width: 6),
                      Text(
                        'Tips AI',
                        style: TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    x.tips,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Saran AI bisa keliru dan bukan nasihat keuangan profesional.',
              style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: apply,
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: BorderSide(color: fg.withValues(alpha: 0.25)),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Pakai sebagai anggaran',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
