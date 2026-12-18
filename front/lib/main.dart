import 'package:material_ui/material_ui.dart';

import 'screens/map_screen.dart';
import 'screens/result_screen.dart';
import 'screens/search_screen.dart';
import 'screens/stocks_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  runApp(LocalisationMarcheApp(state: AppState()));
}

class LocalisationMarcheApp extends StatelessWidget {
  const LocalisationMarcheApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Localisation de marché',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      ),
    );
  }
}

/// Coquille : en-tête, quatre écrans synchronisés et barre de navigation.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _screens = [
    SearchScreen(),
    MapScreen(),
    StocksScreen(),
    ResultScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _Header(),
            Expanded(
              child: IndexedStack(index: state.tab, children: _screens),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tab,
        onDestinationSelected: state.goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Carte'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), label: 'Stocks'),
          NavigationDestination(
              icon: Icon(Icons.verified_outlined), label: 'Résultat'),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.place, color: Colors.white),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Localisation de marché',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              const Pill(
                label: 'Stocks mis à jour à l’instant',
                icon: Icons.circle,
                background: AppColors.greenSoft,
                foreground: AppColors.green,
              ),
              Pill(
                key: const Key('header-summary'),
                label:
                    '${state.quantity} boîtes · Recommandé : ${state.best.name}',
                background: AppColors.navy,
                foreground: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
