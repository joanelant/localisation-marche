import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 01 — L'utilisateur saisit le produit et la quantité souhaitée.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: context.getInheritedWidgetOfExactType<AppScope>()!.notifier!.product,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = state.quantity;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PanelHeader(
                number: '01',
                title: 'Recherche',
                subtitle:
                    'Dites-nous ce qu’il vous faut, on compare les stocks autour de vous.',
              ),
              const SizedBox(height: 24),
              const Text('Produit recherché', style: labelStyle),
              const SizedBox(height: 8),
              TextField(
                key: const Key('product-field'),
                controller: _controller,
                onChanged: state.setProduct,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.field,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.green, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Quantité', style: labelStyle),
              const SizedBox(height: 8),
              _QuantityStepper(
                quantity: q,
                onChanged: state.setQuantity,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final n in const [2, 5, 9, 11]) ...[
                    if (n != 2) const SizedBox(width: 8),
                    Expanded(
                      child: _PresetChip(
                        label: '$n boîtes',
                        selected: q == n,
                        onTap: () => state.setQuantity(n),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              _ProductIllustration(
                summary: '$q × ${state.productLabel}',
                bestName: state.best.name,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Rechercher près de moi',
                icon: Icons.navigation_outlined,
                onPressed: () {
                  FocusScope.of(context).unfocus();
                  state.goTo(1);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});
  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget square({
      required IconData icon,
      required String tooltip,
      required bool enabled,
      required bool dark,
      required VoidCallback onTap,
    }) {
      return Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Material(
          color: dark ? AppColors.navy : AppColors.chip,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: enabled ? onTap : null,
            child: Tooltip(
              message: tooltip,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(icon, color: dark ? Colors.white : AppColors.navy),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          square(
            icon: Icons.remove,
            tooltip: 'Diminuer la quantité',
            enabled: quantity > AppState.minQuantity,
            dark: false,
            onTap: () => onChanged(quantity - 1),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                  text: '$quantity',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                TextSpan(
                  text: quantity > 1 ? '  boîtes' : '  boîte',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
              ]),
              textAlign: TextAlign.center,
            ),
          ),
          square(
            icon: Icons.add,
            tooltip: 'Augmenter la quantité',
            enabled: quantity < AppState.maxQuantity,
            dark: true,
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.orange : AppColors.chip,
      shape: const StadiumBorder(),
      elevation: selected ? 3 : 0,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : AppColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductIllustration extends StatelessWidget {
  const _ProductIllustration({required this.summary, required this.bestName});
  final String summary;
  final String bestName;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        color: const Color(0xFFEFF6FF),
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -40,
              top: -48,
              child: _blob(80, Colors.white.withValues(alpha: 0.7)),
            ),
            Positioned(
              right: -36,
              bottom: -56,
              child: _blob(96, const Color(0xFFDCEEFF)),
            ),
            Column(
              children: [
                SizedBox(
                  width: 190,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 20),
                        decoration: BoxDecoration(
                          borderRadius:
                              const BorderRadius.all(Radius.elliptical(95, 60)),
                          border: Border.all(
                              color: const Color(0xFFC7D3E4), width: 5),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFDFEFF), Color(0xFFE4ECF6)],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x240F2A5C),
                              blurRadius: 24,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFBFE0F5),
                            borderRadius:
                                BorderRadius.all(Radius.elliptical(75, 40)),
                          ),
                          child: const Center(
                            child: Text('🐟', style: TextStyle(fontSize: 48)),
                          ),
                        ),
                      ),
                      const Positioned(
                        bottom: -12,
                        child: Pill(
                          label: 'SARDINES',
                          fontSize: 10,
                          background: AppColors.navy,
                          foreground: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  summary,
                  key: const Key('product-summary'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    text: 'Recommandé pour l’instant : ',
                    children: [
                      TextSpan(
                        text: bestName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
