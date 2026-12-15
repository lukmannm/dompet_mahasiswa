import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dompet_mahasiswa/main.dart';
import 'package:dompet_mahasiswa/providers/transaction_provider.dart';

void main() {
  testWidgets('App renders main screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TransactionProvider(),
        child: const App(),
      ),
    );

    expect(find.text('Dompet Mahasiswa'), findsOneWidget);
  });
}