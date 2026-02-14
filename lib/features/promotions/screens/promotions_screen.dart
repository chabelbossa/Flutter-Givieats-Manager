import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../providers/menu_provider.dart';
import '../../../providers/client_provider.dart';
import '../../../providers/promotion_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../widgets/offer_card.dart';
import '../widgets/offer_modal.dart';

const List<Map<String, String>> _defaultLoyaltyRules = [
  {'discount': '-15%', 'desc': 'Pendant 10 jours', 'condition': 'après 3 commandes passées durant 30 jours'},
  {'discount': '-20%', 'desc': 'Pendant 15 jours', 'condition': 'après 7 commandes passées durant 30 jours'},
  {'discount': '-5%', 'desc': '', 'condition': 'sur les commandes groupées dépassant 100€'},
  {'discount': '-7%', 'desc': '', 'condition': 'sur les commandes groupées dépassant 150€'},
  {'discount': '-10%', 'desc': '', 'condition': 'sur les commandes groupées dépassant 200€'},
];

List<Map<String, String>> _buildLoyaltyRulesFromApi(Map<String, dynamic>? fidelityProgram) {
  if (fidelityProgram == null) return _defaultLoyaltyRules;

  final List<Map<String, String>> rules = [];

  final paliers = fidelityProgram['paliers'] ?? fidelityProgram['tiers'] ?? fidelityProgram['rules'] ?? fidelityProgram['reductions'];
  if (paliers is List && paliers.isNotEmpty) {
    for (final palier in paliers) {
      final reduction = palier['reduction'] ?? palier['discount'] ?? palier['pourcentage'] ?? palier['percentage'];
      final duree = palier['duree'] ?? palier['duration'] ?? palier['dureeJours'] ?? palier['durationDays'];
      final nbCommandes = palier['nbCommandes'] ?? palier['orderCount'] ?? palier['nombreCommandes'] ?? palier['minOrders'];
      final periode = palier['periode'] ?? palier['period'] ?? palier['periodeJours'] ?? palier['periodDays'];
      final montantMin = palier['montantMin'] ?? palier['minAmount'] ?? palier['montant'];
      final type = palier['type']?.toString() ?? '';

      if (type == 'groupe' || type == 'grouped' || montantMin != null) {
        rules.add({
          'discount': '-${reduction}%',
          'desc': '',
          'condition': 'sur les commandes groupées dépassant ${montantMin}€',
        });
      } else {
        final descPart = duree != null ? 'Pendant $duree jours' : '';
        final condPart = nbCommandes != null && periode != null
            ? 'après $nbCommandes commandes passées durant $periode jours'
            : '';
        rules.add({
          'discount': '-${reduction}%',
          'desc': descPart,
          'condition': condPart,
        });
      }
    }
  }

  if (rules.isEmpty) {
    final r1 = fidelityProgram['reduction1'] ?? fidelityProgram['discount1'];
    final d1 = fidelityProgram['duree1'] ?? fidelityProgram['duration1'];
    final c1 = fidelityProgram['nbCommandes1'] ?? fidelityProgram['orderCount1'];
    final p1 = fidelityProgram['periode1'] ?? fidelityProgram['period1'];

    final r2 = fidelityProgram['reduction2'] ?? fidelityProgram['discount2'];
    final d2 = fidelityProgram['duree2'] ?? fidelityProgram['duration2'];
    final c2 = fidelityProgram['nbCommandes2'] ?? fidelityProgram['orderCount2'];
    final p2 = fidelityProgram['periode2'] ?? fidelityProgram['period2'];

    if (r1 != null) {
      rules.add({
        'discount': '-${r1}%',
        'desc': d1 != null ? 'Pendant $d1 jours' : '',
        'condition': c1 != null && p1 != null ? 'après $c1 commandes passées durant $p1 jours' : '',
      });
    }
    if (r2 != null) {
      rules.add({
        'discount': '-${r2}%',
        'desc': d2 != null ? 'Pendant $d2 jours' : '',
        'condition': c2 != null && p2 != null ? 'après $c2 commandes passées durant $p2 jours' : '',
      });
    }

    final g1 = fidelityProgram['reductionGroupe1'] ?? fidelityProgram['groupDiscount1'];
    final m1 = fidelityProgram['montantGroupe1'] ?? fidelityProgram['groupAmount1'];
    final g2 = fidelityProgram['reductionGroupe2'] ?? fidelityProgram['groupDiscount2'];
    final m2 = fidelityProgram['montantGroupe2'] ?? fidelityProgram['groupAmount2'];
    final g3 = fidelityProgram['reductionGroupe3'] ?? fidelityProgram['groupDiscount3'];
    final m3 = fidelityProgram['montantGroupe3'] ?? fidelityProgram['groupAmount3'];

    if (g1 != null && m1 != null) {
      rules.add({'discount': '-${g1}%', 'desc': '', 'condition': 'sur les commandes groupées dépassant ${m1}€'});
    }
    if (g2 != null && m2 != null) {
      rules.add({'discount': '-${g2}%', 'desc': '', 'condition': 'sur les commandes groupées dépassant ${m2}€'});
    }
    if (g3 != null && m3 != null) {
      rules.add({'discount': '-${g3}%', 'desc': '', 'condition': 'sur les commandes groupées dépassant ${m3}€'});
    }
  }

  return rules.isNotEmpty ? rules : _defaultLoyaltyRules;
}

