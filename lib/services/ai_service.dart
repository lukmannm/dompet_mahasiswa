import 'dart:convert';

import 'package:http/http.dart' as http;

const _key = String.fromEnvironment('GEMINI_API_KEY');
const _model = String.fromEnvironment(
  'GEMINI_MODEL',
  defaultValue: 'gemini-3.5-flash-lite',
);

const _prompt = '''
Kamu perencana anggaran untuk mahasiswa Indonesia.
Bagi sisa dana ke 4 pos: makan, kuliah (termasuk kuota), transport (termasuk darurat), tabungan.
Jawab hanya JSON: {"makan":int,"kuliah":int,"transport":int,"tabungan":int,"tips":string}
Aturan: angka adalah persen dengan total 100, makan minimal 40, tabungan minimal 5.
tips maksimal 2 kalimat, praktis, Bahasa Indonesia.
Dilarang menyarankan pinjaman/pinjol, judi, investasi, melewatkan makan, atau pola makan tidak sehat.
''';

Future<({Map<String, int> persen, String tips})> buatRencana(
  int sisa,
  int hari,
) async {
  if (_key.isEmpty) throw 'API key belum diisi (--dart-define).';

  final http.Response res;
  try {
    res = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
          ),
          headers: {'Content-Type': 'application/json', 'x-goog-api-key': _key},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {'text': _prompt},
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': 'Sisa dana Rp$sisa untuk $hari hari.'},
                ],
              },
            ],
            'generationConfig': {'responseMimeType': 'application/json'},
          }),
        )
        .timeout(const Duration(seconds: 30));
  } catch (_) {
    throw 'Tidak bisa terhubung. Periksa internet lalu coba lagi.';
  }
  if (res.statusCode == 429) throw 'Kuota AI habis. Coba lagi nanti.';
  if (res.statusCode != 200) throw 'Layanan AI error (${res.statusCode}).';

  try {
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    final data = jsonDecode(
      body['candidates'][0]['content']['parts'][0]['text'] as String,
    );
    final persen = {
      for (final k in ['makan', 'kuliah', 'transport', 'tabungan'])
        k: (data[k] as num).round(),
    };
    // Guardrail: tolak hasil yang tidak masuk akal
    if (persen.values.any((v) => v < 0) ||
        persen.values.fold(0, (a, b) => a + b) != 100 ||
        persen['makan']! < 40 ||
        persen['tabungan']! < 5) {
      throw const FormatException();
    }
    return (persen: persen, tips: data['tips'] as String);
  } catch (_) {
    throw 'Jawaban AI tidak valid. Coba lagi.';
  }
}
