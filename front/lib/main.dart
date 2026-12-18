import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/merchant/merchant_screen.dart';
import 'screens/search_screen.dart';
import 'screens/shops_screen.dart';
import 'state/session.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AppSession(prefs: await SharedPreferences.getInstance());
  runApp(MarcheProcheApp(session: session));
  session.locate();
}

class MarcheProcheApp extends StatelessWidget {
  const MarcheProcheApp({super.key, required this.session});
  final AppSession session;

  @override
  Widget build(BuildContext context) => SessionScope(
    session: session,
    child: MaterialApp(
      title: 'Marché Proche',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const HomeShell(),
    ),
  );
}

/// Trois onglets : Rechercher, Commerces, Espace commerçant.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: const [SearchScreen(), ShopsScreen(), MerchantScreen()],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.search),
          selectedIcon: Icon(Icons.travel_explore),
          label: 'Rechercher',
        ),
        NavigationDestination(
          icon: Icon(Icons.map_outlined),
          selectedIcon: Icon(Icons.map),
          label: 'Commerces',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront),
          label: 'Commerçant',
        ),
      ],
    ),
  );
}
