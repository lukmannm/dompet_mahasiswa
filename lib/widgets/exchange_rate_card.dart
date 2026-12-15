import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../services/currency_service.dart';
import '../utils/currency_formatter.dart';
import 'balance_card.dart';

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
    final fg = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: fg.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Estimasi nilai saldo',
                style: TextStyle(
                  color: fg.withValues(alpha: 0.6),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (rate != null)
                Text(
                  rate.date,
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.45),
                    fontSize: 11,
                  ),
                ),
              const SizedBox(width: 4),
              SizedBox(
                width: 28,
                height: 28,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: 'Perbarui kurs',
                  onPressed: loading ? null : () => load(forceRefresh: true),
                  icon: loading
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: fg,
                          ),
                        )
                      : Icon(
                          Icons.refresh,
                          size: 16,
                          color: fg.withValues(alpha: 0.7),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (error != null)
            Text(
              error!,
              style: const TextStyle(color: expenseColor, fontSize: 12),
            )
          else if (rate == null)
            Text(
              'Memuat kurs...',
              style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13),
            )
          else
            Row(
              children: [
                _currencyItem(
                  code: 'USD',
                  converted: '\$${formatNumber(widget.balance / rate.usd)}',
                  rateText: '1 USD = ${rupiah(rate.usd.round())}',
                  fg: fg,
                ),
                Container(
                  height: 36,
                  width: 1,
                  color: fg.withValues(alpha: 0.1),
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
                _currencyItem(
                  code: 'JPY',
                  converted: '¥${(widget.balance / rate.jpy).round()}',
                  rateText: '1 JPY = Rp${formatNumber(rate.jpy)}',
                  fg: fg,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _currencyItem({
    required String code,
    required String converted,
    required String rateText,
    required Color fg,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: lime,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  code,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  child: Text(
                    converted,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rateText,
            style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
