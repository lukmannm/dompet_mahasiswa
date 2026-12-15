import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../services/currency_service.dart';
import '../utils/currency_formatter.dart';

const incomeColor = Color(0xFF16A34A);
const expenseColor = Color(0xFFEF4444);

class BalanceCard extends StatefulWidget {
  final int balance, income, expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> {
  ExchangeRate? exchangeRate = lastExchangeRate;
  bool loading = false;
  String? error;
  String selectedCurrency = 'USD';

  @override
  void initState() {
    super.initState();
    loadRate();
  }

  Future<void> loadRate({bool forceRefresh = false}) async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await fetchExchangeRate(forceRefresh: forceRefresh);
      if (mounted) setState(() => exchangeRate = result);
    } catch (_) {
      if (mounted) setState(() => error = 'Gagal memuat kurs');
    }

    if (mounted) setState(() => loading = false);
  }

  String _formatConverted(double value, {int decimals = 2}) =>
      value.toStringAsFixed(decimals).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final rate = exchangeRate;

    String convertedText = '...';
    String rateInfo = '';
    if (rate != null) {
      if (selectedCurrency == 'USD') {
        convertedText = '\$${_formatConverted(widget.balance / rate.usd)}';
        rateInfo = '1 USD = ${rupiah(rate.usd.round())}';
      } else if (selectedCurrency == 'JPY') {
        convertedText = '¥${(widget.balance / rate.jpy).round()}';
        rateInfo = '1 JPY = Rp${_formatConverted(rate.jpy)}';
      }
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: lime,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total saldo',
            style: TextStyle(
              color: ink.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            child: Text(
              rupiah(widget.balance),
              style: const TextStyle(
                color: ink,
                fontSize: 36,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Divider(height: 1, color: ink.withValues(alpha: 0.12)),
          const SizedBox(height: 16),
          Row(
            children: [
              _flow(Icons.south_west, 'Masuk', widget.income, incomeColor),
              Container(
                height: 32,
                width: 1,
                color: ink.withValues(alpha: 0.12),
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              _flow(Icons.north_east, 'Keluar', widget.expense, expenseColor),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: ink.withValues(alpha: 0.12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedCurrency,
                    dropdownColor: ink,
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 14,
                      color: lime,
                    ),
                    style: const TextStyle(
                      color: lime,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                      DropdownMenuItem(value: 'JPY', child: Text('JPY')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => selectedCurrency = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: error != null
                    ? Text(
                        error!,
                        style: const TextStyle(
                          color: expenseColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    : Row(
                        children: [
                          Text(
                            convertedText,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (rateInfo.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '($rateInfo)',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: ink.withValues(alpha: 0.6),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
              if (rate != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Tooltip(
                    message: 'Kurs referensi: frankfurter.dev (${rate.date})',
                    triggerMode: TooltipTriggerMode.tap,
                    child: Icon(
                      Icons.info_outline,
                      size: 15,
                      color: ink.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              SizedBox(
                width: 26,
                height: 26,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  tooltip: 'Perbarui kurs',
                  onPressed: loading
                      ? null
                      : () => loadRate(forceRefresh: true),
                  icon: loading
                      ? const SizedBox(
                          width: 13,
                          height: 13,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ink,
                          ),
                        )
                      : Icon(
                          Icons.refresh,
                          size: 15,
                          color: ink.withValues(alpha: 0.7),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _flow(IconData icon, String label, int amount, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: ink.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              rupiah(amount),
              style: const TextStyle(
                color: ink,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
