import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../core/responsive.dart';
import '../../../services/faq_service.dart';
import '../../../services/support_service.dart';
import '../../../widgets/app_feedback.dart';

class _Category {
  final String key;
  final String label;
  const _Category(this.key, this.label);
}

class _FaqItem {
  final int id;
  final String category;
  final String question;
  final String answer;
  const _FaqItem(this.id, this.category, this.question, this.answer);
}

List<_Category> _getCategories() => [
  _Category('all', AppTranslations.get('all_questions')),
  _Category('commandes', AppTranslations.get('faq_orders')),
  _Category('reservations', AppTranslations.get('faq_reservations')),
  _Category('menus', AppTranslations.get('faq_menus')),
  _Category('paiements', AppTranslations.get('faq_payments')),
  _Category('promotions', AppTranslations.get('faq_promotions')),
  _Category('technique', AppTranslations.get('faq_technical')),
];

final List<_FaqItem> _defaultFaqData = [
  const _FaqItem(1, 'commandes', 'Comment gérer une commande groupée avec plusieurs convives, par bon ?',
      'Pour gérer une commande groupée, accédez à la section Commandes et sélectionnez "Nouvelle commande groupée". Vous pourrez ajouter plusieurs convives et attribuer des bons individuels à chacun. Chaque convive peut personnaliser sa commande tout en restant lié à la commande principale.'),
  const _FaqItem(2, 'commandes', 'Quelle est la différence entre commandes Giveats polis et Giveats prix ?',
      'Les commandes Giveats polis correspondent aux commandes passées via le programme de fidélité avec des points accumulés, tandis que les commandes Giveats prix sont des commandes classiques payées au tarif standard. Les deux types de commandes sont gérés de manière similaire dans votre tableau de bord.'),
  const _FaqItem(3, 'commandes', 'Comment fonctionnent les sous-status de commande ?',
      "Les sous-status permettent de suivre précisément l'avancement d'une commande : en attente de validation, en préparation, prête pour service, en livraison, livrée. Vous pouvez configurer des notifications automatiques pour chaque changement de sous-status depuis les paramètres."),
  const _FaqItem(4, 'commandes', 'Comment gérer les remboursements et annulations de commandes ?',
      'Pour rembourser ou annuler une commande, ouvrez la commande concernée et cliquez sur "Actions". Sélectionnez "Rembourser" pour un remboursement partiel ou total, ou "Annuler" pour annuler la commande. Le remboursement sera traité sous 3 à 5 jours ouvrés selon le moyen de paiement utilisé.'),
  const _FaqItem(5, 'reservations', 'Comment fonctionne la passerelle entre commandes et plan de table ?',
      "La passerelle lie automatiquement les commandes aux tables assignées dans votre plan de salle. Lorsqu'un client réserve en ligne, sa commande est associée à la table attribuée. Vous pouvez visualiser les commandes directement depuis le plan de table et inversement."),
  const _FaqItem(6, 'reservations', "Peut-on déplacer une réservation d'une table à une autre ?",
      'Oui, vous pouvez déplacer une réservation en accédant au plan de table, puis en faisant glisser la réservation vers la table souhaitée. Vous pouvez également modifier la table depuis la fiche de réservation en cliquant sur "Modifier la table".'),
  const _FaqItem(7, 'reservations', 'Comment gérer plusieurs créneaux dans mon restaurant (livraison, salle, autre créneau) ?',
      "Rendez-vous dans Restaurant > Horaires pour configurer vos différents créneaux. Vous pouvez définir des plages horaires distinctes pour la salle, la livraison et l'emporter. Chaque créneau peut avoir ses propres horaires d'ouverture et de fermeture par jour de la semaine."),
  const _FaqItem(8, 'menus', 'Comment créer vos offres promotionnelles CRM ?',
      "Accédez à la section Offres promotionnelles et cliquez sur \"Créer une offre\". Définissez le type de promotion (pourcentage, montant fixe, offre spéciale), les conditions d'application, la durée de validité et les produits concernés. Vous pouvez cibler des segments de clients spécifiques."),
  const _FaqItem(9, 'menus', 'Comment ajouter un supplément ou un extra à un plat ?',
      'Dans la section Menus, sélectionnez le plat concerné et cliquez sur "Modifier". Dans l\'onglet "Suppléments", ajoutez vos extras avec leur nom, description et prix. Vous pouvez définir si le supplément est obligatoire ou optionnel, et limiter le nombre de sélections possibles.'),
  const _FaqItem(10, 'menus', 'Comment gérer les catégories et le classement des plats ?',
      "Dans la section Menus, utilisez l'onglet \"Catégories\" pour créer, modifier ou supprimer des catégories. Vous pouvez réorganiser l'ordre des catégories et des plats par glisser-déposer. Les modifications sont reflétées en temps réel sur votre menu en ligne."),
  const _FaqItem(11, 'paiements', 'Les clients sont-ils payés par un programme client ou en propre monnaie, comment ça fonctionne ?',
      'Les paiements peuvent être effectués de deux manières : via le programme de fidélité Giveats (points convertis en réductions) ou en monnaie classique (carte bancaire, espèces, tickets restaurant). Les deux modes peuvent être combinés sur une même commande.'),
  const _FaqItem(12, 'paiements', 'Quels moyens de paiement sont acceptés ?',
      'Nous acceptons les cartes bancaires (Visa, Mastercard, American Express), les espèces, les tickets restaurant (Swile, Sodexo, Edenred, Pass restaurant, Bimpli, Up déjeuner), Apple Pay, Google Pay et les paiements via le programme Giveats.'),
  const _FaqItem(13, 'promotions', 'Comment configurer une promotion limitée dans le temps ?',
      'Dans Offres promotionnelles, créez une nouvelle offre et définissez une date de début et de fin. Vous pouvez également limiter la promotion à certains jours de la semaine ou certaines heures de la journée. La promotion sera automatiquement activée et désactivée selon vos paramètres.'),
  const _FaqItem(14, 'promotions', 'Comment suivre les performances de mes promotions ?',
      "Le tableau de bord des promotions affiche les statistiques clés : nombre d'utilisations, chiffre d'affaires généré, taux de conversion et comparaison avec les périodes sans promotion. Vous pouvez exporter ces données en CSV pour une analyse approfondie."),
  const _FaqItem(15, 'technique', 'Comment fonctionne le système de notifications ?',
      'Le système de notifications vous alerte en temps réel pour les nouvelles commandes, les réservations, les annulations et les messages clients. Vous pouvez configurer les types de notifications (son, push, email) et leur fréquence dans les paramètres de votre compte.'),
  const _FaqItem(16, 'technique', "L'application est-elle compatible tablette, par téléphone ?",
      "Oui, l'application est entièrement responsive et compatible avec tous les appareils : ordinateurs, tablettes et smartphones. L'interface s'adapte automatiquement à la taille de l'écran pour offrir une expérience optimale sur chaque appareil."),
  const _FaqItem(17, 'technique', "Peut configurer l'envoi de reçu/ticket automatique ?",
      "Oui, rendez-vous dans les paramètres de votre restaurant, section \"Commandes\". Activez l'option \"Envoi automatique de reçu\" et configurez le format souhaité (PDF, email). Vous pouvez personnaliser le modèle de reçu avec votre logo et vos informations légales."),
];

