import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/api_client.dart';
import '../../state/session.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'stock_screen.dart';

/// Onglet « Commerçant » : connexion, puis liste des commerces gérés.
class MerchantScreen extends StatelessWidget {
  const MerchantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace commerçant'),
        actions: [
          if (session.isLoggedIn)
            IconButton(
              tooltip: 'Se déconnecter',
              icon: const Icon(Icons.logout),
              onPressed: session.logout,
            ),
        ],
      ),
      body: session.isLoggedIn ? const _MerchantHome() : const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SessionScope.read(context)
          .login(_email.text.trim(), _password.text);
    } on ApiException catch (e) {
      _error = e.message;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Icon(Icons.storefront, size: 56, color: AppColors.primary),
      const SizedBox(height: 12),
      const Text(
        'Mettez à jour vos stocks : les clients voient immédiatement si vous avez '
        'leur produit en quantité suffisante.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 24),
      TextField(
        key: const Key('login-email'),
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(
          labelText: 'E-mail',
          prefixIcon: Icon(Icons.mail_outline),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('login-password'),
        controller: _password,
        obscureText: true,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          labelText: 'Mot de passe',
          prefixIcon: Icon(Icons.lock_outline),
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: AppColors.danger)),
      ],
      const SizedBox(height: 20),
      FilledButton(
        key: const Key('login-submit'),
        onPressed: _busy ? null : _submit,
        child: Text(_busy ? 'Connexion…' : 'Se connecter'),
      ),
      const SizedBox(height: 20),
      const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Comptes de démonstration :\n'
            '• etoile@marche.bj / marchand123 (Supermarché Étoile)\n'
            '• gbegamey@marche.bj / marchand123 (Marché Gbégamey)\n'
            '• admin@marche.bj / admin123 (tous les commerces)',
            style: TextStyle(fontSize: 13),
          ),
        ),
      ),
    ],
  );
}

class _MerchantHome extends StatefulWidget {
  const _MerchantHome();

  @override
  State<_MerchantHome> createState() => _MerchantHomeState();
}

class _MerchantHomeState extends State<_MerchantHome> {
  late Future<
    (List<Shop>, List<({String productName, int searches, int unmet})>)
  >
  _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final api = SessionScope.read(context).api;
    setState(() {
      _future = Future.wait([api.myShops(), api.stats()]).then(
        (r) => (
          r[0] as List<Shop>,
          r[1] as List<({String productName, int searches, int unmet})>,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionScope.of(context).user!;
    return AsyncView(
      future: _future,
      onRetry: _load,
      builder: (context, data) {
        final (shops, stats) = data;
        return RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text(
                'Bonjour ${user.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                user.isAdmin ? 'Administrateur' : user.email,
                style: mutedText,
              ),
              SectionTitle(
                user.isAdmin ? 'Tous les commerces' : 'Vos commerces',
              ),
              if (shops.isEmpty)
                const Text('Aucun commerce associé à ce compte.'),
              for (final s in shops)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: ShopAvatar(type: s.type),
                      title: Text(
                        s.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${s.productCount ?? 0} produits'
                        '${(s.outOfStockCount ?? 0) > 0 ? ' · ${s.outOfStockCount} en rupture' : ''}',
                      ),
                      trailing: const Icon(Icons.edit_note),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StockScreen(shop: s),
                          ),
                        );
                        if (mounted) _load();
                      },
                    ),
                  ),
                ),
              if (stats.isNotEmpty) ...[
                const SectionTitle('Produits les plus recherchés'),
                Card(
                  child: Column(
                    children: [
                      for (final s in stats.take(5))
                        ListTile(
                          dense: true,
                          title: Text(s.productName),
                          subtitle: s.unmet > 0
                              ? Text(
                                  '${s.unmet} recherche(s) sans commerce suffisant',
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                  ),
                                )
                              : null,
                          trailing: Text(
                            '${s.searches}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
