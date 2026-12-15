import 'package:material_ui/material_ui.dart';
import '../services/currency_service.dart';
import '../utils/currency_formatter.dart';

class ExchangeRateCard extends StatefulWidget {
  final int balance;

  const ExchangeRateCard({super.key, required this.balance});

  @override
  State<ExchangeRateCard> createState() => _ExchangeRateCardState();
}

class _ExchangeRateCardState extends State<ExchangeRateCard> {
  ExchangeRate? exchangeRate = lastExchangeRate;
  String? error;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({bool forceRefresh = false}) async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await fetchExchangeRate(forceRefresh: forceRefresh);
      if (mounted) setState(() => exchangeRate = result);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }

    if (mounted) setState(() => loading = false);
  }

  String formatNumber(double value) =>
      value.toStringAsFixed(2).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final rate = exchangeRate;
    final small = Theme.of(context).textTheme.bodySmall;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rate == null
                      ? 'Kurs mata uang'
                      : 'USD ${rupiah(rate.usd.round())}  |  JPY Rp${formatNumber(rate.jpy)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (rate != null) ...[
                  Text(
                    'Saldo sekitar USD ${formatNumber(widget.balance / rate.usd)} / JPY ${(widget.balance / rate.jpy).round()}',
                    style: small,
                  ),
                  Text(
                    'Kurs referensi: frankfurter.dev (${rate.date})',
                    style: small,
                  ),
                ],
                if (error != null)
                  Text(
                    error!,
                    style: small?.copyWith(color: Colors.redAccent),
                  )
                else if (rate == null)
                  Text('Memuat...', style: small),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: loading ? null : () => load(forceRefresh: true),
            icon: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh, size: 20),
          ),
        ],
      ),
    );
  }
}