import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/constants.dart';
import '../../../config/env.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../core/responsive.dart';
import '../../../models/personnel.dart';
import '../../../models/restaurant.dart';
import '../../../providers/personnel_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../providers/legal_provider.dart';
import '../../../services/api_client.dart';
import 'package:intl/intl.dart';
import '../../../services/demo_mode_service.dart';
import '../../../widgets/app_cached_image.dart';
import '../../../widgets/app_feedback.dart';

List<String> get _kDays => [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday'
    ].map((k) => AppTranslations.get(k)).toList();

const List<Map<String, String>> _kCountryCodes = [
  {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
  {'code': '+32', 'flag': '🇧🇪', 'name': 'Belgique'},
  {'code': '+41', 'flag': '🇨🇭', 'name': 'Suisse'},
  {'code': '+44', 'flag': '🇬🇧', 'name': 'Royaume-Uni'},
  {'code': '+49', 'flag': '🇩🇪', 'name': 'Allemagne'},
  {'code': '+34', 'flag': '🇪🇸', 'name': 'Espagne'},
  {'code': '+39', 'flag': '🇮🇹', 'name': 'Italie'},
  {'code': '+351', 'flag': '🇵🇹', 'name': 'Portugal'},
  {'code': '+352', 'flag': '🇱🇺', 'name': 'Luxembourg'},
  {'code': '+377', 'flag': '🇲🇨', 'name': 'Monaco'},
  {'code': '+1', 'flag': '🇺🇸', 'name': 'États-Unis'},
  {'code': '+212', 'flag': '🇲🇦', 'name': 'Maroc'},
  {'code': '+216', 'flag': '🇹🇳', 'name': 'Tunisie'},
  {'code': '+213', 'flag': '🇩🇿', 'name': 'Algérie'},
];

const List<Map<String, String>> _kTicketRestaurants = [
  {'key': 'swile', 'label': 'Swile'},
  {'key': 'edenred', 'label': 'Edenred (Ticket Restaurant)'},
  {'key': 'resto_flash', 'label': 'Resto Flash'},
  {'key': 'up_dejeuner', 'label': 'Up Déjeuner'},
  {'key': 'sodexo', 'label': 'Pluxee (ex-Sodexo)'},
  {'key': 'ancv', 'label': 'ANCV - Chèque vacances'},
  {'key': 'conecs', 'label': 'Conecs'},
  {'key': 'apetiz', 'label': 'Apetiz'},
];

class RestaurantScreen extends ConsumerStatefulWidget {
  const RestaurantScreen({super.key});

  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<String> get _tabs => [
        AppTranslations.get('establishment'),
        AppTranslations.get('schedules'),
        AppTranslations.get('orders'),
        AppTranslations.get('practical_info'),
        AppTranslations.get('team'),
        AppTranslations.get('client_feedback'),
        AppTranslations.get('payment_tab'),
        AppTranslations.get('invoice_subscription'),
      ];

  final _nomController = TextEditingController();
  final _adresseController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _telephoneReservationController = TextEditingController();
  final _emailController = TextEditingController();
  final _siretController = TextEditingController();
  final _ibanController = TextEditingController();
  final _bicController = TextEditingController();
  final _titulaireController = TextEditingController();
  final _adressePaiementController = TextEditingController();
  final _paysController = TextEditingController(text: 'France');
  final _tvaController = TextEditingController();
  final _precisionsController = TextEditingController();
  final _histoireController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String _phoneCountryCode = '+33';
  String _reservationPhoneCountryCode = '+33';

  final ImagePicker _imagePicker = ImagePicker();
  // ignore: unused_field
  String? _coverImagePath;
  // ignore: unused_field
  String? _logoImagePath;
  final List<String?> _dishPhotos = List.filled(4, null);
  final List<String?> _interiorPhotos = List.filled(12, null);

  int _selectedDay = 0;
  String _dishMediaTab = 'photos';
  String _interiorMediaTab = 'photos';
  String _reviewFilter = 'recent';
  int? _replyingTo;
  final Map<int, String> _replyDrafts = {};

  bool _saved = false;
  String _factureSubTab = 'abonnement';
  bool _sepaAuthorized = false;
  bool _showSubscribeOptions = false;

  bool _reservationEnabled = true;
  bool _emporterEnabled = true;
  bool _livraisonEnabled = false;
  final List<String> _selectedTickets = [];
  final List<String> _selectedTags = [];
  String _selectedCategorie = '';
  bool _toilettes = false;
  bool _terrasse = false;
  bool _handicape = false;

  String _abonnementType = 'annuel';
  bool _tabletteOption = true;
  int _tabletteQty = 1;
  bool _subscriptionActive = false;
  bool _cancellationScheduled = false;
  double _annualPrice = 0;
  double _monthlyPrice = 0;
  bool _subscriptionDataLoaded = false;
  int _maxTabletteQty = 3;
  double _tablettePrice = 0;
  DateTime? _subscriptionStartDate;
  DateTime? _subscriptionEndDate;
  bool _subscriptionLoading = false;
  bool _subscriptionSaved = false;
  bool _mandatSigne = false;
  bool _sepaSaved = false;
  bool _editingSepa = false;
  bool _sepaLoading = false;
  Map<String, dynamic>? _sepaMandate;

  DateTime _calendarDate = DateTime.now();
  final List<String> _closedDays = [];

  late List<Map<String, dynamic>> _horaires;

  String _facturationPrenom = '';
  String _facturationEntreprise = '';
  String _facturationAdresse = '';
  bool _facturationHasTVA = false;
  String _facturationTVA = '';
  bool _facturationAutreEmail = false;
  String _facturationAutreEmailAddress = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _horaires = _kDays.map((day) {
      return <String, dynamic>{
        'jour': day,
        'enabled': day != 'Dimanche',
        'reservation': <String, dynamic>{
          'petitDejeuner': <String, dynamic>{
            'enabled': true,
            'debut': '07:00',
            'fin': '10:00'
          },
          'dejeuner': <String, dynamic>{
            'enabled': true,
            'debut': '12:00',
            'fin': '14:30'
          },
          'diner': <String, dynamic>{
            'enabled': true,
            'debut': '19:00',
            'fin': '22:30'
          },
        },
        'emporterLivraison': <String, dynamic>{
          'petitDejeuner': <String, dynamic>{
            'enabled': false,
            'debut': '07:00',
            'fin': '10:00'
          },
          'dejeuner': <String, dynamic>{
            'enabled': true,
            'debut': '11:30',
            'fin': '14:30'
          },
          'diner': <String, dynamic>{
            'enabled': true,
            'debut': '18:30',
            'fin': '22:00'
          },
        },
      };
    }).toList();
    Future.microtask(() async {
      final notifier = ref.read(restaurantProvider.notifier);
      await notifier.loadRestaurant();
      notifier.loadEstablishment();
      notifier.loadRestaurantTypes();
      notifier.loadRestaurantTags();
    });
  }

  final Set<int> _loadedTabs = {0};

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    final index = _tabController.index;
    if (_loadedTabs.contains(index)) return;
    _loadedTabs.add(index);
    final notifier = ref.read(restaurantProvider.notifier);
    switch (index) {
      case 0:
        notifier.loadEstablishment();
        notifier.loadRestaurantTypes();
        notifier.loadRestaurantTags();
        break;
      case 1:
        notifier.loadTimetable();
        break;
      case 2:
        notifier.loadOrderSettings().then((_) {
          final os = ref.read(restaurantProvider).orderSettings;
          if (os != null) _populateOrderSettings(os);
        });
        break;
      case 3:
        notifier.loadInformations();
        break;
      case 4:
        notifier.loadTeamSettings();
        ref.read(personnelProvider.notifier).loadAll();
        break;
      case 5:
        notifier.loadFeedbackSettings();
        break;
      case 6:
        notifier.loadPaymentSettings();
        break;
      case 7:
        notifier.loadInvoiceSettings().then((_) {
          final inv = ref.read(restaurantProvider).invoiceSettings;
          if (inv != null) _populateSubscriptionData(inv);
        });
        notifier.loadPaymentSettings().then((_) {
          final pay = ref.read(restaurantProvider).paymentSettings;
          if (pay != null) _populatePaymentFields(pay);
        });
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nomController.dispose();
    _adresseController.dispose();
    _telephoneController.dispose();
    _telephoneReservationController.dispose();
    _emailController.dispose();
    _siretController.dispose();
    _ibanController.dispose();
    _bicController.dispose();
    _titulaireController.dispose();
    _adressePaiementController.dispose();
    _paysController.dispose();
    _tvaController.dispose();
    _precisionsController.dispose();
    _histoireController.dispose();
    super.dispose();
  }

  void _populateOrderSettings(Map<String, dynamic> data) {
    setState(() {
      _reservationEnabled =
          data['reservationEnabled'] == true || data['reservation'] == true;
      _emporterEnabled = data['emporterEnabled'] == true ||
          data['aEmporter'] == true ||
          data['emporter'] == true;
      _livraisonEnabled =
          data['livraisonEnabled'] == true || data['livraison'] == true;
      final tickets = data['ticketRestaurant'] ??
          data['ticketsRestaurant'] ??
          data['tickets'];
      if (tickets is List) {
        _selectedTickets.clear();
        for (final t in tickets) {
          _selectedTickets.add(t.toString());
        }
      }
    });
  }

  void _populateEstablishmentFields(
      Map<String, dynamic>? establishment, Restaurant? restaurant) {
    final est = establishment;
    final r = restaurant;
    if (est == null && r == null) return;
    if (_nomController.text.isEmpty) {
      _nomController.text =
          est?['nomRestaurant'] ?? est?['nom'] ?? est?['name'] ?? r?.nom ?? '';
    }
    if (_adresseController.text.isEmpty) {
      _adresseController.text = est?['adressePostale'] ??
          est?['adresse'] ??
          est?['address'] ??
          r?.adresse ??
          '';
    }
    if (_telephoneController.text.isEmpty) {
      final phone = est?['numeroTelephoneRestaurant'] ??
          est?['telephone'] ??
          est?['phone'] ??
          r?.telephone ??
          '';
      _telephoneController.text =
          phone.toString().replaceFirst(RegExp(r'^\+\d{1,3}'), '');
      final match = RegExp(r'^(\+\d{1,3})').firstMatch(phone.toString());
      if (match != null) _phoneCountryCode = match.group(1)!;
    }
    if (_telephoneReservationController.text.isEmpty) {
      final rPhone = est?['numeroTelephoneReservation'] ??
          est?['telephoneReservation'] ??
          r?.telephoneReservation ??
          '';
      _telephoneReservationController.text =
          rPhone.toString().replaceFirst(RegExp(r'^\+\d{1,3}'), '');
      final match = RegExp(r'^(\+\d{1,3})').firstMatch(rPhone.toString());
      if (match != null) _reservationPhoneCountryCode = match.group(1)!;
    }
    if (_emailController.text.isEmpty) {
      _emailController.text =
          est?['emailRestaurant'] ?? est?['email'] ?? r?.email ?? '';
    }
    if (_siretController.text.isEmpty) {
      _siretController.text =
          est?['numeroSiret'] ?? est?['siret'] ?? r?.siret ?? '';
    }
    if (r != null && _selectedTags.isEmpty && r.tags.isNotEmpty) {
      _selectedTags.addAll(r.tags);
    }
    if (r != null &&
        _selectedCategorie.isEmpty &&
        r.typeCuisine != null &&
        r.typeCuisine!.isNotEmpty) {
      _selectedCategorie = r.typeCuisine!;
    }
    if (r != null &&
        _precisionsController.text.isEmpty &&
        r.precisions != null) {
      _precisionsController.text = r.precisions!;
    }
    if (r != null && _histoireController.text.isEmpty && r.histoire != null) {
      _histoireController.text = r.histoire!;
    }
    if (r != null && r.detailsRestaurant.isNotEmpty) {
      for (final d in r.detailsRestaurant) {
        final dl = d.toLowerCase();
        if (dl.contains('toilette')) _toilettes = true;
        if (dl.contains('terrasse')) _terrasse = true;
        if (dl.contains('handicap') || dl.contains('pmr')) _handicape = true;
      }
    }
    if (DemoModeService().isDemoMode && r != null) {
      if (r.photoUrl != null && r.photoUrl!.isNotEmpty) {
        _coverImagePath = r.photoUrl;
      }
      if (r.logoUrl != null && r.logoUrl!.isNotEmpty) {
        _logoImagePath = r.logoUrl;
      }
      for (var i = 0; i < r.photosPlats.length && i < _dishPhotos.length; i++) {
        _dishPhotos[i] = r.photosPlats[i];
      }
      for (var i = 0; i < r.photos.length && i < _interiorPhotos.length; i++) {
        _interiorPhotos[i] = r.photos[i];
      }
    }
  }

  void _populatePaymentFields(Map<String, dynamic>? payment) {
    if (payment == null) return;
    if (_ibanController.text.isEmpty)
      _ibanController.text = payment['iban'] ?? '';
    if (_bicController.text.isEmpty) _bicController.text = payment['bic'] ?? '';
    if (_titulaireController.text.isEmpty)
      _titulaireController.text =
          payment['titulaire'] ?? payment['accountHolder'] ?? '';
    if (_adressePaiementController.text.isEmpty)
      _adressePaiementController.text =
          payment['adresse'] ?? payment['address'] ?? '';
    if (payment['pays'] != null && payment['pays'].toString().isNotEmpty) {
      _paysController.text = payment['pays'];
    }
    if (payment['sepaMandate'] == true ||
        (payment['iban'] != null && payment['iban'].toString().isNotEmpty)) {
      _mandatSigne = true;
      _sepaSaved = true;
    }
  }

  void _populateSubscriptionData(Map<String, dynamic> data) {
    setState(() {
      _subscriptionActive = data['abonnementActif'] == true ||
          data['subscriptionActive'] == true ||
          data['isActive'] == true;

      final annualRaw =
          data['prixAnnuel'] ?? data['annualPrice'] ?? data['montantAnnuel'];
      if (annualRaw != null)
        _annualPrice = double.tryParse(annualRaw.toString()) ?? 0;

      final monthlyRaw =
          data['prixMensuel'] ?? data['monthlyPrice'] ?? data['montantMensuel'];
      if (monthlyRaw != null)
        _monthlyPrice = double.tryParse(monthlyRaw.toString()) ?? 0;

      final startRaw = data['dateDebut'] ??
          data['startDate'] ??
          data['subscriptionStartDate'];
      if (startRaw != null)
        _subscriptionStartDate = DateTime.tryParse(startRaw.toString());

      final endRaw =
          data['dateFin'] ?? data['endDate'] ?? data['subscriptionEndDate'];
      if (endRaw != null)
        _subscriptionEndDate = DateTime.tryParse(endRaw.toString());

      final maxTab = data['maxTablettes'] ?? data['tabletteQuantity'];
      if (maxTab != null)
        _maxTabletteQty = int.tryParse(maxTab.toString()) ?? 3;

      final tabPrice = data['prixTablette'] ?? data['tablettePrice'];
      if (tabPrice != null)
        _tablettePrice = double.tryParse(tabPrice.toString()) ?? 0;

      _cancellationScheduled = data['resiliationProgrammee'] == true ||
          data['cancellationScheduled'] == true;
      _subscriptionDataLoaded = true;

      if (_subscriptionActive) {
        _showSubscribeOptions = true;
        _subscriptionSaved = true;
      }
    });
  }

  String _formatPrice(double price) {
    if (price == 0 && _subscriptionDataLoaded)
      return AppTranslations.get('free_subscription');
    if (price == 0 && !_subscriptionDataLoaded) return '—';
    final formatted = price.toStringAsFixed(2).replaceAll('.', ',');
    final parts = formatted.split(',');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? parts[1] : '00';
    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(intPart[i]);
    }
    return '$buffer,$decPart€ HT';
  }

  void _showCancellationDialog() {
    final endDateStr = _subscriptionEndDate != null
        ? DateFormat('dd/MM/yyyy').format(_subscriptionEndDate!)
        : '—';
    final dataAccessDate = _subscriptionEndDate != null
        ? DateFormat('dd/MM/yyyy')
            .format(_subscriptionEndDate!.add(const Duration(days: 180)))
        : '—';
    final warningText = AppTranslations.get('cancellation_warning')
        .replaceAll('{date}', endDateStr);
    final dataAccessText = AppTranslations.get('data_access_after_end')
        .replaceAll('{dataDate}', dataAccessDate);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      size: 32, color: AppColors.accent),
                ),
                const SizedBox(height: 20),
                Text(AppTranslations.get('confirm_cancellation'),
                    style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 18, color: AppColors.warning),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(warningText,
                              style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  height: 1.6,
                                  color: AppColors.textPrimary))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.storage_outlined,
                          size: 18, color: AppColors.info),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(dataAccessText,
                              style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  height: 1.6,
                                  color: AppColors.textPrimary))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(90)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14)),
                        child: Text(AppTranslations.get('cancel'),
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() => _cancellationScheduled = true);
                          ref
                              .read(restaurantProvider.notifier)
                              .updateInvoiceSettings({
                            'resiliationProgrammee': true,
                            'cancellationScheduled': true,
                          });
                          AppFeedback.show(
                            context,
                            message: AppTranslations.get(
                                    'cancellation_effective_msg')
                                .replaceAll('{date}', endDateStr),
                            type: FeedbackType.info,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(90)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14)),
                        child: Text(AppTranslations.get('confirm_cancellation'),
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLegalModal(BuildContext context, String type) {
    final legalNotifier = ref.read(legalProvider.notifier);
    if (type == 'cgv') {
      legalNotifier.loadCgv();
    } else {
      legalNotifier.loadPolitiqueConfidentialite();
    }
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 500),
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(legalProvider);
              final content =
                  type == 'cgv' ? state.cgv : state.politiqueConfidentialite;
              final title = type == 'cgv'
                  ? AppTranslations.get('cgv_title')
                  : AppTranslations.get('privacy_title');
              final fallback = type == 'cgv'
                  ? AppTranslations.get('cgv_content')
                  : AppTranslations.get('privacy_content');
              final displayContent =
                  (content != null && content.isNotEmpty) ? content : fallback;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(title,
                                style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700))),
                        IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close)),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: state.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Text(displayContent,
                                style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    height: 1.6,
                                    color: AppColors.textSecondary)),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleSave() async {
    final notifier = ref.read(restaurantProvider.notifier);
    bool success = false;

    switch (_tabController.index) {
      case 0:
        if (!(_formKey.currentState?.validate() ?? false)) return;
        final restaurantData = ref.read(restaurantProvider);
        final allTypes = restaurantData.restaurantTypes;
        final selectedTagIds = <String>[];
        if (_selectedCategorie.isNotEmpty) {
          final matchType = allTypes.firstWhere(
            (t) => _extractTypeName(t) == _selectedCategorie,
            orElse: () => <String, dynamic>{},
          );
          final typeTags = matchType['tags'];
          if (typeTags is List) {
            for (final tagName in _selectedTags) {
              final match = typeTags.firstWhere(
                (t) =>
                    t is Map<String, dynamic> && _extractTagName(t) == tagName,
                orElse: () => <String, dynamic>{},
              );
              if (match is Map<String, dynamic>) {
                final tagId =
                    match['@id']?.toString() ?? match['id']?.toString();
                if (tagId != null) selectedTagIds.add(tagId);
              }
            }
          }
        }
        String? selectedTypeId;
        if (_selectedCategorie.isNotEmpty) {
          final match = allTypes.firstWhere(
            (t) => _extractTypeName(t) == _selectedCategorie,
            orElse: () => <String, dynamic>{},
          );
          selectedTypeId = match['@id']?.toString() ?? match['id']?.toString();
        }
        final saveData = <String, dynamic>{
          'nomRestaurant': _nomController.text,
          'adressePostale': _adresseController.text,
          'numeroTelephoneRestaurant':
              '$_phoneCountryCode${_telephoneController.text}',
          'numeroTelephoneReservation':
              '$_reservationPhoneCountryCode${_telephoneReservationController.text}',
          'emailRestaurant': _emailController.text,
          'numeroSiret': _siretController.text,
          'precisionsAjouter': _precisionsController.text,
          'histoireRestaurant': _histoireController.text,
        };
        if (selectedTagIds.isNotEmpty) saveData['tags'] = selectedTagIds;
        if (selectedTypeId != null) saveData['type'] = selectedTypeId;
        final detailsList = <String>[];
        if (_toilettes) detailsList.add(AppTranslations.get('toilets'));
        if (_terrasse) detailsList.add(AppTranslations.get('terrace'));
        if (_handicape) detailsList.add(AppTranslations.get('handicap_access'));
        if (detailsList.isNotEmpty) saveData['detailsRestaurant'] = detailsList;
        success = await notifier.updateEstablishment(saveData);
        break;
      case 1:
        success = await notifier.updateTimetable({
          'horaires': _horaires,
          'closedDays': _closedDays,
        });
        break;
      case 2:
        success = await notifier.updateOrderSettings({
          'reservationEnabled': _reservationEnabled,
          'emporterEnabled': _emporterEnabled,
          'livraisonEnabled': _livraisonEnabled,
          'ticketsRestaurant': _selectedTickets,
        });
        break;
      case 3:
        success = await notifier.updateInformations({
          'precisions': _precisionsController.text,
          'histoire': _histoireController.text,
          'toilettes': _toilettes,
          'terrasse': _terrasse,
          'handicape': _handicape,
        });
        break;
      case 5:
        success = await notifier.updateFeedbackSettings({});
        break;
      case 6:
        success = await notifier.updatePaymentSettings({
          'iban': _ibanController.text,
          'bic': _bicController.text,
          'titulaire': _titulaireController.text,
          'adresse': _adressePaiementController.text,
          'pays': _paysController.text,
          'ticketsRestaurant': _selectedTickets,
          'mandatSigne': _mandatSigne,
          'abonnementType': _abonnementType,
          'sepaMandate': _sepaAuthorized,
        });
        break;
      case 7:
        success = await notifier.updateInvoiceSettings({
          'facturationPrenom': _facturationPrenom,
          'facturationEntreprise': _facturationEntreprise,
          'facturationAdresse': _facturationAdresse,
          'facturationHasTVA': _facturationHasTVA,
          'facturationTVA': _facturationTVA,
          'facturationAutreEmail': _facturationAutreEmail,
          'facturationAutreEmailAddress': _facturationAutreEmailAddress,
          'abonnementType': _abonnementType,
          'tabletteOption': _tabletteOption,
          'tabletteQty': _tabletteQty,
        });
        break;
      default:
        success = true;
    }

    if (!mounted) return;
    setState(() => _saved = success);
    if (success) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _saved = false);
      });
    }
  }

  void _showTimePickerDialog(int dayIndex, String serviceType, String mealKey,
      String field, String currentValue) {
    final parts = currentValue.split(':');
    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Container(
                padding: const EdgeInsets.all(24),
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppTranslations.get('choose_time'),
                        style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 20),
                    Text(AppTranslations.get('time'),
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(24, (h) {
                        final isSelected = hour == h;
                        return GestureDetector(
                          onTap: () => setDialogState(() => hour = h),
                          child: Container(
                            width: 42,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              h.toString().padLeft(2, '0'),
                              style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Text(AppTranslations.get('minutes'),
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [0, 15, 30, 45].map((m) {
                        final isSelected = minute == m;
                        return GestureDetector(
                          onTap: () => setDialogState(() => minute = m),
                          child: Container(
                            width: 56,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              m.toString().padLeft(2, '0'),
                              style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 24),
                      decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
                        style: GoogleFonts.nunito(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(90))),
                        onPressed: () {
                          final timeStr =
                              '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
                          setState(() {
                            final day =
                                Map<String, dynamic>.from(_horaires[dayIndex]);
                            final service = Map<String, dynamic>.from(
                                day[serviceType] as Map);
                            final meal = Map<String, dynamic>.from(
                                service[mealKey] as Map);
                            meal[field] = timeStr;
                            service[mealKey] = meal;
                            day[serviceType] = service;
                            _horaires[dayIndex] = day;
                          });
                          Navigator.of(ctx).pop();
                        },
                        child: Text(AppTranslations.get('validate'),
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurantState = ref.watch(restaurantProvider);

    _populateEstablishmentFields(
        restaurantState.establishment, restaurantState.restaurant);
    _populatePaymentFields(restaurantState.paymentSettings);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    labelColor: AppColors.accent,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicatorColor: AppColors.accent,
                    indicatorWeight: 3,
                    tabAlignment: TabAlignment.start,
                    labelStyle: GoogleFonts.nunito(
                        fontWeight: FontWeight.w600, fontSize: 14),
                    unselectedLabelStyle: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, fontSize: 14),
                    tabs: _tabs.asMap().entries.map((e) {
                      final i = e.key;
                      final t = e.value;
                      if (i == 5) {
                        final pendingFb =
                            restaurantState.commentaires.where((r) {
                          final resp =
                              (r['reponse'] ?? r['response'] ?? '').toString();
                          return resp.isEmpty;
                        }).length;
                        return Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(t),
                              if (pendingFb > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.error,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$pendingFb',
                                    style: GoogleFonts.nunito(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }
                      return Tab(text: t);
                    }).toList(),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                if (restaurantState.isLoading)
                  const Expanded(
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary)))
                else if (restaurantState.error != null)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: AppColors.error),
                          const SizedBox(height: 16),
                          Text(
                              '${AppTranslations.get('error_label')}: ${restaurantState.error}',
                              style: GoogleFonts.nunito(
                                  fontSize: 14, color: AppColors.textPrimary),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(restaurantProvider.notifier)
                                .loadAllSettings(),
                            child: Text(AppTranslations.get('retry')),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildEtablissement(restaurantState),
                        _buildHoraires(restaurantState),
                        _buildCommandes(restaurantState),
                        _buildInfosPratiques(restaurantState),
                        _buildEquipe(restaurantState),
                        _buildFeedback(restaurantState),
                        _buildPaiement(restaurantState),
                        _buildFacture(restaurantState),
                      ],
                    ),
                  ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: AppColors.border))),
                  child: Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 48, vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(90)),
                        elevation: 4,
                      ),
                      onPressed: _handleSave,
                      child: Text(AppTranslations.get('save_changes'),
                          style: GoogleFonts.nunito(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
            if (_saved)
              Positioned(
                top: 20,
                right: 20,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(40),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFFAF3B), Color(0xFFFF9239)]),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check, color: Colors.white, size: 16),
                        const SizedBox(width: 10),
                        Text(AppTranslations.get('your_changes_saved'),
                            style: GoogleFonts.nunito(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => setState(() => _saved = false),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Text(text,
            style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
      );

  Widget _sectionTitleSm(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Text(text,
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
      );

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
      );

  Widget _fieldLabelRequired(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: RichText(
          text: TextSpan(
            text: text,
            style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary),
            children: const [
              TextSpan(
                  text: ' *',
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

  Widget _fieldDesc(String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text,
            style: GoogleFonts.nunito(
                fontSize: 12, color: AppColors.textTertiary)),
      );

  InputDecoration _pillInput({String? hint, String? label}) => InputDecoration(
        hintText: hint,
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(90),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(90),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(90),
            borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(90),
            borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(90),
            borderSide: const BorderSide(color: Colors.red, width: 2)),
        errorStyle: GoogleFonts.nunito(fontSize: 11, color: Colors.red),
        hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
        labelStyle: GoogleFonts.nunito(color: AppColors.textSecondary),
      );

  Widget _purpleCheckbox(bool checked, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: checked ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: checked ? AppColors.primary : AppColors.border, width: 2),
        ),
        child: checked
            ? const Icon(Icons.check, color: Colors.white, size: 14)
            : null,
      ),
    );
  }

  Widget _buildEtablissement(RestaurantState restaurantState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Form(
        key: _formKey,
        child: Responsive.isTablet(context)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildEtablissementLeft()),
                  const SizedBox(width: 32),
                  Expanded(child: _buildEtablissementRight()),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildEtablissementLeft(),
                  const SizedBox(height: 24),
                  _buildEtablissementRight(),
                ],
              ),
      ),
    );
  }

  Widget _buildCountryCodePicker(
      String currentCode, ValueChanged<String> onChanged) {
    final current = _kCountryCodes.firstWhere((c) => c['code'] == currentCode,
        orElse: () => _kCountryCodes.first);
    return PopupMenuButton<String>(
      onSelected: onChanged,
      itemBuilder: (context) => _kCountryCodes
          .map((country) => PopupMenuItem<String>(
                value: country['code']!,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(country['flag']!,
                        style: GoogleFonts.nunito(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(country['code']!,
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const SizedBox(width: 8),
                    Text(country['name']!,
                        style: GoogleFonts.nunito(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(90),
            border: Border.all(color: AppColors.border)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current['flag']!, style: GoogleFonts.nunito(fontSize: 16)),
            const SizedBox(width: 6),
            Text(current['code']!,
                style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down,
                size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildEtablissementLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabelRequired(AppTranslations.get('restaurant_name')),
        TextFormField(
          controller: _nomController,
          decoration: _pillInput(hint: AppTranslations.get('restaurant_name')),
          style: GoogleFonts.nunito(),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? AppTranslations.get('restaurant_name_required')
              : null,
        ),
        const SizedBox(height: 20),
        _fieldLabelRequired(AppTranslations.get('address_label')),
        TextFormField(
          controller: _adresseController,
          decoration: _pillInput(hint: AppTranslations.get('full_address')),
          style: GoogleFonts.nunito(),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? AppTranslations.get('address_required')
              : null,
        ),
        const SizedBox(height: 20),
        _fieldLabelRequired(AppTranslations.get('your_phone')),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCountryCodePicker(_phoneCountryCode,
                (code) => setState(() => _phoneCountryCode = code)),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _telephoneController,
                decoration: _pillInput(hint: '+33 6 00 00 00 00'),
                style: GoogleFonts.nunito(),
                keyboardType: TextInputType.phone,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? AppTranslations.get('phone_required')
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _fieldLabel(AppTranslations.get('reservation_phone')),
        Row(
          children: [
            _buildCountryCodePicker(_reservationPhoneCountryCode,
                (code) => setState(() => _reservationPhoneCountryCode = code)),
            const SizedBox(width: 8),
            Expanded(
                child: TextFormField(
                    controller: _telephoneReservationController,
                    decoration: _pillInput(hint: '+33 1 00 00 00 00'),
                    style: GoogleFonts.nunito(),
                    keyboardType: TextInputType.phone)),
          ],
        ),
        const SizedBox(height: 20),
        _fieldLabelRequired(AppTranslations.get('your_email')),
        TextFormField(
          controller: _emailController,
          decoration: _pillInput(hint: 'email@restaurant.fr'),
          style: GoogleFonts.nunito(),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.trim().isEmpty)
              return AppTranslations.get('email_required');
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim()))
              return AppTranslations.get('invalid_email_format');
            return null;
          },
        ),
        const SizedBox(height: 20),
        _fieldLabelRequired(AppTranslations.get('siret_number')),
        TextFormField(
          controller: _siretController,
          decoration: _pillInput(hint: '123 456 789 00012'),
          style: GoogleFonts.nunito(),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? AppTranslations.get('siret_required')
              : null,
        ),
      ],
    );
  }

  Widget _buildEtablissementRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTranslations.get('restaurant_main_photo'),
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Text(AppTranslations.get('choose_photo_page'),
            style: GoogleFonts.nunito(
                fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        _buildCoverUploadArea(),
        const SizedBox(height: 28),
        Text(AppTranslations.get('featured_dishes'),
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Text(
          'Choisissez 4 ${_dishMediaTab == 'photos' ? 'photos de plats' : 'vidéos de plats'} qui seront mis en avant sur votre page restaurant',
          style:
              GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        _buildMediaToggle(
            _dishMediaTab, (v) => setState(() => _dishMediaTab = v),
            showVideoLabel: AppTranslations.get('videos_10s')),
        const SizedBox(height: 12),
        _buildDishGrid(4, _dishMediaTab == 'photos'),
        const SizedBox(height: 28),
        Text(AppTranslations.get('restaurant_logos'),
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        _buildLogoUploadArea(),
        const SizedBox(height: 28),
        Text(
          '12 ${_interiorMediaTab == 'photos' ? 'Photos' : 'Vidéos'} de l\'intérieur de votre restaurant',
          style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          'Choisissez 12 ${_interiorMediaTab == 'photos' ? 'photos' : 'vidéos'} de l\'intérieur de votre restaurant',
          style:
              GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        _buildMediaToggle(
            _interiorMediaTab, (v) => setState(() => _interiorMediaTab = v)),
        const SizedBox(height: 12),
        _buildInteriorGrid(12, _interiorMediaTab == 'photos'),
      ],
    );
  }

  Future<void> _pickAndUploadImage(
      {required String purpose, int? index}) async {
    final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery, maxWidth: 1920, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      switch (purpose) {
        case 'cover':
          _coverImagePath = picked.path;
          break;
        case 'logo':
          _logoImagePath = picked.path;
          break;
        case 'dish':
          if (index != null && index < _dishPhotos.length)
            _dishPhotos[index] = picked.path;
          break;
        case 'interior':
          if (index != null && index < _interiorPhotos.length)
            _interiorPhotos[index] = picked.path;
          break;
      }
    });
    try {
      final api = ApiClient();
      final restId = api.restaurantId;
      if (restId == null || restId.isEmpty) {
        if (mounted) {
          AppFeedback.error(
              context, AppTranslations.get('upload_error_no_restaurant'));
        }
        return;
      }
      final endpoint = purpose == 'cover'
          ? '/restaurants/$restId/cover'
          : purpose == 'logo'
              ? '/restaurants/$restId/logo'
              : '/restaurants/$restId/media';
      await api
          .uploadFile(endpoint, picked.path, fieldName: 'file', extraFields: {
        'type': purpose,
        if (index != null) 'position': index.toString(),
      });
    } catch (e) {
      if (mounted) {
        AppFeedback.error(
            context, '${AppTranslations.get('upload_error_prefix')} : $e');
      }
    }
  }

  ImageProvider? _resolveImageProvider(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return NetworkImage(path);
    return FileImage(File(path));
  }

  Widget _buildCoverUploadArea() {
    final coverImage = _resolveImageProvider(_coverImagePath);
    return GestureDetector(
      onTap: () => _pickAndUploadImage(purpose: 'cover'),
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
          image: coverImage != null
              ? DecorationImage(image: coverImage, fit: BoxFit.cover)
              : null,
        ),
        child: Stack(
          children: [
            if (coverImage == null)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.camera_alt_outlined,
                        size: 32, color: AppColors.textTertiary),
                    const SizedBox(height: 8),
                    Text(AppTranslations.get('click_add_photo'),
                        style: GoogleFonts.nunito(
                            fontSize: 13, color: AppColors.textTertiary)),
                  ],
                ),
              ),
            Positioned(
              bottom: 12,
              left: 12,
              child: _logoImagePath != null && _logoImagePath!.isNotEmpty
                  ? Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        image: DecorationImage(
                            image: _resolveImageProvider(_logoImagePath)!,
                            fit: BoxFit.cover),
                      ),
                    )
                  : Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Center(
                          child: Text('R',
                              style: GoogleFonts.nunito(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700))),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoUploadArea() {
    return GestureDetector(
      onTap: () => _pickAndUploadImage(purpose: 'logo'),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          image: _resolveImageProvider(_logoImagePath) != null
              ? DecorationImage(
                  image: _resolveImageProvider(_logoImagePath)!,
                  fit: BoxFit.cover)
              : null,
        ),
        child: _resolveImageProvider(_logoImagePath) == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.upload_outlined,
                      size: 24, color: AppColors.textTertiary),
                  const SizedBox(height: 4),
                  Text(AppTranslations.get('upload_logo'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                          fontSize: 10, color: AppColors.textTertiary)),
                ],
              )
            : null,
      ),
    );
  }

  Widget _buildMediaToggle(String current, ValueChanged<String> onChanged,
      {String showVideoLabel = 'Vidéos'}) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(90)),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _mediaToggleBtn(AppTranslations.get('photos'), current == 'photos',
              () => onChanged('photos')),
          _mediaToggleBtn(
              showVideoLabel, current == 'videos', () => onChanged('videos')),
        ],
      ),
    );
  }

  Widget _mediaToggleBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(90),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4)
                ]
              : null,
        ),
        child: Text(label,
            style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.primary : AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildDishGrid(int count, bool isPhoto) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: count,
      itemBuilder: (context, i) {
        final img = _resolveImageProvider(_dishPhotos[i]);
        return GestureDetector(
          onTap: isPhoto
              ? () => _pickAndUploadImage(purpose: 'dish', index: i)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              image: img != null
                  ? DecorationImage(image: img, fit: BoxFit.cover)
                  : null,
            ),
            child: img == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                          isPhoto
                              ? Icons.camera_alt_outlined
                              : Icons.videocam_outlined,
                          size: 28,
                          color: AppColors.textTertiary),
                      const SizedBox(height: 4),
                      Text(
                          isPhoto
                              ? AppTranslations.get('photo_dish')
                              : AppTranslations.get('video_dish'),
                          style: GoogleFonts.nunito(
                              fontSize: 10, color: AppColors.textTertiary)),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildInteriorGrid(int count, bool isPhoto) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Responsive.isTablet(context) ? 4 : 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10),
      itemCount: count,
      itemBuilder: (context, i) {
        final img = (i < _interiorPhotos.length)
            ? _resolveImageProvider(_interiorPhotos[i])
            : null;
        return GestureDetector(
          onTap: isPhoto
              ? () => _pickAndUploadImage(purpose: 'interior', index: i)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              image: img != null
                  ? DecorationImage(image: img, fit: BoxFit.cover)
                  : null,
            ),
            child: img == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                          isPhoto
                              ? Icons.image_outlined
                              : Icons.videocam_outlined,
                          size: 24,
                          color: AppColors.textTertiary),
                      const SizedBox(height: 4),
                      Text(AppTranslations.get('media'),
                          style: GoogleFonts.nunito(
                              fontSize: 10, color: AppColors.textTertiary)),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildHoraires(RestaurantState restaurantState) {
    final currentDay = _horaires[_selectedDay];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(AppTranslations.get('opening_closing_schedules')),
          Responsive.isTablet(context)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 220, child: _buildDaysList()),
                    const SizedBox(width: 32),
                    Expanded(child: _buildScheduleDetail(currentDay)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDaysList(),
                    const SizedBox(height: 24),
                    _buildScheduleDetail(currentDay),
                  ],
                ),
          const SizedBox(height: 32),
          _buildCalendarSection(),
        ],
      ),
    );
  }

  Widget _buildDaysList() {
    return Column(
      children: List.generate(_kDays.length, (i) {
        final isActive = _selectedDay == i;
        final isEnabled = _horaires[i]['enabled'] as bool;
        return GestureDetector(
          onTap: () => setState(() => _selectedDay = i),
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isActive ? AppColors.surfaceVariant : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                  : null,
            ),
            child: Row(
              children: [
                _purpleCheckbox(
                    isEnabled,
                    () => setState(() {
                          final day = Map<String, dynamic>.from(_horaires[i]);
                          day['enabled'] = !isEnabled;
                          _horaires[i] = day;
                        })),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _kDays[i],
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: !isEnabled
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (!isEnabled)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20)),
                    child: Text(AppTranslations.get('closed'),
                        style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error)),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildScheduleDetail(Map<String, dynamic> currentDay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text((currentDay['jour'] ?? '').toString(),
            style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 20),
        _buildScheduleSection(AppTranslations.get('reservation_service_hours'),
            'reservation', currentDay),
        const SizedBox(height: 24),
        _buildScheduleSection(AppTranslations.get('takeaway_delivery_hours'),
            'emporterLivraison', currentDay),
      ],
    );
  }

  Widget _buildScheduleSection(
      String title, String serviceType, Map<String, dynamic> currentDay) {
    final service = (currentDay[serviceType] is Map)
        ? currentDay[serviceType] as Map<String, dynamic>
        : <String, dynamic>{};
    final meals = [
      {'key': 'petitDejeuner', 'label': AppTranslations.get('breakfast')},
      {'key': 'dejeuner', 'label': AppTranslations.get('lunch')},
      {'key': 'diner', 'label': AppTranslations.get('dinner')},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        ...meals.map((meal) {
          final mealData = (service[meal['key']] is Map)
              ? service[meal['key']] as Map<String, dynamic>
              : <String, dynamic>{
                  'enabled': false,
                  'debut': '00:00',
                  'fin': '00:00'
                };
          final isEnabled = mealData['enabled'] == true;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                _purpleCheckbox(isEnabled, () {
                  setState(() {
                    final day =
                        Map<String, dynamic>.from(_horaires[_selectedDay]);
                    final svc =
                        Map<String, dynamic>.from(day[serviceType] as Map);
                    final m =
                        Map<String, dynamic>.from(svc[meal['key']] as Map);
                    m['enabled'] = !isEnabled;
                    svc[meal['key'] as String] = m;
                    day[serviceType] = svc;
                    _horaires[_selectedDay] = day;
                  });
                }),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
                  child: Text(meal['label']!,
                      style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary)),
                ),
                _timeButton((mealData['debut'] ?? '00:00').toString(), () {
                  _showTimePickerDialog(_selectedDay, serviceType, meal['key']!,
                      'debut', (mealData['debut'] ?? '00:00').toString());
                }),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('—',
                      style: GoogleFonts.nunito(color: AppColors.textTertiary)),
                ),
                _timeButton((mealData['fin'] ?? '00:00').toString(), () {
                  _showTimePickerDialog(_selectedDay, serviceType, meal['key']!,
                      'fin', (mealData['fin'] ?? '00:00').toString());
                }),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _timeButton(String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(90),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.access_time,
                size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(value,
                style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarSection() {
    final year = _calendarDate.year;
    final month = _calendarDate.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    int startWeekday = firstDay.weekday - 1;
    if (startWeekday < 0) startWeekday = 6;

    final days = <Map<String, dynamic>>[];
    for (int i = startWeekday - 1; i >= 0; i--) {
      days.add({'date': DateTime(year, month, -i), 'outside': true});
    }
    for (int i = 1; i <= lastDay.day; i++) {
      days.add({'date': DateTime(year, month, i), 'outside': false});
    }
    final remaining = 42 - days.length;
    for (int i = 1; i <= remaining; i++) {
      days.add({'date': DateTime(year, month + 1, i), 'outside': true});
    }

    const months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];
    const weekdays = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

    String dateToStr(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    bool isToday(DateTime d) {
      final now = DateTime.now();
      return d.day == now.day && d.month == now.month && d.year == now.year;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTranslations.get('closure_days_year'),
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.event_busy,
                size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(AppTranslations.get('click_date_closure'),
                style: GoogleFonts.nunito(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 18),
                    onPressed: () => setState(
                        () => _calendarDate = DateTime(year, month - 1, 1)),
                  ),
                  Text('${months[month - 1]} $year',
                      style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 18),
                    onPressed: () => setState(
                        () => _calendarDate = DateTime(year, month + 1, 1)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: weekdays
                    .map((d) => Expanded(
                          child: Center(
                              child: Text(d,
                                  style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary))),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7),
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final d = days[i];
                  final date = d['date'] as DateTime;
                  final isOutside = d['outside'] as bool;
                  final dStr = dateToStr(date);
                  final isClosed = _closedDays.contains(dStr);
                  final dayIndexMap = {
                    0: 6,
                    1: 0,
                    2: 1,
                    3: 2,
                    4: 3,
                    5: 4,
                    6: 5
                  };
                  final horaireIndex = dayIndexMap[date.weekday % 7] ?? 0;
                  final isDisabledWeekday =
                      !(_horaires[horaireIndex]['enabled'] as bool);
                  final showAsRed =
                      (isClosed || isDisabledWeekday) && !isOutside;

                  return GestureDetector(
                    onTap: isOutside || isDisabledWeekday
                        ? null
                        : () => setState(() {
                              if (_closedDays.contains(dStr)) {
                                _closedDays.remove(dStr);
                              } else {
                                _closedDays.add(dStr);
                              }
                            }),
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: showAsRed
                              ? AppColors.error
                              : (isToday(date) && !isOutside
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : null),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${date.day}',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: isToday(date)
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isOutside
                                ? AppColors.textTertiary
                                : (showAsRed
                                    ? Colors.white
                                    : AppColors.textPrimary),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommandes(RestaurantState restaurantState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Responsive.isTablet(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildCommandesLeft()),
                const SizedBox(width: 32),
                Expanded(child: _buildCommandesRight()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCommandesLeft(),
                const SizedBox(height: 24),
                _buildCommandesRight(),
              ],
            ),
    );
  }

  Widget _buildCommandesLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitleSm(AppTranslations.get('order_modes_offered')),
        _buildCommandeOption(
          AppTranslations.get('reservation_table_order'),
          AppTranslations.get('reservation_table_desc'),
          _reservationEnabled,
          (v) => setState(() => _reservationEnabled = v),
        ),
        const SizedBox(height: 12),
        _buildCommandeOption(
          AppTranslations.get('takeaway_label'),
          AppTranslations.get('takeaway_desc'),
          _emporterEnabled,
          (v) => setState(() => _emporterEnabled = v),
        ),
        const SizedBox(height: 12),
        _buildCommandeOption(
          AppTranslations.get('delivery'),
          AppTranslations.get('delivery_desc'),
          _livraisonEnabled,
          (v) => setState(() => _livraisonEnabled = v),
          note: AppTranslations.get('backend_blocked'),
        ),
      ],
    );
  }

  Future<void> _showDisableConfirmation(
      String modeName, ValueChanged<bool> onChanged) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppTranslations.get('disable_order_mode'),
                style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                "En désactivant '$modeName', ce mode sera masqué dans les pages Commandes, Menu et Promotions. Voulez-vous confirmer ?",
                style: GoogleFonts.nunito(
                    fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(90)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(AppTranslations.get('cancel'),
                          style:
                              GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(90)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(AppTranslations.get('confirm'),
                          style:
                              GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true) {
      onChanged(false);
    }
  }

  Widget _buildCommandeOption(
      String title, String desc, bool value, ValueChanged<bool> onChanged,
      {String? note}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: _purpleCheckbox(value, () {
              if (value) {
                _showDisableConfirmation(title, onChanged);
              } else {
                onChanged(true);
              }
            }),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text(desc,
                    style: GoogleFonts.nunito(
                        fontSize: 12, color: AppColors.textSecondary)),
                if (note != null) ...[
                  const SizedBox(height: 4),
                  Text(note,
                      style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textTertiary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandesRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitleSm(AppTranslations.get('restaurant_cards_accepted')),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Wrap(
            spacing: 32,
            runSpacing: 14,
            children: _kTicketRestaurants.map((ticket) {
              final key = ticket['key']!;
              final label = ticket['label']!;
              final isSelected = _selectedTickets.contains(key);
              return SizedBox(
                width: 200,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _purpleCheckbox(isSelected, () {
                      setState(() {
                        if (isSelected) {
                          _selectedTickets.remove(key);
                        } else {
                          _selectedTickets.add(key);
                        }
                      });
                    }),
                    const SizedBox(width: 12),
                    Flexible(
                        child: Text(label,
                            style: GoogleFonts.nunito(
                                fontSize: 14, color: AppColors.textPrimary))),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInfosPratiques(RestaurantState restaurantState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Responsive.isTablet(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildInfosLeft()),
                const SizedBox(width: 32),
                Expanded(child: _buildInfosRight()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfosLeft(),
                const SizedBox(height: 24),
                _buildInfosRight(),
              ],
            ),
    );
  }

  String _extractTypeName(Map<String, dynamic> t) {
    return (t['libelle'] ?? t['nom'] ?? t['name'] ?? t['label'] ?? '')
        .toString();
  }

  String _extractTagName(Map<String, dynamic> t) {
    return (t['titre'] ?? t['nom'] ?? t['name'] ?? t['label'] ?? '').toString();
  }

  List<String> _getTagsForSelectedType(List<Map<String, dynamic>> apiTypes) {
    if (_selectedCategorie.isEmpty) return [];
    final matchType = apiTypes.firstWhere(
      (t) => _extractTypeName(t) == _selectedCategorie,
      orElse: () => <String, dynamic>{},
    );
    final tags = matchType['tags'];
    if (tags is List) {
      return tags
          .map((t) => _extractTagName(
              t is Map<String, dynamic> ? t : <String, dynamic>{}))
          .where((n) => n.isNotEmpty)
          .toList();
    }
    return [];
  }

  Widget _buildInfosLeft() {
    final restaurantState = ref.watch(restaurantProvider);
    final apiTypes = restaurantState.restaurantTypes;

    final List<String> categoryNames = apiTypes.isNotEmpty
        ? apiTypes
            .map((t) => _extractTypeName(t))
            .where((n) => n.isNotEmpty)
            .toList()
        : [
            'Cuisine française',
            'Cuisine italienne',
            'Cuisine japonaise',
            'Cuisine chinoise',
            'Cuisine mexicaine',
            'Cuisine indienne',
            'Cuisine thaïlandaise',
            'Cuisine libanaise',
            'Fast-food',
            'Gastronomique'
          ];

    final List<String> tagNames = _getTagsForSelectedType(apiTypes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(AppTranslations.get('restaurant_category')),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(90),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedCategorie.isNotEmpty &&
                      categoryNames.contains(_selectedCategorie)
                  ? _selectedCategorie
                  : null,
              hint: Text(AppTranslations.get('select_category'),
                  style: GoogleFonts.nunito(color: AppColors.textTertiary)),
              icon: const Icon(Icons.keyboard_arrow_down,
                  size: 16, color: AppColors.textSecondary),
              items: categoryNames
                  .map((c) => DropdownMenuItem(
                      value: c, child: Text(c, style: GoogleFonts.nunito())))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _selectedCategorie = v ?? '';
                  _selectedTags.clear();
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        _fieldLabel(AppTranslations.get('restaurant_tags_max')),
        if (tagNames.isEmpty && _selectedCategorie.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              AppTranslations.get('select_category_first'),
              style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontStyle: FontStyle.italic),
            ),
          )
        else if (tagNames.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              AppTranslations.get('no_tags_available'),
              style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                  fontStyle: FontStyle.italic),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tagNames.map((tag) {
              final isSelected = _selectedTags.contains(tag);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedTags.remove(tag);
                    } else if (_selectedTags.length < 5) {
                      _selectedTags.add(tag);
                    }
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(90),
                    border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(tag,
                      style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary)),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildInfosRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(AppTranslations.get('details')),
        _buildDetailCheck(AppTranslations.get('toilets'), _toilettes,
            (v) => setState(() => _toilettes = v)),
        const SizedBox(height: 8),
        _buildDetailCheck(AppTranslations.get('terrace'), _terrasse,
            (v) => setState(() => _terrasse = v)),
        const SizedBox(height: 8),
        _buildDetailCheck(AppTranslations.get('handicap_access'), _handicape,
            (v) => setState(() => _handicape = v)),
        const SizedBox(height: 24),
        _fieldLabel(AppTranslations.get('precisions_question')),
        Text(AppTranslations.get('info_visible_clients'),
            style: GoogleFonts.nunito(
                fontSize: 12, color: AppColors.textTertiary)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _precisionsController,
          maxLines: 6,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: AppTranslations.get('add_precisions'),
            filled: true,
            fillColor: Colors.white,
            counterText: AppTranslations.get('max_500_chars'),
            counterStyle:
                GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2)),
          ),
          style: GoogleFonts.nunito(),
        ),
      ],
    );
  }

  Widget _buildDetailCheck(
      String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        _purpleCheckbox(value, () => onChanged(!value)),
        const SizedBox(width: 12),
        Text(label,
            style:
                GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildEquipe(RestaurantState restaurantState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Responsive.isTablet(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildEquipeLeft()),
                const SizedBox(width: 32),
                Expanded(child: _buildEquipeRight()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEquipeLeft(),
                const SizedBox(height: 24),
                _buildEquipeRight(),
              ],
            ),
    );
  }

  Widget _buildEquipeLeft() {
    final personnelState = ref.watch(personnelProvider);
    final activePersonnels = personnelState.personnels
        .map((p) => Personnel.fromJson(p))
        .where((p) => p.isActive)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitleSm(AppTranslations.get('your_team')),
            ElevatedButton.icon(
              onPressed: () => context.go('/comptes'),
              icon: const Icon(Icons.add, size: 16),
              label: Text(AppTranslations.get('add_member'),
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(90)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (personnelState.isLoading)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: AppColors.primary)))
        else if (activePersonnels.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Icon(Icons.people_outline,
                      size: 48, color: AppColors.textTertiary),
                  const SizedBox(height: 12),
                  Text(AppTranslations.get('no_member_team'),
                      style: GoogleFonts.nunito(
                          fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text(AppTranslations.get('add_members_from_accounts'),
                      style: GoogleFonts.nunito(
                          fontSize: 12, color: AppColors.textTertiary)),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75),
            itemCount: activePersonnels.length,
            itemBuilder: (context, i) {
              final member = activePersonnels[i];
              final hasPhoto = member.photoUrl.isNotEmpty &&
                  (member.photoUrl.startsWith('http') ||
                      member.photoUrl.startsWith('/'));
              final photoUrl = member.photoUrl.startsWith('/')
                  ? '${Env.baseUrl.replaceAll('/api', '')}${member.photoUrl}'
                  : member.photoUrl;

              return Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: hasPhoto
                            ? ClipOval(
                                child: AppCachedImage(
                                  imageUrl: photoUrl,
                                  width: 72,
                                  height: 72,
                                  borderRadius: 36,
                                  errorWidget: Center(
                                    child: Text(member.initials,
                                        style: GoogleFonts.nunito(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary)),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(member.initials,
                                    style: GoogleFonts.nunito(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary)),
                              ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: member.isOnline
                                ? AppColors.success
                                : AppColors.textTertiary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    member.fullName,
                    style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    member.role,
                    style: GoogleFonts.nunito(
                        fontSize: 11, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildEquipeRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(AppTranslations.get('tell_about_history')),
        TextFormField(
          controller: _histoireController,
          maxLines: 10,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: AppTranslations.get('tell_about'),
            filled: true,
            fillColor: Colors.white,
            counterText: AppTranslations.get('max_500_chars'),
            counterStyle:
                GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2)),
          ),
          style: GoogleFonts.nunito(),
        ),
      ],
    );
  }

  Widget _buildFeedback(RestaurantState restaurantState) {
    final commentaires = restaurantState.commentaires;
    final filteredReviews = _reviewFilter == 'unanswered'
        ? commentaires.where((r) {
            final response = (r['reponse'] ?? r['response'] ?? '').toString();
            return response.isEmpty;
          }).toList()
        : commentaires;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Responsive.isTablet(context)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                    width: 260, child: _buildFeedbackSidebar(restaurantState)),
                const SizedBox(width: 32),
                Expanded(child: _buildFeedbackList(filteredReviews)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFeedbackSidebar(restaurantState),
                const SizedBox(height: 24),
                _buildFeedbackList(filteredReviews),
              ],
            ),
    );
  }

  Widget _buildFeedbackSidebar(RestaurantState restaurantState) {
    final stats = restaurantState.commentairesStats;
    final commentaires = restaurantState.commentaires;

    final double averageRating =
        (stats?['moyenne'] ?? stats?['average'] ?? stats?['note_moyenne'] ?? 0)
            .toDouble();
    final int totalRatings = (stats?['total'] ??
        stats?['count'] ??
        stats?['nombre_total'] ??
        commentaires.length) as int;

    final Map<int, int> ratingBreakdown = {};
    if (stats != null) {
      for (int star = 1; star <= 5; star++) {
        ratingBreakdown[star] = (stats['$star'] ??
            stats['star_$star'] ??
            stats['note_$star'] ??
            0) as int;
      }
      if (stats['distribution'] is Map) {
        final dist = stats['distribution'] as Map;
        for (int star = 1; star <= 5; star++) {
          ratingBreakdown[star] = (dist['$star'] ??
              dist[star] ??
              ratingBreakdown[star] ??
              0) as int;
        }
      }
    }

    final int pendingCount = commentaires.where((r) {
      final response = (r['reponse'] ?? r['response'] ?? '').toString();
      return response.isEmpty;
    }).length;

    return Column(
      children: [
        if (pendingCount > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                      color: AppColors.warning, shape: BoxShape.circle),
                  child: Text('$pendingCount',
                      style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(AppTranslations.get('pending_responses'),
                      style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning)),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1).replaceAll('.', ','),
                style: GoogleFonts.nunito(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    5,
                    (i) => Icon(
                          i < averageRating.round()
                              ? Icons.star
                              : Icons.star_border,
                          color: AppColors.accent,
                          size: 20,
                        )),
              ),
              const SizedBox(height: 8),
              Text('$totalRatings notes',
                  style: GoogleFonts.nunito(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ...[5, 4, 3, 2, 1].map((star) {
                final count = ratingBreakdown[star] ?? 0;
                final pct = totalRatings > 0 ? (count / totalRatings) : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 30,
                          child: Text('$star★',
                              style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: AppColors.textSecondary))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(4)),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: pct,
                            child: Container(
                                decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(4))),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                          width: 24,
                          child: Text('$count',
                              style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: AppColors.textSecondary))),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _filterBtn(
                    AppTranslations.get('not_answered'),
                    _reviewFilter == 'unanswered',
                    () => setState(() => _reviewFilter = 'unanswered'))),
            const SizedBox(width: 8),
            Expanded(
                child: _filterBtn(
                    AppTranslations.get('most_recent'),
                    _reviewFilter == 'recent',
                    () => setState(() => _reviewFilter = 'recent'))),
          ],
        ),
      ],
    );
  }

  Widget _filterBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(90),
          border:
              Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Text(label,
            style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }

  Widget _buildFeedbackList(List<Map<String, dynamic>> reviews) {
    if (reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Icon(Icons.rate_review_outlined,
                  size: 48, color: AppColors.textTertiary),
              const SizedBox(height: 12),
              Text(AppTranslations.get('no_reviews_yet'),
                  style: GoogleFonts.nunito(
                      fontSize: 14, color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    return Column(
      children: reviews.map((review) {
        final id = review['id'] is int
            ? review['id'] as int
            : int.tryParse(review['id']
                        ?.toString()
                        .replaceAll(RegExp(r'[^0-9]'), '') ??
                    '') ??
                review.hashCode;
        final clientName = (review['clientNom'] ??
                review['client_nom'] ??
                review['nomClient'] ??
                review['name'] ??
                review['client'] ??
                '')
            .toString();
        final prenom = (review['clientPrenom'] ??
                review['client_prenom'] ??
                review['prenomClient'] ??
                '')
            .toString();
        final name = prenom.isNotEmpty ? '$prenom $clientName' : clientName;
        final rawDate = (review['date'] ??
                review['createdAt'] ??
                review['created_at'] ??
                review['dateCreation'] ??
                '')
            .toString();
        final date = _formatCommentDate(rawDate);
        final rating = review['note'] is int
            ? review['note'] as int
            : (review['rating'] is int
                ? review['rating'] as int
                : int.tryParse((review['note'] ?? review['rating'] ?? '')
                        .toString()) ??
                    0);
        final text = (review['commentaire'] ??
                review['comment'] ??
                review['text'] ??
                review['contenu'] ??
                '')
            .toString();
        final rawTags = review['tags'] ?? review['etiquettes'] ?? [];
        final tags = (rawTags is List)
            ? List<String>.from(rawTags.map((e) =>
                (e is Map ? (e['nom'] ?? e['name'] ?? e['label'] ?? '') : e)
                    .toString()))
            : <String>[];
        final response =
            (review['reponse'] ?? review['response'] ?? '').toString();
        final responded = response.isNotEmpty;
        final initials = name
            .split(' ')
            .map((n) => n.isNotEmpty ? n[0] : '')
            .join('')
            .toUpperCase();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle),
                    child: Center(
                        child: Text(initials,
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                        Text(date,
                            style: GoogleFonts.nunito(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (!responded)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: AppColors.warningLight,
                          borderRadius: BorderRadius.circular(90)),
                      child: Text(AppTranslations.get('not_answered'),
                          style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.warning)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: List.generate(
                    5,
                    (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          color: AppColors.accent,
                          size: 14,
                        )),
              ),
              const SizedBox(height: 10),
              if (text.isNotEmpty)
                Text(text,
                    style: GoogleFonts.nunito(
                        fontSize: 14, color: AppColors.textPrimary)),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: tags
                      .map((tag) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(90)),
                            child: Text(tag,
                                style: GoogleFonts.nunito(
                                    fontSize: 11,
                                    color: AppColors.textSecondary)),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 12),
              if (responded && response.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppTranslations.get('your_response'),
                              style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                          GestureDetector(
                            onTap: () {},
                            child: const Icon(Icons.edit,
                                size: 14, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(response,
                          style: GoogleFonts.nunito(
                              fontSize: 13, color: AppColors.textPrimary)),
                    ],
                  ),
                )
              else if (_replyingTo == id)
                Column(
                  children: [
                    TextFormField(
                      initialValue: _replyDrafts[id] ?? '',
                      onChanged: (v) => _replyDrafts[id] = v,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: AppTranslations.get('write_response'),
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      style: GoogleFonts.nunito(fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _replyingTo = null;
                          });
                        },
                        icon: const Icon(Icons.reply, size: 14),
                        label: Text(AppTranslations.get('publish'),
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(90)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                        ),
                      ),
                    ),
                  ],
                )
              else
                GestureDetector(
                  onTap: () => setState(() => _replyingTo = id),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.reply,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(AppTranslations.get('respond'),
                          style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ],
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatCommentDate(String rawDate) {
    if (rawDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(rawDate);
      const months = [
        'Janvier',
        'Février',
        'Mars',
        'Avril',
        'Mai',
        'Juin',
        'Juillet',
        'Août',
        'Septembre',
        'Octobre',
        'Novembre',
        'Décembre'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return rawDate;
    }
  }

  Widget _buildPaiement(RestaurantState restaurantState) {
    final countries = _kCountryCodes.map((c) => c['name']!).toList();

    if (_sepaSaved && !_editingSepa) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle,
                    color: AppColors.success, size: 28),
                const SizedBox(width: 12),
                Text(
                  AppTranslations.get('bank_details_saved'),
                  style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sepaSummaryRow(AppTranslations.get('account_holder'),
                      _titulaireController.text),
                  const Divider(height: 24, color: AppColors.border),
                  _sepaSummaryRow('IBAN', _ibanController.text),
                  const Divider(height: 24, color: AppColors.border),
                  _sepaSummaryRow('BIC', _bicController.text),
                  const Divider(height: 24, color: AppColors.border),
                  _sepaSummaryRow(AppTranslations.get('address_label'),
                      _adressePaiementController.text),
                  const Divider(height: 24, color: AppColors.border),
                  _sepaSummaryRow(AppTranslations.get('country_label'),
                      _paysController.text),
                  if (_mandatSigne) ...[
                    const Divider(height: 24, color: AppColors.border),
                    Row(
                      children: [
                        const Icon(Icons.verified,
                            size: 16, color: AppColors.success),
                        const SizedBox(width: 8),
                        Text(AppTranslations.get('sepa_signed'),
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => setState(() => _editingSepa = true),
              icon: const Icon(Icons.edit, size: 18),
              label: Text(AppTranslations.get('edit_contact'),
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(90)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.get('monthly_payment_desc'),
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            AppTranslations.get('enter_bank_details'),
            style: GoogleFonts.nunito(
                fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          _fieldLabelRequired(AppTranslations.get('account_holder_label')),
          TextFormField(
              controller: _titulaireController,
              decoration: _pillInput(hint: 'Frédéric Lemarchand'),
              style: GoogleFonts.nunito()),
          const SizedBox(height: 20),
          _fieldLabelRequired('IBAN'),
          _fieldDesc(AppTranslations.get('iban_desc')),
          const SizedBox(height: 8),
          TextFormField(
              controller: _ibanController,
              decoration: _pillInput(hint: 'FR76 2355 3636 9297 2563 109'),
              style: GoogleFonts.nunito()),
          const SizedBox(height: 20),
          _fieldLabelRequired('BIC'),
          _fieldDesc(AppTranslations.get('bic_desc')),
          const SizedBox(height: 8),
          TextFormField(
              controller: _bicController,
              decoration: _pillInput(hint: 'BNPAFRPPXXX'),
              style: GoogleFonts.nunito()),
          const SizedBox(height: 20),
          _fieldLabelRequired(AppTranslations.get('holder_address')),
          TextFormField(
              controller: _adressePaiementController,
              decoration:
                  _pillInput(hint: '32 rue de la roseraie, 75014 Paris'),
              style: GoogleFonts.nunito()),
          const SizedBox(height: 20),
          _fieldLabelRequired(AppTranslations.get('country_label')),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(90),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _paysController.text.isEmpty
                    ? 'France'
                    : _paysController.text,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary),
                style: GoogleFonts.nunito(
                    fontSize: 14, color: AppColors.textPrimary),
                items: countries
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _paysController.text = v);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _purpleCheckbox(_sepaAuthorized,
                  () => setState(() => _sepaAuthorized = !_sepaAuthorized)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppTranslations.get('sepa_authorization'),
                  style: GoogleFonts.nunito(
                      fontSize: 13, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _titulaireController.text.isNotEmpty &&
                    _ibanController.text.isNotEmpty &&
                    _sepaAuthorized
                ? () async {
                    _handleSave();
                    setState(() {
                      _mandatSigne = true;
                      _sepaSaved = true;
                      _editingSepa = false;
                    });
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.border,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(90)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(AppTranslations.get('save_changes'),
                style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              GestureDetector(
                onTap: () => context.go('/cgv'),
                child: Text(
                  AppTranslations.get('cgv_link'),
                  style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary),
                ),
              ),
              GestureDetector(
                onTap: () => context.go('/mentions-legales'),
                child: Text(
                  AppTranslations.get('mentions_legales_link'),
                  style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary),
                ),
              ),
              GestureDetector(
                onTap: () => context.go('/privacy'),
                child: Text(
                  AppTranslations.get('privacy_link'),
                  style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sepaSummaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label,
              style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
        ),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : '—',
            style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildFacture(RestaurantState restaurantState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFactureSubTabs(),
          const SizedBox(height: 24),
          if (_factureSubTab == 'abonnement') _buildFactureAbonnement(),
          if (_factureSubTab == 'paiement_mode') _buildFacturePaiementMode(),
          if (_factureSubTab == 'facturation_info') _buildFacturationInfo(),
          if (_factureSubTab == 'historique') _buildFactureHistorique(),
        ],
      ),
    );
  }

  Widget _buildFactureSubTabs() {
    final subtabs = [
      {
        'key': 'abonnement',
        'label': AppTranslations.get('annual_subscription')
      },
      {'key': 'paiement_mode', 'label': AppTranslations.get('deductions')},
      {
        'key': 'facturation_info',
        'label': AppTranslations.get('billing_info_tab')
      },
      {'key': 'historique', 'label': AppTranslations.get('billing_history')},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: subtabs.map((st) {
          final isActive = _factureSubTab == st['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                if (st['key'] == 'paiement_mode' && !_subscriptionSaved) {
                  AppFeedback.show(context,
                      message: AppTranslations.get('subscription_not_saved'),
                      type: FeedbackType.warning);
                  return;
                }
                setState(() => _factureSubTab = st['key']!);
                if (st['key'] == 'paiement_mode') {
                  _loadSepaMandate();
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(90),
                  border: Border.all(
                      color: isActive ? AppColors.primary : AppColors.border),
                ),
                child: Text(st['label']!,
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            isActive ? Colors.white : AppColors.textSecondary)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFactureAbonnement() {
    if (!_subscriptionActive && !_showSubscribeOptions) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.credit_card, size: 40, color: AppColors.accent),
              const SizedBox(height: 16),
              Text(AppTranslations.get('not_member_yet'),
                  style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(
                AppTranslations.get('join_giveats_desc'),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => setState(() => _showSubscribeOptions = true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14)),
                child: Text(AppTranslations.get('subscribe'),
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
    }

    final annualPriceStr = _formatPrice(_annualPrice);
    final monthlyPriceStr = _formatPrice(_monthlyPrice);
    final isFree =
        _subscriptionDataLoaded && _annualPrice == 0 && _monthlyPrice == 0;
    final tabPriceStr = _tablettePrice > 0
        ? '${_tablettePrice.toStringAsFixed(2).replaceAll('.', ',')}€ HT'
        : AppTranslations.get('free_subscription');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_subscriptionActive && _subscriptionStartDate != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _cancellationScheduled
                  ? AppColors.warningLight
                  : AppColors.success.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: _cancellationScheduled
                      ? AppColors.warning.withValues(alpha: 0.3)
                      : AppColors.success.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                        _cancellationScheduled
                            ? Icons.cancel_outlined
                            : Icons.check_circle,
                        size: 18,
                        color: _cancellationScheduled
                            ? AppColors.warning
                            : AppColors.success),
                    const SizedBox(width: 8),
                    Text(
                      _cancellationScheduled
                          ? AppTranslations.get('scheduled_cancellation')
                          : AppTranslations.get('active'),
                      style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _cancellationScheduled
                              ? AppColors.warning
                              : AppColors.success),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppTranslations.get('subscription_start_date'),
                            style: GoogleFonts.nunito(
                                fontSize: 12, color: AppColors.textTertiary)),
                        const SizedBox(height: 2),
                        Text(
                            DateFormat('dd/MM/yyyy')
                                .format(_subscriptionStartDate!),
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ],
                    )),
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            _cancellationScheduled
                                ? AppTranslations.get('subscription_end_date')
                                : AppTranslations.get(
                                    'subscription_renewal_date'),
                            style: GoogleFonts.nunito(
                                fontSize: 12, color: AppColors.textTertiary)),
                        const SizedBox(height: 2),
                        Text(
                          _subscriptionEndDate != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(_subscriptionEndDate!)
                              : '—',
                          style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _cancellationScheduled
                                  ? AppColors.warning
                                  : AppColors.textPrimary),
                        ),
                      ],
                    )),
                  ],
                ),
                if (_cancellationScheduled) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Text(
                    AppTranslations.get('cancellation_effective_msg')
                        .replaceAll(
                            '{date}',
                            _subscriptionEndDate != null
                                ? DateFormat('dd/MM/yyyy')
                                    .format(_subscriptionEndDate!)
                                : '—'),
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        height: 1.5,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppTranslations.get('data_access_after_end').replaceAll(
                        '{dataDate}',
                        _subscriptionEndDate != null
                            ? DateFormat('dd/MM/yyyy').format(
                                _subscriptionEndDate!
                                    .add(const Duration(days: 180)))
                            : '—'),
                    style: GoogleFonts.nunito(
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      setState(() => _cancellationScheduled = false);
                      ref
                          .read(restaurantProvider.notifier)
                          .updateInvoiceSettings({
                        'resiliationProgrammee': false,
                        'cancellationScheduled': false,
                      });
                    },
                    child: Text(AppTranslations.get('reactivate_subscription'),
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(AppTranslations.get('auto_renewal_annual'),
            style: GoogleFonts.nunito(
                fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        Text(AppTranslations.get('engagement_12_months'),
            style: GoogleFonts.nunito(
                fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        _buildRadioOption(
            AppTranslations.get('annual_fee'),
            annualPriceStr,
            _abonnementType == 'annuel',
            () => setState(() {
                  _abonnementType = 'annuel';
                  if (_subscriptionActive) _subscriptionSaved = false;
                })),
        const SizedBox(height: 10),
        _buildRadioOption(
            AppTranslations.get('monthly_fee'),
            monthlyPriceStr,
            _abonnementType == 'mensuel',
            () => setState(() {
                  _abonnementType = 'mensuel';
                  if (_subscriptionActive) _subscriptionSaved = false;
                })),
        if (isFree) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                        AppTranslations.get('sepa_required_commissions'),
                        style: GoogleFonts.nunito(
                            fontSize: 12, color: AppColors.textSecondary))),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _purpleCheckbox(
                      _tabletteOption,
                      () => setState(() {
                            _tabletteOption = !_tabletteOption;
                            if (_subscriptionActive) _subscriptionSaved = false;
                          })),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(AppTranslations.get('tablet_optional'),
                          style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary))),
                ],
              ),
              if (_tabletteOption) ...[
                const SizedBox(height: 12),
                Text(
                    '$tabPriceStr / ${AppTranslations.get('monthly_fee').toLowerCase()}',
                    style: GoogleFonts.nunito(
                        fontSize: 13, color: AppColors.textSecondary)),
                Text(AppTranslations.get('first_payment'),
                    style: GoogleFonts.nunito(
                        fontSize: 13, color: AppColors.textSecondary)),
                Text(AppTranslations.get('delivered_10_days'),
                    style: GoogleFonts.nunito(
                        fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(AppTranslations.get('quantity_label'),
                        style: GoogleFonts.nunito(
                            fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(width: 12),
                    ...List.generate(_maxTabletteQty, (i) => i + 1).map((q) {
                      final isSelected = _tabletteQty == q;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _tabletteQty = q;
                            if (_subscriptionActive) _subscriptionSaved = false;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(90),
                              border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.border,
                                          width: 2),
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.white),
                                  child: isSelected
                                      ? const Icon(Icons.check,
                                          size: 10, color: Colors.white)
                                      : null,
                                ),
                                const SizedBox(width: 6),
                                Text('$q tablette${q > 1 ? 's' : ''}',
                                    style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        color: AppColors.textPrimary)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (!_subscriptionActive) ...[
              ElevatedButton(
                onPressed: () async {
                  setState(() => _subscriptionLoading = true);
                  try {
                    await ref
                        .read(restaurantProvider.notifier)
                        .updateInvoiceSettings({
                      'abonnementActif': true,
                      'subscriptionActive': true,
                      'abonnementType': _abonnementType,
                      'tabletteOption': _tabletteOption,
                      'tabletteQuantity': _tabletteQty,
                    });
                  } catch (_) {}
                  if (!mounted) return;
                  setState(() {
                    _subscriptionLoading = false;
                    _subscriptionActive = true;
                    _subscriptionSaved = true;
                    _subscriptionStartDate ??= DateTime.now();
                    _subscriptionEndDate ??=
                        DateTime.now().add(const Duration(days: 365));
                  });
                  AppFeedback.show(context,
                      message: AppTranslations.get('subscription_activated'),
                      type: FeedbackType.success);
                  Future.delayed(const Duration(milliseconds: 800), () {
                    if (mounted) {
                      setState(() => _factureSubTab = 'paiement_mode');
                      _loadSepaMandate();
                    }
                  });
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14)),
                child: _subscriptionLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(AppTranslations.get('subscribe'),
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
              OutlinedButton(
                onPressed: () => setState(() => _showSubscribeOptions = false),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.accent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14)),
                child: Text(AppTranslations.get('back'),
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
            ],
            if (_subscriptionActive) ...[
              ElevatedButton(
                onPressed: () async {
                  final success = await ref
                      .read(restaurantProvider.notifier)
                      .updateInvoiceSettings({
                    'abonnementActif': true,
                    'subscriptionActive': true,
                    'abonnementType': _abonnementType,
                    'tabletteOption': _tabletteOption,
                    'tabletteQuantity': _tabletteQty,
                    'facturationPrenom': _facturationPrenom,
                    'facturationEntreprise': _facturationEntreprise,
                    'facturationAdresse': _facturationAdresse,
                    'facturationHasTVA': _facturationHasTVA,
                    'facturationTVA': _facturationTVA,
                    'facturationAutreEmail': _facturationAutreEmail,
                    'facturationAutreEmailAddress':
                        _facturationAutreEmailAddress,
                  });
                  if (!mounted) return;
                  if (success) {
                    setState(() => _subscriptionSaved = true);
                    AppFeedback.show(context,
                        message: AppTranslations.get('subscription_saved'),
                        type: FeedbackType.success);
                    Future.delayed(const Duration(milliseconds: 600), () {
                      if (mounted) {
                        setState(() => _factureSubTab = 'paiement_mode');
                        _loadSepaMandate();
                      }
                    });
                  } else {
                    AppFeedback.show(context,
                        message: AppTranslations.get('error_label'),
                        type: FeedbackType.error);
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14)),
                child: Text(
                    '${AppTranslations.get('save_changes')} & ${AppTranslations.get('next')}',
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
              if (!_cancellationScheduled)
                OutlinedButton(
                  onPressed: _showCancellationDialog,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(90)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14)),
                  child: Text(AppTranslations.get('cancel_subscription'),
                      style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildRadioOption(
      String label, String price, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: 2),
                color: selected ? AppColors.primary : Colors.white,
              ),
              child: selected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Text(label,
                style: GoogleFonts.nunito(
                    fontSize: 14, color: AppColors.textPrimary)),
            const SizedBox(width: 4),
            Text(price,
                style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent)),
          ],
        ),
      ),
    );
  }

  String _maskIban(String iban) {
    final clean = iban.replaceAll(' ', '');
    if (clean.length <= 6) return clean;
    return '${clean.substring(0, 4)} ${'•' * 4} ${'•' * 4} ${clean.substring(clean.length - 4)}';
  }

  void _applySepaData(Map<String, dynamic> data) {
    _sepaMandate = data;
    final iban = data['iban']?.toString() ?? '';
    final bic = data['bic']?.toString() ?? '';
    final titulaire = data['titulaire']?.toString() ??
        data['accountHolder']?.toString() ??
        '';
    if (iban.isNotEmpty) _ibanController.text = iban;
    if (bic.isNotEmpty) _bicController.text = bic;
    if (titulaire.isNotEmpty) _titulaireController.text = titulaire;
    _mandatSigne = data['mandatSigne'] == true ||
        data['isActive'] == true ||
        data['active'] == true ||
        data['status'] == 'active';
    _sepaSaved = _mandatSigne;
  }

  Future<void> _loadSepaMandate() async {
    setState(() => _sepaLoading = true);
    try {
      final data =
          await ref.read(restaurantProvider.notifier).fetchSepaMandate();
      if (!mounted) return;
      if (data != null) {
        setState(() {
          _applySepaData(data);
          _sepaLoading = false;
        });
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    final payment = ref.read(restaurantProvider).paymentSettings;
    if (payment != null && payment.isNotEmpty) {
      final hasSepa = payment['sepaMandate'] == true ||
          (payment['iban'] != null && payment['iban'].toString().isNotEmpty);
      if (hasSepa) {
        setState(() {
          _applySepaData(payment);
          _sepaLoading = false;
        });
        return;
      }
    }
    if (mounted) setState(() => _sepaLoading = false);
  }

  Future<void> _createSepaMandate() async {
    setState(() => _sepaLoading = true);
    try {
      final data =
          await ref.read(restaurantProvider.notifier).createSepaMandate();
      if (!mounted) return;
      if (data != null) {
        final redirectUrl = data['redirectUrl']?.toString() ??
            data['url']?.toString() ??
            data['setupUrl']?.toString();
        if (redirectUrl != null && redirectUrl.isNotEmpty) {
          await launchUrl(Uri.parse(redirectUrl),
              mode: LaunchMode.externalApplication);
        }
        setState(() {
          _applySepaData(data);
          _sepaLoading = false;
        });
        if (mounted && _mandatSigne) {
          AppFeedback.show(context,
              message: AppTranslations.get('sepa_active'),
              type: FeedbackType.success);
        }
      } else {
        setState(() => _sepaLoading = false);
        if (mounted)
          AppFeedback.show(context,
              message: AppTranslations.get('sepa_save_error'),
              type: FeedbackType.error);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _sepaLoading = false);
        AppFeedback.show(context,
            message: AppTranslations.get('sepa_save_error'),
            type: FeedbackType.error);
      }
    }
  }

  Widget _buildFacturePaiementMode() {
    if (!_subscriptionActive && !_showSubscribeOptions) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.lock_outline,
                  size: 40, color: AppColors.textTertiary),
              const SizedBox(height: 16),
              Text(AppTranslations.get('subscription_required_sepa'),
                  style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(AppTranslations.get('subscribe_first_sepa'),
                  style: GoogleFonts.nunito(
                      fontSize: 13, color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => setState(() => _factureSubTab = 'abonnement'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14)),
                child: Text(AppTranslations.get('subscribe'),
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
    }

    final hasSavedMandate =
        _sepaSaved || (_mandatSigne && _ibanController.text.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppTranslations.get('sepa'),
                style: GoogleFonts.nunito(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            if (!hasSavedMandate && !_sepaLoading)
              ElevatedButton(
                onPressed: _createSepaMandate,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12)),
                child: Text(AppTranslations.get('add_sepa'),
                    style: GoogleFonts.nunito(
                        fontSize: 13, fontWeight: FontWeight.w600)),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (_sepaLoading) ...[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                          strokeWidth: 3, color: AppColors.primary)),
                  const SizedBox(height: 16),
                  Text(AppTranslations.get('loading'),
                      style: GoogleFonts.nunito(
                          fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ] else if (hasSavedMandate) ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: AppColors.successLight,
                          shape: BoxShape.circle),
                      child: const Icon(Icons.check,
                          size: 18, color: AppColors.success),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppTranslations.get('sepa_active'),
                              style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success)),
                          Text(AppTranslations.get('auto_debit_activated'),
                              style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _loadSepaMandate,
                      icon: const Icon(Icons.refresh, size: 14),
                      label: Text(AppTranslations.get('save_changes'),
                          style: GoogleFonts.nunito(fontSize: 12)),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                _sepaInfoRow('IBAN', _maskIban(_ibanController.text)),
                const SizedBox(height: 8),
                _sepaInfoRow('BIC',
                    _bicController.text.isNotEmpty ? _bicController.text : '—'),
                const SizedBox(height: 8),
                _sepaInfoRow(
                    AppTranslations.get('account_holder'),
                    _titulaireController.text.isNotEmpty
                        ? _titulaireController.text
                        : '—'),
                if (_sepaMandate != null &&
                    _sepaMandate!['signedAt'] != null) ...[
                  const SizedBox(height: 8),
                  _sepaInfoRow(AppTranslations.get('sepa_signed'),
                      _sepaMandate!['signedAt'].toString()),
                ],
              ],
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: Column(
              children: [
                const Icon(Icons.account_balance,
                    size: 40, color: AppColors.textTertiary),
                const SizedBox(height: 12),
                Text(AppTranslations.get('no_sepa'),
                    style: GoogleFonts.nunito(
                        fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(AppTranslations.get('add_sepa_mandate'),
                    style: GoogleFonts.nunito(
                        fontSize: 12, color: AppColors.textTertiary),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
        const SizedBox(height: 32),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
                onTap: () => _showLegalModal(context, 'cgv'),
                child: Text(AppTranslations.get('terms_conditions'),
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline))),
            const SizedBox(height: 8),
            GestureDetector(
                onTap: () => _showLegalModal(context, 'privacy'),
                child: Text(AppTranslations.get('privacy_policy'),
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline))),
          ],
        ),
      ],
    );
  }

  Widget _sepaInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
            width: 80,
            child: Text(label,
                style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary))),
        Expanded(
            child: Text(value,
                style: GoogleFonts.nunito(
                    fontSize: 13, color: AppColors.textPrimary))),
      ],
    );
  }

  Widget _buildFacturationInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppTranslations.get('billing_info_desc'),
          style:
              GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        Responsive.isTablet(context)
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(AppTranslations.get('first_last_name')),
                        TextFormField(
                          initialValue: _facturationPrenom,
                          onChanged: (v) => _facturationPrenom = v,
                          decoration: _pillInput(hint: 'Jean Dupont'),
                          style: GoogleFonts.nunito(),
                        ),
                        const SizedBox(height: 16),
                        _fieldLabel(AppTranslations.get('company_name')),
                        TextFormField(
                          initialValue: _facturationEntreprise,
                          onChanged: (v) => _facturationEntreprise = v,
                          decoration: _pillInput(hint: 'Ma Société SAS'),
                          style: GoogleFonts.nunito(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _fieldLabel(AppTranslations.get('postal_address')),
                        TextFormField(
                          initialValue: _facturationAdresse,
                          onChanged: (v) => _facturationAdresse = v,
                          decoration: _pillInput(
                              hint: '12 rue de la Paix, 75002 Paris'),
                          style: GoogleFonts.nunito(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _purpleCheckbox(
                                _facturationHasTVA,
                                () => setState(() =>
                                    _facturationHasTVA = !_facturationHasTVA)),
                            const SizedBox(width: 12),
                            Text(AppTranslations.get('has_tva_number'),
                                style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    color: AppColors.textPrimary)),
                          ],
                        ),
                        if (_facturationHasTVA) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            initialValue: _facturationTVA,
                            onChanged: (v) => _facturationTVA = v,
                            decoration: _pillInput(
                                hint: AppTranslations.get('tva_number')),
                            style: GoogleFonts.nunito(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel(AppTranslations.get('first_last_name')),
                  TextFormField(
                      initialValue: _facturationPrenom,
                      onChanged: (v) => _facturationPrenom = v,
                      decoration: _pillInput(hint: 'Jean Dupont'),
                      style: GoogleFonts.nunito()),
                  const SizedBox(height: 16),
                  _fieldLabel(AppTranslations.get('company_name')),
                  TextFormField(
                      initialValue: _facturationEntreprise,
                      onChanged: (v) => _facturationEntreprise = v,
                      decoration: _pillInput(hint: 'Ma Société SAS'),
                      style: GoogleFonts.nunito()),
                  const SizedBox(height: 16),
                  _fieldLabel(AppTranslations.get('postal_address')),
                  TextFormField(
                      initialValue: _facturationAdresse,
                      onChanged: (v) => _facturationAdresse = v,
                      decoration:
                          _pillInput(hint: '12 rue de la Paix, 75002 Paris'),
                      style: GoogleFonts.nunito()),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _purpleCheckbox(
                          _facturationHasTVA,
                          () => setState(
                              () => _facturationHasTVA = !_facturationHasTVA)),
                      const SizedBox(width: 12),
                      Text(AppTranslations.get('has_tva_number'),
                          style: GoogleFonts.nunito(
                              fontSize: 13, color: AppColors.textPrimary)),
                    ],
                  ),
                  if (_facturationHasTVA) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                        initialValue: _facturationTVA,
                        onChanged: (v) => _facturationTVA = v,
                        decoration:
                            _pillInput(hint: AppTranslations.get('tva_number')),
                        style: GoogleFonts.nunito()),
                  ],
                ],
              ),
        const SizedBox(height: 20),
        Row(
          children: [
            _purpleCheckbox(
                _facturationAutreEmail,
                () => setState(
                    () => _facturationAutreEmail = !_facturationAutreEmail)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(AppTranslations.get('receive_invoices_other_email'),
                    style: GoogleFonts.nunito(
                        fontSize: 13, color: AppColors.textPrimary))),
          ],
        ),
        if (_facturationAutreEmail) ...[
          const SizedBox(height: 12),
          _fieldLabel(AppTranslations.get('other_billing_email')),
          SizedBox(
            width: 500,
            child: TextFormField(
              initialValue: _facturationAutreEmailAddress,
              onChanged: (v) => _facturationAutreEmailAddress = v,
              decoration: _pillInput(hint: 'comptabilite@exemple.fr'),
              style: GoogleFonts.nunito(),
              keyboardType: TextInputType.emailAddress,
            ),
          ),
        ],
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _handleSave,
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(90)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14)),
          child: Text(AppTranslations.get('save'),
              style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildFactureHistorique() {
    final months = [
      'Janvier',
      'Février',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Décembre'
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitleSm(AppTranslations.get('my_invoices')),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _buildFilterDropdown(AppTranslations.get('status'),
                ['payée', 'en cours de transfert', 'payée par Giveats']),
            _buildFilterDropdown(AppTranslations.get('by_month'), months),
            _buildFilterDropdown(
                AppTranslations.get('by_year'), ['2023', '2024', '2025']),
            SizedBox(
              width: 250,
              child: TextFormField(
                decoration: _pillInput(
                        hint: AppTranslations.get('enter_invoice_number'))
                    .copyWith(
                  prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16, right: 8),
                      child: Icon(Icons.search,
                          size: 16, color: AppColors.textSecondary)),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                ),
                style: GoogleFonts.nunito(fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border)),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                    border:
                        Border(bottom: BorderSide(color: AppColors.border))),
                child: Row(
                  children: [
                    const SizedBox(width: 30),
                    Expanded(
                        flex: 2,
                        child: Text(AppTranslations.get('invoice_number'),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary))),
                    Expanded(
                        flex: 2,
                        child: Text(AppTranslations.get('date'),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary))),
                    Expanded(
                        flex: 2,
                        child: Text(AppTranslations.get('total'),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary))),
                    Expanded(
                        flex: 2,
                        child: Text(AppTranslations.get('status'),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary))),
                    Expanded(
                        flex: 1,
                        child: Text(AppTranslations.get('export'),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary))),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Center(
                    child: Text(AppTranslations.get('no_invoice'),
                        style: GoogleFonts.nunito(
                            fontSize: 13, color: AppColors.textTertiary))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.download, size: 16),
          label: Text('${AppTranslations.get('download')} (0)',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown(String label, List<String> options) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(90),
          border: Border.all(color: AppColors.border)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: null,
          hint: Text(label,
              style: GoogleFonts.nunito(
                  fontSize: 13, color: AppColors.textSecondary)),
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 16, color: AppColors.textSecondary),
          items: options
              .map((o) => DropdownMenuItem(
                  value: o,
                  child: Text(o, style: GoogleFonts.nunito(fontSize: 13))))
              .toList(),
          onChanged: (_) {},
        ),
      ),
    );
  }
}
