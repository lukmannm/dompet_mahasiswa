import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_screen.dart';
import 'screens/transaction_screen.dart';

const ink = Color(0xFF0B0B0C);
const lime = Color(0xFFC6F432);

void main() => runApp(ChangeNotifierProvider(
      create: (_) => TransactionProvider()..load(),
      child: const App(),
    ));

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? ink : Colors.white;
  final fg = dark ? Colors.white : ink;
  return ThemeData(
    brightness: b,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(seedColor: lime, brightness: b).copyWith(
      primary: fg,
      onPrimary: bg,
      surface: bg,
      onSurface: fg,
      secondaryContainer: lime,
      onSecondaryContainer: ink,
    ),
    appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: fg),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: lime, foregroundColor: ink),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: lime,
            foregroundColor: ink,
            minimumSize: const Size.fromHeight(52))),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<TransactionProvider>().isDark;
    return MaterialApp(
      title: 'Dompet Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const Home(),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int index = 0;
  static const pages = [
    DashboardScreen(),
    TransactionScreen(),
    ReportScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[index]),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah transaksi',
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}