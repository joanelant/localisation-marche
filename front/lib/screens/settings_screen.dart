import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../state/session.dart';
import '../theme.dart';

/// Adresse du serveur et position de démonstration.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _url = TextEditingController(
    text: SessionScope.read(context).apiUrl,
  );
  String? _status;
  bool _testing = false;

  Future<void> _saveAndTest() async {
    final session = SessionScope.read(context);
    await session.setApiUrl(_url.text);
    setState(() {
      _testing = true;
      _status = null;
    });
    try {
      final shops = await ApiClient(baseUrl: session.apiUrl).shops();
      _status = 'Connecté : ${shops.length} commerces disponibles.';
    } catch (e) {
      _status = '$e';
    }
    if (mounted) setState(() => _testing = false);
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Adresse de l’API',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Émulateur Android : http://10.0.2.2:3000. Téléphone réel : l’adresse IP du PC '
            'sur le même Wi-Fi, par ex. http://192.168.1.20:3000.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('api-url'),
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.dns_outlined),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: _testing ? null : _saveAndTest,
            child: Text(_testing ? 'Test en cours…' : 'Enregistrer et tester'),
          ),
          if (_status != null) ...[const SizedBox(height: 8), Text(_status!)],
          const Divider(height: 40),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Utiliser la position de démonstration'),
            subtitle: const Text(
              'Carrefour de l’Étoile Rouge, Cotonou — utile hors du Bénin.',
            ),
            value: session.useDemoPosition,
            onChanged: session.setUseDemoPosition,
          ),
          const Divider(height: 40),
          const Text(
            'Marché Proche — projet de développement mobile. Données de démonstration : '
            'les marchés existent, mais les supermarchés, stocks et prix sont fictifs. '
            'Carte © contributeurs OpenStreetMap.',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
