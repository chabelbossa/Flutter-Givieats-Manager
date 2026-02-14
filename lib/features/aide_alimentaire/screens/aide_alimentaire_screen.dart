import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../core/responsive.dart';
import '../../../services/donation_service.dart';
import '../../../services/menu_service.dart';
import '../../../services/api_client.dart';
import '../../../config/translations.dart';

class _MenuDish {
  final String id;
  final String name;
  final double price;
  const _MenuDish(this.id, this.name, this.price);
}

class _DietOption {
  final String key;
  final String label;
  final String emoji;
  const _DietOption(this.key, this.label, this.emoji);
}

class _AllergenOption {
  final String key;
  final String label;
  const _AllergenOption(this.key, this.label);
}

const _fallbackMenuDishes = <_MenuDish>[];

const _dietOptions = [
  _DietOption('vegan', 'Végan', '🌱'),
  _DietOption('vegetarien', 'Végétarien', '🥕'),
  _DietOption('halal', 'Halal', '🍖'),
  _DietOption('casher', 'Casher', '✡'),
  _DietOption('sans_gluten', 'Sans gluten', '🌾'),
];

const _allergensList = [
  _AllergenOption('gluten', 'Gluten'),
  _AllergenOption('crustaces', 'Crustacés'),
  _AllergenOption('oeufs', 'Œufs'),
  _AllergenOption('poissons', 'Poissons'),
  _AllergenOption('arachides', 'Arachides'),
  _AllergenOption('soja', 'Soja'),
  _AllergenOption('lait', 'Lait'),
  _AllergenOption('fruits_coque', 'Fruits à coque'),
  _AllergenOption('celeri', 'Céleri'),
  _AllergenOption('moutarde', 'Moutarde'),
  _AllergenOption('sesame', 'Sésame'),
  _AllergenOption('sulfites', 'Sulfites'),
  _AllergenOption('lupin', 'Lupin'),
  _AllergenOption('mollusques', 'Mollusques'),
];

class _SolidarityOffer {
  final String id;
  final String name;
  final double originalPrice;
  final double solidarityPrice;
  final int quantity;
  final String status;
  final List<String> dietLabels;
  _SolidarityOffer({required this.id, required this.name, required this.originalPrice, required this.solidarityPrice, this.quantity = 0, this.status = 'En ligne', this.dietLabels = const []});
}

class _UnsoldBasket {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String status;
  final String? description;
  final String? pickupStart;
  final String? pickupEnd;
  final List<String> dietLabels;
  _UnsoldBasket({required this.id, required this.name, required this.price, this.quantity = 1, this.status = 'En ligne', this.description, this.pickupStart, this.pickupEnd, this.dietLabels = const []});
}

class AideAlimentaireScreen extends ConsumerStatefulWidget {
  const AideAlimentaireScreen({super.key});

  @override
  ConsumerState<AideAlimentaireScreen> createState() => _AideAlimentaireScreenState();
}

class _AideAlimentaireScreenState extends ConsumerState<AideAlimentaireScreen> {
  String _activeTab = 'solidaires';
  String _viewMode = 'list';
  bool _showSolidarityModal = false;
  bool _showToast = false;
  String _toastMessage = '';
  _SolidarityOffer? _editingSolidarity;
  _UnsoldBasket? _editingUnsold;
  _UnsoldBasket? _showRemettrePopup;
  bool _isLoading = true;
  // ignore: unused_field
  String _solQuantityValue = '';
  // ignore: unused_field
  String _solHours = '';

  final DonationService _donationService = DonationService();
  final MenuService _menuService = MenuService();

