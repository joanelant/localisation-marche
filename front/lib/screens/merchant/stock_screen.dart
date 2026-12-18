import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/api_client.dart';
import '../../state/session.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

/// Gestion du stock d'un commerce : modifier, ajouter, retirer des produits.
class StockScreen extends StatefulWidget {
  const StockScreen({super.key, required this.shop});
  final Shop shop;

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  late Future<List<StockItem>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  ApiClient get _api => SessionScope.read(context).api;

  void _load() => setState(() {
    _future = _api.shopStocks(widget.shop.id);
  });

  void _toast(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _edit({
    StockItem? item,
    List<StockItem> current = const [],
  }) async {
    List<Product> choices = const [];
    if (item == null) {
      try {
        final taken = current.map((s) => s.productId).toSet();
        choices = (await _api.products())
            .where((p) => !taken.contains(p.id))
            .toList();
      } on ApiException catch (e) {
        _toast(e.message);
        return;
      }
      if (choices.isEmpty) {
        _toast('Tous les produits du catalogue sont déjà référencés.');
        return;
      }
    }
    if (!mounted) return;
    final result = await showDialog<(int, int, int)>(
      context: context,
      builder: (_) => _StockDialog(item: item, choices: choices),
    );
    if (result == null) return;
    final (productId, quantity, price) = result;
    try {
      await _api.saveStock(
        widget.shop.id,
        productId,
        quantity: quantity,
        price: price,
      );
      _toast('Stock enregistré.');
      _load();
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  Future<void> _delete(StockItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirer ce produit ?'),
        content: Text(
          '« ${item.productName} » ne sera plus proposé par ${widget.shop.name}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _api.deleteStock(widget.shop.id, item.productId);
      _load();
    } on ApiException catch (e) {
      _toast(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.shop.name)),
      body: AsyncView(
        future: _future,
        onRetry: _load,
        builder: (context, stocks) => Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                Text(
                  '${stocks.length} produits · touchez une ligne pour la modifier',
                  style: mutedText,
                ),
                const SizedBox(height: 8),
                for (final s in stocks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Card(
                      child: ListTile(
                        title: Text(
                          s.productName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${formatFcfa(s.price)} / ${s.unit}'),
                        leading: CircleAvatar(
                          backgroundColor: s.quantity == 0
                              ? AppColors.dangerSoft
                              : AppColors.primarySoft,
                          child: Text(
                            '${s.quantity}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: s.quantity == 0
                                  ? AppColors.danger
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Retirer',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(s),
                        ),
                        onTap: () => _edit(item: s),
                      ),
                    ),
                  ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                onPressed: () => _edit(current: stocks),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un produit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saisie de la quantité et du prix ; renvoie (productId, quantité, prix).
class _StockDialog extends StatefulWidget {
  const _StockDialog({this.item, this.choices = const []});
  final StockItem? item;
  final List<Product> choices;

  @override
  State<_StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<_StockDialog> {
  late final _quantity = TextEditingController(
    text: '${widget.item?.quantity ?? 0}',
  );
  late final _price = TextEditingController(
    text: '${widget.item?.price ?? ''}',
  );
  late int? _productId = widget.item?.productId;
  String? _error;

  void _submit() {
    final q = int.tryParse(_quantity.text);
    final p = int.tryParse(_price.text);
    final error = _productId == null
        ? 'Choisissez un produit.'
        : q == null || q < 0
        ? 'Quantité invalide.'
        : p == null || p <= 0
        ? 'Prix invalide.'
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, (_productId!, q!, p!));
  }

  @override
  void dispose() {
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: Text(widget.item?.productName ?? 'Ajouter un produit'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.item == null) ...[
            DropdownButtonFormField<int>(
              initialValue: _productId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Produit'),
              items: [
                for (final p in widget.choices)
                  DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              onChanged: (v) => setState(() => _productId = v),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const Key('stock-quantity'),
            controller: _quantity,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: InputDecoration(
              labelText: 'Quantité en stock',
              suffixText: widget.item?.unit,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('stock-price'),
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: const InputDecoration(
              labelText: 'Prix unitaire',
              suffixText: 'FCFA',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          key: const Key('stock-save'),
          onPressed: _submit,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