class HelpSupportScreen extends ConsumerStatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  ConsumerState<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends ConsumerState<HelpSupportScreen> {
  String _searchQuery = '';
  String _activeCategory = 'all';
  final Set<int> _expandedIds = {};
  final _searchCtrl = TextEditingController();
  final _objetCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  // ignore: unused_field
  final bool _showToast = false;
  bool _isLoadingFaq = true;
  bool _sendingTicket = false;
  String? _selectedTicketCategory;
  List<_FaqItem> _faqItems = [];
  final FaqService _faqService = FaqService();
  final SupportService _supportService = SupportService();

  @override
  void initState() {
    super.initState();
    _loadFaq();
  }

  Future<void> _loadFaq() async {
    try {
      final results = await Future.wait([
        _faqService.fetchFaqRestaurants(),
        _faqService.fetchQuestions(),
      ]);
      
      final allFaqs = [...results[0], ...results[1]];
      
      if (mounted) {
        setState(() {
          if (allFaqs.isNotEmpty) {
            _faqItems = allFaqs.asMap().entries.map((entry) {
              final item = entry.value;
              return _FaqItem(
                int.tryParse((item['id'] ?? item['@id'] ?? '').toString().replaceAll(RegExp(r'.*/'), '')) ?? entry.key + 1,
                (item['categorie'] ?? item['category'] ?? item['type'] ?? 'technique').toString().toLowerCase(),
                (item['question'] ?? item['titre'] ?? item['title'] ?? '').toString(),
                (item['reponse'] ?? item['answer'] ?? item['contenu'] ?? item['content'] ?? '').toString(),
              );
            }).toList();
          } else {
            _faqItems = List.from(_defaultFaqData);
          }
          _isLoadingFaq = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _faqItems = List.from(_defaultFaqData);
          _isLoadingFaq = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _objetCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  List<_FaqItem> get _filteredFaq {
    return _faqItems.where((item) {
      final matchCategory = _activeCategory == 'all' || item.category == _activeCategory;
      if (!matchCategory) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return item.question.toLowerCase().contains(q) || item.answer.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  void _toggleExpand(int id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  Future<void> _handleContactSubmit() async {
    if (_objetCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty || _messageCtrl.text.trim().isEmpty) {
      AppFeedback.warning(context, AppTranslations.get('fill_all_fields'));
      return;
    }
    setState(() => _sendingTicket = true);
    final result = await _supportService.submitTicket(
      objet: _objetCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      message: _messageCtrl.text.trim(),
      category: _selectedTicketCategory,
    );
    if (!mounted) return;
    setState(() => _sendingTicket = false);
    if (result != null) {
      AppFeedback.success(context, AppTranslations.get('ticket_sent_success'));
      _objetCtrl.clear();
      _emailCtrl.clear();
      _messageCtrl.clear();
      setState(() => _selectedTicketCategory = null);
    } else {
      AppFeedback.error(context, AppTranslations.get('ticket_sent_error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final filtered = _filteredFaq;
    final activeCatLabel = _getCategories().firstWhere((c) => c.key == _activeCategory).label;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppTranslations.get('faq_title'), style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(AppTranslations.get('guide'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: GoogleFonts.nunito(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: AppTranslations.get('search_faq'),
                            hintStyle: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary),
                            prefixIcon: const Icon(Icons.search, color: AppColors.textTertiary, size: 20),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: _getCategories().map((cat) {
                      final isActive = _activeCategory == cat.key;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _activeCategory = cat.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? AppColors.primary : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
                            ),
                            child: Text(
                              cat.label,
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                                color: isActive ? Colors.white : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filtered.length} ${AppTranslations.get('results_count')}',
                        style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                      Text(
                        '${AppTranslations.get('category_label')} : $activeCatLabel',
                        style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (_isLoadingFaq)
                  const Expanded(child: Center(child: CircularProgressIndicator(color: AppColors.primary)))
                else
                Expanded(
                  child: isTablet ? _buildTabletLayout(filtered) : _buildPhoneLayout(filtered),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(List<_FaqItem> filtered) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildFaqList(filtered)),
        const SizedBox(width: 16),
        Expanded(flex: 2, child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: _buildContactCard())),
      ],
    );
  }

  Widget _buildPhoneLayout(List<_FaqItem> filtered) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildFaqListContent(filtered),
          const SizedBox(height: 24),
          _buildContactCard(),
        ],
      ),
    );
  }

  Widget _buildFaqList(List<_FaqItem> filtered) {
    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Text(AppTranslations.get('no_result'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary)),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, i) => _buildFaqItem(filtered[i]),
    );
  }

  Widget _buildFaqListContent(List<_FaqItem> filtered) {
    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(40),
        child: Text(AppTranslations.get('no_result'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary)),
      );
    }
    return Column(children: filtered.map((item) => _buildFaqItem(item)).toList());
  }

  Widget _buildFaqItem(_FaqItem item) {
    final isExpanded = _expandedIds.contains(item.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isExpanded ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleExpand(item.id),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.question,
                      style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.textTertiary, size: 22),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                item.answer,
                style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary, height: 1.6),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('contact_support'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(
            AppTranslations.get('support_subtitle'),
            style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 20),
          Text(AppTranslations.get('ticket_category'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedTicketCategory,
                isExpanded: true,
                hint: Text(AppTranslations.get('select_category'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
                style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
                items: [
                  DropdownMenuItem(value: 'commandes', child: Text(AppTranslations.get('faq_orders'))),
                  DropdownMenuItem(value: 'reservations', child: Text(AppTranslations.get('faq_reservations'))),
                  DropdownMenuItem(value: 'menus', child: Text(AppTranslations.get('faq_menus'))),
                  DropdownMenuItem(value: 'paiements', child: Text(AppTranslations.get('faq_payments'))),
                  DropdownMenuItem(value: 'technique', child: Text(AppTranslations.get('faq_technical'))),
                  DropdownMenuItem(value: 'autre', child: Text(AppTranslations.get('other'))),
                ],
                onChanged: (v) => setState(() => _selectedTicketCategory = v),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildFormField(AppTranslations.get('subject'), _objetCtrl, AppTranslations.get('subject_placeholder')),
          const SizedBox(height: 14),
          _buildFormField(AppTranslations.get('email_label'), _emailCtrl, AppTranslations.get('your_email_placeholder'), keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 14),
          Text(AppTranslations.get('message'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          TextField(
            controller: _messageCtrl,
            maxLines: 5,
            style: GoogleFonts.nunito(fontSize: 14),
            decoration: InputDecoration(
              hintText: AppTranslations.get('describe_problem'),
              hintStyle: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sendingTicket ? null : _handleContactSubmit,
              icon: _sendingTicket
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send, size: 16),
              label: Text(
                _sendingTicket ? AppTranslations.get('sending') : AppTranslations.get('send_request'),
                style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController ctrl, String hint, {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          style: GoogleFonts.nunito(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );
  }
}