class PromotionsScreen extends ConsumerStatefulWidget {
  const PromotionsScreen({super.key});

  @override
  ConsumerState<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends ConsumerState<PromotionsScreen> {
  bool _loyaltyEnabled = false;
  String? _loyaltyDate;
  bool _showModal = false;
  Map<String, dynamic>? _editingPromo;
  String? _deleteConfirm;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadData());
  }

  Future<void> _loadData() async {
    await Future.wait([
      ref.read(promotionProvider.notifier).loadAll(),
      ref.read(menuProvider.notifier).loadAll(),
      ref.read(menuProvider.notifier).loadDishesAndExtras(),
      ref.read(clientProvider.notifier).loadClients(),
    ]);
    final state = ref.read(promotionProvider);
    final fidelity = state.fidelityProgram;
    if (fidelity != null) {
      setState(() {
        _loyaltyEnabled = fidelity['actif'] == true || fidelity['adherent'] == true;
        _loyaltyDate = fidelity['dateAdhesion']?.toString() ?? fidelity['date_adhesion']?.toString();
      });
    }
  }

  Future<void> _handleToggleLoyalty() async {
    final newVal = !_loyaltyEnabled;
    setState(() => _loyaltyEnabled = newVal);
    try {
      final success = await ref.read(promotionProvider.notifier).toggleFidelityProgram();
      if (!success) {
        setState(() => _loyaltyEnabled = !newVal);
      }
    } catch (_) {
      setState(() => _loyaltyEnabled = !newVal);
    }
  }

  Future<void> _handleSavePromo(Map<String, dynamic> promoData) async {
    final notifier = ref.read(promotionProvider.notifier);
    final apiId = promoData['apiId']?.toString();
    if (apiId != null && apiId.isNotEmpty) {
      await notifier.updatePromotion(apiId, promoData);
    } else {
      await notifier.createPromotion(promoData);
    }
    setState(() {
      _showModal = false;
      _editingPromo = null;
    });
  }

  Map<String, dynamic> _mapPromoForCard(Map<String, dynamic> promo) {
    final apiType = (promo['reductionType'] ?? promo['type'] ?? 'pourcentage').toString();
    final value = promo['value'] ?? promo['reduction'] ?? promo['valeur'] ?? 0;
    return {
      ...promo,
      'type': apiType,
      'value': value is num ? value : num.tryParse(value.toString()) ?? 0,
      'active': promo['active'] ?? promo['actif'] ?? false,
      'startDate': promo['startDate'] ?? promo['dateDebut'],
      'endDate': promo['endDate'] ?? promo['dateFin'],
      'color': promo['color'] ?? promo['couleur'] ?? 'orange',
      'categories': promo['categories'] ?? [],
      'minOrder': promo['minOrder'] ?? promo['minCommande'],
      'maxDiscount': promo['maxDiscount'] ?? promo['maxReduction'],
      'dateActivation': promo['dateActivation'] ?? promo['activatedAt'] ?? promo['dateDebut'],
      'allTime': promo['allTime'] ?? (promo['dateFin'] == null),
      'apiId': promo['apiId'] ?? (promo['@id'] ?? promo['id'] ?? '').toString().replaceAll(RegExp(r'.*/'), ''),
    };
  }

  void _handleEditPromo(Map<String, dynamic> promo) {
    setState(() {
      _editingPromo = _mapPromoForCard(promo);
      _showModal = true;
    });
  }

  void _handleTogglePromo(Map<String, dynamic> promo) {
    final mapped = _mapPromoForCard(promo);
    final isActive = mapped['active'] == true;
    final apiId = mapped['apiId']?.toString() ?? mapped['id']?.toString();
    if (apiId == null) return;

    if (!isActive) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.accent, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Activer la promotion',
                  style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          content: Text(
            'En activant cette promotion, vous vous engagez pour un minimum de 3 mois.',
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF5F5F5),
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref.read(promotionProvider.notifier).togglePromotion(apiId);
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(AppTranslations.get('activate'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
    } else {
      final dateActivation = mapped['dateActivation'] ?? mapped['activatedAt'];
      String engagementMessage = 'Votre promotion restera active jusqu\'à la fin de la période d\'engagement de 3 mois.';
      if (dateActivation != null) {
        try {
          final activatedDate = DateTime.parse(dateActivation.toString());
          final engagementEnd = DateTime(activatedDate.year, activatedDate.month + 3, activatedDate.day);
          final now = DateTime.now();
          if (now.isBefore(engagementEnd)) {
            final remaining = engagementEnd.difference(now).inDays;
            engagementMessage = 'Votre promotion restera active jusqu\'à la fin de la période d\'engagement de 3 mois.\n\nIl reste $remaining jours avant la fin de l\'engagement.';
          }
        } catch (_) {}
      }

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Désactiver la promotion',
                  style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          content: Text(
            engagementMessage,
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF5F5F5),
                foregroundColor: AppColors.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref.read(promotionProvider.notifier).togglePromotion(apiId);
              },
              style: TextButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(AppTranslations.get('deactivate'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
    }
  }

  void _handleRequestDelete(Map<String, dynamic> promo) {
    setState(() {
      _deleteConfirm = promo['id']?.toString();
    });
  }

  Future<void> _handleConfirmDelete() async {
    final promoState = ref.read(promotionProvider);
    final promo = promoState.promotions.firstWhere(
      (p) => p['id']?.toString() == _deleteConfirm,
      orElse: () => {},
    );
    if (promo.isEmpty) {
      setState(() => _deleteConfirm = null);
      return;
    }
    final apiId = promo['apiId']?.toString() ?? promo['id']?.toString();
    if (apiId != null && apiId.isNotEmpty) {
      await ref.read(promotionProvider.notifier).deletePromotion(apiId);
    }
    setState(() => _deleteConfirm = null);
  }

  @override
  Widget build(BuildContext context) {
    final promoState = ref.watch(promotionProvider);
    final menuState = ref.watch(menuProvider);
    final clientState = ref.watch(clientProvider);

    final categoriesData = menuState.categories.map((cat) {
      final catId = (cat['id'] ?? cat['@id'] ?? '').toString();
      final catLabel = (cat['nom'] ?? cat['name'] ?? cat['libelle'] ?? 'Sans nom').toString();
      final items = menuState.menuElements.where((el) {
        final elCatId = (el['categorie'] ?? el['category'] ?? el['categorieId'] ?? '').toString();
        return elCatId == catId || elCatId.contains(catId);
      }).map((el) => <String, dynamic>{
        'id': (el['id'] ?? el['@id'] ?? '').toString(),
        'name': (el['nom'] ?? el['name'] ?? el['libelle'] ?? 'Sans nom').toString(),
        'price': (el['prix'] ?? el['price'] ?? el['prixTTC'] ?? 0) as num,
      }).toList();
      return <String, dynamic>{
        'key': catId,
        'label': catLabel,
        'items': items,
      };
    }).toList();

    final totalClients = clientState.clients.length;
    final targetingOptions = <Map<String, dynamic>>[
      {'key': 'top10', 'emoji': '🏆', 'label': 'Top 10 meilleurs clients', 'count': totalClients >= 10 ? 10 : totalClients},
      {'key': 'top50', 'emoji': '⭐', 'label': 'Top 50 meilleurs clients', 'count': totalClients >= 50 ? 50 : totalClients},
      {'key': 'top100', 'emoji': '💎', 'label': 'Top 100 meilleurs clients', 'count': totalClients >= 100 ? 100 : totalClients},
      {'key': 'nouveaux', 'emoji': '👥', 'label': 'Nouveaux clients', 'count': clientState.clients.where((c) { final d = c['createdAt'] ?? c['dateInscription']; if (d == null) return false; final dt = DateTime.tryParse(d.toString()); return dt != null && DateTime.now().difference(dt).inDays <= 30; }).length},
      {'key': 'inactifs7', 'emoji': '💤', 'label': 'Inactifs 7 jours', 'count': clientState.clients.where((c) { final d = c['lastOrderDate'] ?? c['derniereCommande']; if (d == null) return true; final dt = DateTime.tryParse(d.toString()); return dt != null && DateTime.now().difference(dt).inDays >= 7; }).length},
      {'key': 'inactifs30', 'emoji': '💤', 'label': 'Inactifs 30 jours', 'count': clientState.clients.where((c) { final d = c['lastOrderDate'] ?? c['derniereCommande']; if (d == null) return true; final dt = DateTime.tryParse(d.toString()); return dt != null && DateTime.now().difference(dt).inDays >= 30; }).length},
      {'key': 'tous', 'emoji': '✅', 'label': 'Tous les utilisateurs', 'count': totalClients},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),
                  _buildLoyaltySection(),
                  const SizedBox(height: 36),
                  _buildCustomPromosSection(promoState),
                ],
              ),
            ),
          ),
          if (_showModal)
            OfferModal(
              offer: _editingPromo,
              onSave: _handleSavePromo,
              onClose: () => setState(() {
                _showModal = false;
                _editingPromo = null;
              }),
              categoriesData: categoriesData,
              targetingOptions: targetingOptions,
              enabledModes: ref.watch(restaurantProvider).enabledOrderModes,
            ),
          if (_deleteConfirm != null) _buildDeleteConfirmOverlay(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.local_offer, size: 24, color: AppColors.accent),
        const SizedBox(width: 12),
        Text(
          AppTranslations.get('promotions'),
          style: GoogleFonts.nunito(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoyaltySection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildLoyaltyCard()),
              const SizedBox(width: 28),
              Expanded(child: _buildLoyaltyInfo()),
            ],
          );
        }
        return Column(
          children: [
            _buildLoyaltyCard(),
            const SizedBox(height: 20),
            _buildLoyaltyInfo(),
          ],
        );
      },
    );
  }

  Widget _buildLoyaltyCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Programme de fidélité automatique Giveats',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F5FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8DFF5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mon restaurant adhère au programme de fidélité Giveats',
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'En adhérant au programme de fidélité, vous vous engagez pour un minimum de 3 mois d\'adhésion.',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Oui',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _loyaltyEnabled ? AppColors.accent : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _handleToggleLoyalty,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 48,
                        height: 26,
                        decoration: BoxDecoration(
                          color: _loyaltyEnabled ? AppColors.accent : const Color(0xFFCCCCCC),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 300),
                          alignment: _loyaltyEnabled ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.all(3),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 3, offset: const Offset(0, 1)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Non',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: !_loyaltyEnabled ? AppColors.accent : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (_loyaltyDate != null && _loyaltyDate!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'date d\'adhésion : $_loyaltyDate',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.accent,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoyaltyInfo() {
    final promoState = ref.watch(promotionProvider);
    final loyaltyRules = _buildLoyaltyRulesFromApi(promoState.fidelityProgram);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Récompensez automatiquement vos clients les plus fidèles avec des réductions exclusives !',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'À la manière d\'une carte de fidélité papier, le programme de fidélité Giveats permet d\'offrir une réduction à vos clients réguliers :',
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          ...loyaltyRules.map((rule) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary)),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary, height: 1.5),
                      children: [
                        TextSpan(
                          text: rule['discount']!,
                          style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: AppColors.accent, fontSize: 13),
                        ),
                        if (rule['desc']!.isNotEmpty)
                          TextSpan(text: ' ${rule['desc']} '),
                        if (rule['condition']!.isNotEmpty)
                          TextSpan(
                            text: rule['condition']!,
                            style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildCustomPromosSection(PromotionState promoState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Offres promotionnelles personnalisées',
          style: GoogleFonts.nunito(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 20),
        if (promoState.isLoading)
          _buildLoading()
        else if (promoState.promotions.isEmpty)
          _buildEmpty()
        else
          _buildPromosGrid(promoState.promotions),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: () => setState(() {
              _editingPromo = null;
              _showModal = true;
            }),
            icon: const Icon(Icons.add, size: 20),
            label: Text(
              'Ajouter une offre',
              style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              elevation: 4,
              shadowColor: AppColors.primary.withValues(alpha: 0.3),
            ),
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.accent,
              backgroundColor: AppColors.border,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Chargement des offres...',
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
        child: Text(
          'Vous n\'avez créé aucune promo\npour le moment',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFD0C5DD),
            height: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildPromosGrid(List<Map<String, dynamic>> promotions) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900
            ? 3
            : constraints.maxWidth > 560
                ? 2
                : 1;
        const spacing = 20.0;
        final itemWidth = (constraints.maxWidth - spacing * (crossAxisCount - 1)) / crossAxisCount;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: promotions.map((promo) {
            return SizedBox(
              width: itemWidth,
              child: OfferCard(
                offer: _mapPromoForCard(promo),
                onEdit: () => _handleEditPromo(promo),
                onDelete: () => _handleRequestDelete(promo),
                onToggle: () => _handleTogglePromo(promo),
                confirmDelete: _deleteConfirm == promo['id']?.toString(),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDeleteConfirmOverlay() {
    return GestureDetector(
      onTap: () => setState(() => _deleteConfirm = null),
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 60, offset: const Offset(0, 20)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_offer, size: 28, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text(
                    'Supprimer une offre',
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Voulez-vous vraiment supprimer cette offre promotionnelle ? Cette action est irréversible.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _deleteConfirm = null),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF5F5F5),
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        child: Text(AppTranslations.get('cancel')),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: _handleConfirmDelete,
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        child: Text(AppTranslations.get('delete')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
