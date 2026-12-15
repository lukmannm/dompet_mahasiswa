import 'package:flutter/services.dart';

String rupiah(int value) {
  final digits = value.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${value < 0 ? '-' : ''}Rp$digits';
}

const bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String tanggal(DateTime d) => '${d.day} ${bulan[d.month - 1]} ${d.year}';

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Limit to a maximum of 12 digits (up to hundreds of billions)
    final limited = digits.length > 12 ? digits.substring(0, 12) : digits;

    // Format thousands separator with dots (.)
    final formatted = limited.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Helper to convert formatted text ("1.000.000") back to an integer (1000000)
int parseCurrency(String text) => int.tryParse(text.replaceAll('.', '')) ?? 0;

/// Helper to format initial numeric values (e.g., in edit mode) to "1.000.000"
String formatThousands(int? value) {
  if (value == null || value <= 0) return '';
  return value.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}