  final List<_SolidarityOffer> _solidarityOffers = [];
  final List<_UnsoldBasket> _unsoldBaskets = [];
  List<_MenuDish> _menuDishes = List.from(_fallbackMenuDishes);

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      final restaurantId = ApiClient().restaurantId;
      if (restaurantId == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final results = await Future.wait([
        _donationService.fetchMenusSolidaires(restaurantId: restaurantId),
        _donationService.fetchPaniersSolidaires(restaurantId: restaurantId),
        _menuService.fetchMenuElements(restaurantId: restaurantId, itemsPerPage: 200),
      ]);

      final menusSolidaires = results[0];
      final paniersSolidaires = results[1];
      final menuElements = results[2];

      if (mounted) {
        setState(() {
          _solidarityOffers.clear();
          if (menusSolidaires.isNotEmpty) {
            for (final item in menusSolidaires) {
              _solidarityOffers.add(_SolidarityOffer(
                id: (item['id'] ?? item['@id'] ?? '').toString(),
                name: (item['nom'] ?? item['name'] ?? item['titre'] ?? 'Menu solidaire').toString(),
                originalPrice: _parseDouble(item['prixOriginal'] ?? item['prix'] ?? item['price'] ?? 0),
                solidarityPrice: _parseDouble(item['prixSolidaire'] ?? item['prixReduit'] ?? item['solidarityPrice'] ?? 0),
                quantity: _parseInt(item['quantite'] ?? item['quantity'] ?? 0),
                status: (item['statut'] ?? item['status'] ?? 'En ligne').toString(),
                dietLabels: _parseStringList(item['regimesAlimentaires'] ?? item['dietLabels'] ?? []),
              ));
            }
          }

          _unsoldBaskets.clear();
          if (paniersSolidaires.isNotEmpty) {
            for (final item in paniersSolidaires) {
              _unsoldBaskets.add(_UnsoldBasket(
                id: (item['id'] ?? item['@id'] ?? '').toString(),
                name: (item['nom'] ?? item['name'] ?? item['titre'] ?? 'Panier invendu').toString(),
                price: _parseDouble(item['prix'] ?? item['price'] ?? 0),
                quantity: _parseInt(item['quantite'] ?? item['quantity'] ?? 1),
                status: (item['statut'] ?? item['status'] ?? 'En ligne').toString(),
                description: (item['description'] ?? '').toString(),
                pickupStart: item['heureDebutRetrait']?.toString() ?? item['pickupStart']?.toString(),
                pickupEnd: item['heureFinRetrait']?.toString() ?? item['pickupEnd']?.toString(),
                dietLabels: _parseStringList(item['regimesAlimentaires'] ?? item['dietLabels'] ?? []),
              ));
            }
          }

          if (menuElements.isNotEmpty) {
            _menuDishes = menuElements.map((item) {
              final id = (item['id'] ?? item['@id'] ?? '').toString();
              final name = (item['nom'] ?? item['name'] ?? item['titre'] ?? '').toString();
              final price = _parseDouble(item['prix'] ?? item['price'] ?? 0);
              return _MenuDish(id, name, price);
            }).where((d) => d.name.isNotEmpty).toList();
          }

          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  List<String> _parseStringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  List<String> _solSelectedDishes = [];
  Map<String, String> _solPrices = {};
  String _solQuantityType = 'unlimited';
  String _solAvailability = 'always';
  List<String> _solDays = [];
  List<String> _solDietLabels = [];
  List<String> _solAllergens = [];

  String _unsoldName = '';
  String _unsoldDescription = '';
  String _unsoldContents = '';
  String _unsoldPrice = '';
  String _unsoldQuantity = '1';
  String _unsoldTva = '5.5';
  String _unsoldPickupStart = '';
  String _unsoldPickupEnd = '';
  List<String> _unsoldDietLabels = [];
  List<String> _unsoldAllergens = [];

  String _remettreStart = '';
  String _remettreEnd = '';

  void _resetSolForm() {
    _solSelectedDishes = [];
    _solPrices = {};
    _solQuantityType = 'unlimited';
    _solAvailability = 'always';
    _solDays = [];
    _solDietLabels = [];
    _solAllergens = [];
    _editingSolidarity = null;
  }

  void _resetUnsoldForm() {
    _unsoldName = '';
    _unsoldDescription = '';
    _unsoldContents = '';
    _unsoldPrice = '';
    _unsoldQuantity = '1';
    _unsoldTva = '5.5';
    _unsoldPickupStart = '';
    _unsoldPickupEnd = '';
    _unsoldDietLabels = [];
    _unsoldAllergens = [];
    _editingUnsold = null;
  }

  void _showToastMsg(String msg) {
    setState(() { _showToast = true; _toastMessage = msg; });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showToast = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_viewMode == 'createUnsold' || _viewMode == 'editUnsold') {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: Stack(children: [_buildUnsoldFormView(), if (_showToast) _buildToast()])),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                _buildStatsRow(),
                _buildBanner(),
                _buildTabsBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: Responsive.screenPadding(context),
                    child: _activeTab == 'solidaires' ? _buildSolidarityTab() : _buildUnsoldTab(),
                  ),
                ),
              ],
            ),
            if (_showSolidarityModal) _buildSolidarityModal(),
            if (_showRemettrePopup != null) _buildRemettrePopup(),
            if (_showToast) _buildToast(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          const Icon(Icons.favorite, color: AppColors.error, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTranslations.get('food_program'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text(AppTranslations.get('propose_reduced'),
                    style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final stats = [
      {'label': AppTranslations.get('distributed'), 'value': '${_solidarityOffers.length + _unsoldBaskets.length}', 'color': AppColors.accent},
      {'label': AppTranslations.get('helped_label'), 'value': '124', 'color': AppColors.primary},
      {'label': AppTranslations.get('savings_label'), 'value': '456 €', 'color': AppColors.success},
      {'label': AppTranslations.get('revenue_label'), 'value': '1 234 €', 'color': AppColors.info},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: stats.map((s) {
          final color = s['color'] as Color;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(s['value'] as String, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
                  Text(s['label'] as String, style: GoogleFonts.nunito(fontSize: 11, color: color.withValues(alpha: 0.8))),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.info, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppTranslations.get('partnership_banner'),
              style: GoogleFonts.nunito(fontSize: 12, color: AppColors.info, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabsBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          _buildTabBtn('solidaires', AppTranslations.get('solidarity_baskets'), Icons.shopping_bag_outlined),
          const SizedBox(width: 8),
          _buildTabBtn('invendus', AppTranslations.get('unsold_baskets'), Icons.inventory_2_outlined),
        ],
      ),
    );
  }

  Widget _buildTabBtn(String key, String label, IconData icon) {
    final isActive = _activeTab == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isActive ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: isActive ? Colors.white : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSolidarityTab() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppTranslations.get('solidarity_offers'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700)),
            ElevatedButton.icon(
              onPressed: () { _resetSolForm(); setState(() => _showSolidarityModal = true); },
              icon: const Icon(Icons.add, size: 18),
              label: Text('Créer', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_solidarityOffers.isEmpty)
          _buildEmptyState('Aucune offre solidaire', 'Créez votre première offre solidaire pour aider les personnes en précarité')
        else
          ..._solidarityOffers.map((offer) => _buildSolidarityCard(offer)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSolidarityCard(_SolidarityOffer offer) {
    final isActive = offer.status == 'En ligne';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.restaurant, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.name, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(children: [
                  Text('${offer.originalPrice.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary, decoration: TextDecoration.lineThrough)),
                  const SizedBox(width: 8),
                  Text('${offer.solidarityPrice.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.success)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: isActive ? AppColors.successLight : AppColors.warningLight, borderRadius: BorderRadius.circular(8)),
                    child: Text(offer.status, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? AppColors.success : AppColors.accent)),
                  ),
                ]),
                if (offer.dietLabels.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(spacing: 4, children: offer.dietLabels.map((d) {
                    final diet = _dietOptions.firstWhere((o) => o.key == d, orElse: () => const _DietOption('', '', ''));
                    return Text('${diet.emoji} ${diet.label}', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary));
                  }).toList()),
                ],
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary), onPressed: () {
            _editingSolidarity = offer;
            _solSelectedDishes = [offer.id];
            setState(() => _showSolidarityModal = true);
          }),
          IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error), onPressed: () {
            setState(() => _solidarityOffers.removeWhere((o) => o.id == offer.id));
            _showToastMsg('Offre supprimée');
          }),
        ],
      ),
    );
  }

  Widget _buildUnsoldTab() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppTranslations.get('unsold_baskets'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700)),
            ElevatedButton.icon(
              onPressed: () { _resetUnsoldForm(); setState(() => _viewMode = 'createUnsold'); },
              icon: const Icon(Icons.add, size: 18),
              label: Text('Créer', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_unsoldBaskets.isEmpty)
          _buildEmptyState('Aucun panier invendu', 'Créez votre premier panier invendu pour réduire le gaspillage')
        else
          ..._unsoldBaskets.map((basket) => _buildUnsoldCard(basket)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildUnsoldCard(_UnsoldBasket basket) {
    final isActive = basket.status == 'En ligne';
    final isExpired = basket.status == 'Expiré';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.inventory_2_outlined, color: AppColors.accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(basket.name, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text('${basket.price.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.accent)),
                      const SizedBox(width: 8),
                      Text('x${basket.quantity}', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.successLight : isExpired ? AppColors.errorLight : AppColors.warningLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(basket.status, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? AppColors.success : isExpired ? AppColors.error : AppColors.accent)),
                      ),
                    ]),
                    if (basket.dietLabels.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(spacing: 4, children: basket.dietLabels.map((d) {
                        final diet = _dietOptions.firstWhere((o) => o.key == d, orElse: () => const _DietOption('', '', ''));
                        return Text('${diet.emoji} ${diet.label}', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary));
                      }).toList()),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (isExpired)
                TextButton.icon(
                  onPressed: () => setState(() { _showRemettrePopup = basket; _remettreStart = ''; _remettreEnd = ''; }),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(AppTranslations.get('edit'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(foregroundColor: AppColors.success),
                ),
              if (!isExpired)
                IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary), onPressed: () {
                  _editingUnsold = basket;
                  _unsoldName = basket.name;
                  _unsoldPrice = basket.price.toString();
                  _unsoldQuantity = basket.quantity.toString();
                  _unsoldDescription = basket.description ?? '';
                  _unsoldDietLabels = List.from(basket.dietLabels);
                  setState(() => _viewMode = 'editUnsold');
                }),
              IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error), onPressed: () {
                setState(() => _unsoldBaskets.removeWhere((b) => b.id == basket.id));
                _showToastMsg('Panier supprimé');
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textTertiary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(subtitle, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSolidarityModal() {
    return GestureDetector(
      onTap: () { setState(() => _showSolidarityModal = false); _resetSolForm(); },
      child: Container(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_editingSolidarity != null ? 'Modifier le panier solidaire' : 'Créer un panier solidaire',
                            style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700)),
                        IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () { setState(() => _showSolidarityModal = false); _resetSolForm(); }),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sélectionnez les plats', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          ..._menuDishes.map((dish) {
                            final isSelected = _solSelectedDishes.contains(dish.id);
                            return GestureDetector(
                              onTap: () => setState(() {
                                if (isSelected) { _solSelectedDishes.remove(dish.id); } else { _solSelectedDishes.add(dish.id); }
                              }),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                                ),
                                child: Row(children: [
                                  Container(
                                    width: 20, height: 20,
                                    decoration: BoxDecoration(color: isSelected ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(4), border: Border.all(color: isSelected ? AppColors.primary : AppColors.border)),
                                    child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(dish.name, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500))),
                                  Text('${dish.price.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                                ]),
                              ),
                            );
                          }),
                          if (_solSelectedDishes.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(AppTranslations.get('solidarity_price'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            ..._solSelectedDishes.map((dishId) {
                              final dish = _menuDishes.firstWhere((d) => d.id == dishId);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(children: [
                                  Expanded(child: Text(dish.name, style: GoogleFonts.nunito(fontSize: 13))),
                                  SizedBox(
                                    width: 100,
                                    child: TextField(
                                      keyboardType: TextInputType.number,
                                      onChanged: (v) => setState(() => _solPrices[dishId] = v),
                                      style: GoogleFonts.nunito(fontSize: 13),
                                      decoration: InputDecoration(
                                        hintText: (dish.price * 0.3).toStringAsFixed(2),
                                        suffixText: '€',
                                        isDense: true,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ),
                                ]),
                              );
                            }),
                          ],
                          const SizedBox(height: 16),
                          Text('Quantité', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(children: [
                            _buildRadioOption('Illimité', _solQuantityType == 'unlimited', () => setState(() => _solQuantityType = 'unlimited'), icon: Icons.all_inclusive),
                            const SizedBox(width: 8),
                            _buildRadioOption('Limité', _solQuantityType == 'limited', () => setState(() => _solQuantityType = 'limited')),
                          ]),
                          if (_solQuantityType == 'limited') ...[
                            const SizedBox(height: 8),
                            TextField(keyboardType: TextInputType.number, onChanged: (v) => setState(() => _solQuantityValue = v), style: GoogleFonts.nunito(fontSize: 13),
                              decoration: InputDecoration(hintText: 'Nombre', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                          ],
                          const SizedBox(height: 16),
                          Text('Disponibilité', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Row(children: [
                            _buildRadioOption('Toujours disponible', _solAvailability == 'always', () => setState(() => _solAvailability = 'always')),
                            const SizedBox(width: 8),
                            Expanded(child: _buildRadioOption('Jours / horaires spécifiques', _solAvailability == 'specific', () => setState(() => _solAvailability = 'specific'))),
                          ]),
                          if (_solAvailability == 'specific') ...[
                            const SizedBox(height: 8),
                            Wrap(spacing: 6, children: ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'].map((day) {
                              final isActive = _solDays.contains(day);
                              return GestureDetector(
                                onTap: () => setState(() { isActive ? _solDays.remove(day) : _solDays.add(day); }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: isActive ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isActive ? AppColors.primary : AppColors.border)),
                                  child: Text(day, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w500, color: isActive ? Colors.white : AppColors.textSecondary)),
                                ),
                              );
                            }).toList()),
                            const SizedBox(height: 8),
                            TextField(onChanged: (v) => setState(() => _solHours = v), style: GoogleFonts.nunito(fontSize: 13),
                              decoration: InputDecoration(hintText: 'ex: 11:30 - 14:00', isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                          ],
                          const SizedBox(height: 16),
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text('Description (optionnel)', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                          ]),
                          const SizedBox(height: 6),
                          Wrap(spacing: 6, runSpacing: 6, children: _dietOptions.map((opt) {
                            final isActive = _solDietLabels.contains(opt.key);
                            return GestureDetector(
                              onTap: () => setState(() { isActive ? _solDietLabels.remove(opt.key) : _solDietLabels.add(opt.key); }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: isActive ? AppColors.primary.withValues(alpha: 0.1) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isActive ? AppColors.primary : AppColors.border)),
                                child: Text('${opt.emoji} ${opt.label}', style: GoogleFonts.nunito(fontSize: 12, color: isActive ? AppColors.primary : AppColors.textSecondary)),
                              ),
                            );
                          }).toList()),
                          const SizedBox(height: 16),
                          Text('Allergènes', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Wrap(spacing: 6, runSpacing: 6, children: _allergensList.map((al) {
                            final isActive = _solAllergens.contains(al.key);
                            return GestureDetector(
                              onTap: () => setState(() { isActive ? _solAllergens.remove(al.key) : _solAllergens.add(al.key); }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: isActive ? AppColors.error.withValues(alpha: 0.1) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isActive ? AppColors.error.withValues(alpha: 0.5) : AppColors.border)),
                                child: Text(al.label, style: GoogleFonts.nunito(fontSize: 12, color: isActive ? AppColors.error : AppColors.textSecondary)),
                              ),
                            );
                          }).toList()),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () { setState(() => _showSolidarityModal = false); _resetSolForm(); },
                          child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600))),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          onPressed: _solSelectedDishes.isEmpty ? null : () { setState(() => _showSolidarityModal = false); _showToastMsg(_editingSolidarity != null ? 'Offre modifiée' : 'Offre créée'); _resetSolForm(); },
                          icon: const Icon(Icons.check, size: 18),
                          label: Text(_editingSolidarity != null ? 'Modifier' : 'Créer', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption(String label, bool isActive, VoidCallback onTap, {IconData? icon}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: isActive ? AppColors.primary.withValues(alpha: 0.08) : Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: isActive ? AppColors.primary : AppColors.border)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[Icon(icon, size: 16, color: isActive ? AppColors.primary : AppColors.textSecondary), const SizedBox(width: 6)],
            Flexible(child: Text(label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w500, color: isActive ? AppColors.primary : AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
          ]),
        ),
      ),
    );
  }

  Widget _buildUnsoldFormView() {
    final isEditing = _viewMode == 'editUnsold';
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, size: 22), onPressed: () { setState(() => _viewMode = 'list'); _resetUnsoldForm(); }),
              const SizedBox(width: 8),
              Expanded(child: Text('Paniers invendus - ${isEditing ? "modifier un panier invendu" : "créer un panier invendu"}',
                  style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _formLabel('Nom'),
                _formInput(hint: 'ex: Panier surprise du jour', value: _unsoldName, onChanged: (v) => setState(() => _unsoldName = v)),
                const SizedBox(height: 16),
                _formLabel('Photo'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                      child: const Icon(Icons.inventory_2_outlined, size: 32, color: AppColors.textTertiary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Up to 10 MB JPEG, PNG', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                      Text('Height: 550 px Width: 440 px', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.add, size: 16),
                        label: Text('Ajouter / modifier', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary, side: const BorderSide(color: AppColors.primary), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      ),
                    ])),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _formLabel('Description (optionnel)'),
                ]),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: _dietOptions.map((opt) {
                  final isActive = _unsoldDietLabels.contains(opt.key);
                  return GestureDetector(
                    onTap: () => setState(() { isActive ? _unsoldDietLabels.remove(opt.key) : _unsoldDietLabels.add(opt.key); }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: isActive ? AppColors.primary.withValues(alpha: 0.1) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isActive ? AppColors.primary : AppColors.border)),
                      child: Text('${opt.emoji} ${opt.label}', style: GoogleFonts.nunito(fontSize: 12, color: isActive ? AppColors.primary : AppColors.textSecondary)),
                    ),
                  );
                }).toList()),
                const SizedBox(height: 8),
                _formTextarea(hint: 'Décrivez votre panier...', value: _unsoldDescription, onChanged: (v) => setState(() => _unsoldDescription = v), maxLines: 3),
                const SizedBox(height: 16),
                _formLabel('Contenu'),
                _formTextarea(hint: 'ex: 1 plat principal + 1 dessert', value: _unsoldContents, onChanged: (v) => setState(() => _unsoldContents = v), maxLines: 2),
                const SizedBox(height: 16),
                _formLabel('Allergènes'),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: _allergensList.map((al) {
                  final isActive = _unsoldAllergens.contains(al.key);
                  return GestureDetector(
                    onTap: () => setState(() { isActive ? _unsoldAllergens.remove(al.key) : _unsoldAllergens.add(al.key); }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: isActive ? AppColors.error.withValues(alpha: 0.1) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isActive ? AppColors.error.withValues(alpha: 0.5) : AppColors.border)),
                      child: Text(al.label, style: GoogleFonts.nunito(fontSize: 12, color: isActive ? AppColors.error : AppColors.textSecondary)),
                    ),
                  );
                }).toList()),
                const SizedBox(height: 16),
                _formLabel('Menu (par défaut)'),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(AppTranslations.get('unsold_baskets'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _formLabel('Prix (par défaut)'),
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.1), borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)), border: Border.all(color: AppColors.border)),
                        child: Text('€', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: AppColors.accent))),
                      Expanded(child: TextField(keyboardType: TextInputType.number, onChanged: (v) => setState(() => _unsoldPrice = v), controller: TextEditingController(text: _unsoldPrice), style: GoogleFonts.nunito(fontSize: 13),
                        decoration: const InputDecoration(hintText: '3.99', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)))))),
                    ]),
                  ])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _formLabel('Quantité (journalier)'),
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)), border: Border.all(color: AppColors.border)),
                        child: Text('Qté', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary))),
                      Expanded(child: TextField(keyboardType: TextInputType.number, onChanged: (v) => setState(() => _unsoldQuantity = v), controller: TextEditingController(text: _unsoldQuantity), style: GoogleFonts.nunito(fontSize: 13),
                        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)))))),
                    ]),
                  ])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _formLabel('TVA (taxe rate)'),
                    const SizedBox(height: 6),
                    Row(children: [
                      Expanded(child: TextField(keyboardType: TextInputType.number, onChanged: (v) => setState(() => _unsoldTva = v), controller: TextEditingController(text: _unsoldTva), style: GoogleFonts.nunito(fontSize: 13),
                        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)))))),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10), decoration: BoxDecoration(color: AppColors.textTertiary.withValues(alpha: 0.1), borderRadius: const BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)), border: Border.all(color: AppColors.border)),
                        child: Text('%', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
                    ]),
                  ])),
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _formLabel('Début de récupération'),
                    const SizedBox(height: 6),
                    _formInput(hint: 'Date et heure', value: _unsoldPickupStart, onChanged: (v) => setState(() => _unsoldPickupStart = v)),
                  ])),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _formLabel('Fin de récupération'),
                    const SizedBox(height: 6),
                    _formInput(hint: 'Date et heure', value: _unsoldPickupEnd, onChanged: (v) => setState(() => _unsoldPickupEnd = v)),
                  ])),
                ]),
                const SizedBox(height: 16),
                _formLabel('Mode de récupération'),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('À emporter uniquement', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
                  ]),
                ),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_unsoldName.isEmpty || _unsoldPrice.isEmpty) ? null : () { setState(() => _viewMode = 'list'); _showToastMsg(isEditing ? 'Panier modifié' : 'Panier créé'); _resetUnsoldForm(); },
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(AppTranslations.get('save'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () { setState(() { _unsoldBaskets.removeWhere((b) => b.id == _editingUnsold?.id); _viewMode = 'list'; }); _showToastMsg('Panier supprimé'); _resetUnsoldForm(); },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary.withValues(alpha: 0.1), foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () { _showToastMsg('Panier dupliqué'); },
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(AppTranslations.get('duplicate'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary.withValues(alpha: 0.1), foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ],
                ]),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemettrePopup() {
    return GestureDetector(
      onTap: () => setState(() => _showRemettrePopup = null),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Remettre en ligne', style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700)),
                    IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => setState(() => _showRemettrePopup = null)),
                  ]),
                  const SizedBox(height: 12),
                  Text('Définissez les nouveaux horaires de récupération pour « ${_showRemettrePopup?.name} »',
                      style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  _formLabel('Début de récupération'),
                  const SizedBox(height: 6),
                  _formInput(hint: 'Date et heure', value: _remettreStart, onChanged: (v) => setState(() => _remettreStart = v)),
                  const SizedBox(height: 12),
                  _formLabel('Fin de récupération'),
                  const SizedBox(height: 6),
                  _formInput(hint: 'Date et heure', value: _remettreEnd, onChanged: (v) => setState(() => _remettreEnd = v)),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TextButton(onPressed: () => setState(() => _showRemettrePopup = null), child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600))),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: (_remettreStart.isEmpty || _remettreEnd.isEmpty) ? null : () { setState(() => _showRemettrePopup = null); _showToastMsg('Panier remis en ligne'); },
                      icon: const Icon(Icons.check, size: 18),
                      label: Text('Remettre en ligne', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToast() {
    return Positioned(
      bottom: 40, left: 20, right: 20,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(12), boxShadow: [const BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(_toastMessage, style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
          ]),
        ),
      ),
    );
  }

  Widget _formLabel(String label) => Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary));

  Widget _formInput({required String hint, required String value, required ValueChanged<String> onChanged}) {
    return TextField(
      onChanged: onChanged,
      controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
      style: GoogleFonts.nunito(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
        filled: true,
        fillColor: AppColors.background,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
      ),
    );
  }

  Widget _formTextarea({required String hint, required String value, required ValueChanged<String> onChanged, int maxLines = 3}) {
    return TextField(
      onChanged: onChanged,
      controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
      maxLines: maxLines,
      style: GoogleFonts.nunito(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
        filled: true,
        fillColor: AppColors.background,
        isDense: true,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
      ),
    );
  }
}
