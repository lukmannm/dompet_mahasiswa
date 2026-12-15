import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/transaction_provider.dart';
import '../services/ai_service.dart';
import '../utils/currency_formatter.dart';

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

  int angka(TextEditingController c) => int.tryParse(c.text) ?? 0;

  Future<void> generate() async {
    final sisa = angka(saku) - angka(kos);
    final days = angka(hari);
    if (sisa <= 0 || days < 1 || days > 92) {
      setState(() => error =
          'Uang saku harus lebih besar dari biaya kos, dan hari antara 1 sampai 92.');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Kirim data ke AI?'),
        content: Text(
            'Yang dikirim ke Google Gemini hanya sisa dana (${rupiah(sisa)}) dan jumlah hari ($days). Di free tier, Google dapat memakainya untuk meningkatkan produknya.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Setuju')),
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
        setState(() =>
            plan = (sisa: sisa, hari: days, persen: r.persen, tips: r.tips));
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
      await p.setSetting(
          'budget_${e.key}', x.sisa * x.persen[e.value]! ~/ 100);
    }

    navigator.pop();
    messenger.showSnackBar(
        const SnackBar(content: Text('Anggaran diperbarui')));
  }

  Widget field(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
        decoration: InputDecoration(labelText: label),
      );

  @override
  Widget build(BuildContext context) {
    final x = plan;
    final harian = x == null ? 0 : x.sisa * x.persen['makan']! ~/ 100 ~/ x.hari;
    return Scaffold(
      appBar: AppBar(title: const Text('Rencana anggaran AI')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          field(saku, 'Uang saku (Rp)'),
          field(kos, 'Biaya kos (Rp)'),
          field(hari, 'Untuk berapa hari'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: loading ? null : generate,
            child: Text(loading ? 'Sedang menyusun...' : 'Buat rencana'),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(error!,
                  style: const TextStyle(color: Colors.redAccent)),
            ),
          if (x != null) ...[
            const SizedBox(height: 24),
            Text('Sisa dana aktif: ${rupiah(x.sisa)}',
                style: Theme.of(context).textTheme.titleMedium),
            for (final e in _pos.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${e.value} (${x.persen[e.key]}%)'),
                subtitle: e.key == 'makan'
                    ? Text('Maksimal ${rupiah(harian)}/hari')
                    : e.key == 'tabungan'
                        ? const Text('Sisihkan di awal')
                        : null,
                trailing:
                    Text(rupiah(x.sisa * x.persen[e.key]! ~/ 100)),
              ),
            if (harian < 15000)
              const Text(
                  'Peringatan: jatah makan sangat kecil. Tetap utamakan makan cukup dan cari tambahan dana atau bantuan.',
                  style: TextStyle(color: Colors.redAccent)),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: lime, borderRadius: BorderRadius.circular(16)),
              child: Text('Tips AI: ${x.tips}',
                  style: const TextStyle(color: ink)),
            ),
            const Text(
                'Saran AI bisa keliru dan bukan nasihat keuangan profesional.'),
            const SizedBox(height: 12),
            OutlinedButton(
                onPressed: apply, child: const Text('Pakai sebagai anggaran')),
          ],
        ],
      ),
    );
  }
}