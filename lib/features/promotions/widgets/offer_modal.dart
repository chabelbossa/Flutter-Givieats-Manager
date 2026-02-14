import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';

const List<Map<String, dynamic>> _reductionTypes = [
  {'key': 'pourcentage', 'icon': Icons.percent, 'label': '%', 'sub': '-10%, -20%, -30%'},
  {'key': 'gratuit', 'icon': Icons.card_giftcard, 'label': '1 acheté = 1 offert', 'sub': 'BOGO'},
  {'key': 'montant', 'icon': Icons.euro, 'label': '€', 'sub': '-5€, -7€, -10€, -15€'},
];

const List<int> _percentValues = [5, 10, 15, 20, 30, 50];
const List<int> _amountValues = [5, 7, 10, 15, 20, 25];


const List<Map<String, String>> _orderModes = [
  {'key': 'reservation', 'emoji': '🍽️', 'label': 'Réservation de table'},
  {'key': 'qrcode', 'emoji': '📱', 'label': 'QR Code Ordering'},
  {'key': 'emporter', 'emoji': '🛍️', 'label': 'À emporter'},
  {'key': 'livraison', 'emoji': '🚗', 'label': 'Livraison'},
];

const List<Map<String, dynamic>> _colors = [
  {'key': 'orange', 'start': Color(0xFFFFAF3B), 'end': Color(0xFFFF9239)},
  {'key': 'purple', 'start': Color(0xFF9C27B0), 'end': Color(0xFF7B1FA2)},
  {'key': 'green', 'start': Color(0xFF66BB6A), 'end': Color(0xFF43A047)},
  {'key': 'yellow', 'start': Color(0xFFFFC107), 'end': Color(0xFFFF9800)},
];

const List<Map<String, String>> _periodPresets = [
  {'key': 'today', 'label': 'Aujourd\'hui'},
  {'key': '1week', 'label': '1 semaine'},
  {'key': 'tomorrow', 'label': 'Demain'},
  {'key': '1month', 'label': '1 mois'},
  {'key': '3months', 'label': '3 mois'},
  {'key': '6months', 'label': '6 mois'},
];

const List<Map<String, String>> _minOrderPresets = [
  {'label': 'Pas de minimum', 'value': ''},
  {'label': '20€', 'value': '20'},
  {'label': '30€', 'value': '30'},
  {'label': '50€', 'value': '50'},
  {'label': '75€', 'value': '75'},
  {'label': '100€', 'value': '100'},
];

const List<Map<String, String>> _maxDiscountPresets = [
  {'label': 'Pas de max', 'value': ''},
  {'label': '5€', 'value': '5'},
  {'label': '10€', 'value': '10'},
  {'label': '15€', 'value': '15'},
  {'label': '20€', 'value': '20'},
  {'label': '25€', 'value': '25'},
];

const List<Map<String, String>> _usageLimitOptions = [
  {'label': 'Illimité', 'value': ''},
  {'label': '1 par client', 'value': '1'},
  {'label': '2 par client', 'value': '2'},
  {'label': '5 par client', 'value': '5'},
];

const Map<String, List<String>> _timeSlots = {
  'PETIT DÉJEUNER': ['07:00', '07:30', '08:00', '08:30', '09:00', '09:30', '10:00', '10:30', '11:00'],
  'DÉJEUNER': ['11:30', '12:00', '12:30', '13:00', '13:30', '14:00', '14:30'],
  'GOÛTER': ['15:00', '15:30', '16:00', '16:30'],
  'DÎNER': ['17:00', '17:30', '18:00', '18:30', '19:00', '19:30', '20:00', '20:30', '21:00'],
  'LATE NIGHT': ['21:30', '22:00', '22:30', '23:00', '23:30'],
};

const List<String> _dayNames = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
const List<String> _monthNames = [
  'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
];

Map<String, DateTime> _getPresetDates(String key) {
  final now = DateTime.now();
  var start = DateTime(now.year, now.month, now.day);
  var end = DateTime(now.year, now.month, now.day);
  switch (key) {
    case 'today':
      break;
    case 'tomorrow':
      start = start.add(const Duration(days: 1));
      end = start;
      break;
    case '1week':
      end = end.add(const Duration(days: 7));
      break;
    case '1month':
      end = DateTime(end.year, end.month + 1, end.day);
      break;
    case '3months':
      end = DateTime(end.year, end.month + 3, end.day);
      break;
    case '6months':
      end = DateTime(end.year, end.month + 6, end.day);
      break;
  }
  return {'start': start, 'end': end};
}

String _formatDateFr(DateTime? d) {
  if (d == null) return '';
  return DateFormat('dd/MM/yyyy').format(d);
}

String _toDateStr(DateTime? d) {
  if (d == null) return '';
  return DateFormat('yyyy-MM-dd').format(d);
}

class OfferModal extends StatefulWidget {
  final Map<String, dynamic>? offer;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onClose;
  final List<Map<String, dynamic>> categoriesData;
  final List<Map<String, dynamic>> targetingOptions;
  final Set<String> enabledModes;

  const OfferModal({
    super.key,
    this.offer,
    required this.onSave,
    required this.onClose,
    required this.categoriesData,
    required this.targetingOptions,
    this.enabledModes = const {'reservation', 'a_emporter', 'livraison'},
  });

  @override
  State<OfferModal> createState() => _OfferModalState();
}

class _OfferModalState extends State<OfferModal> {
  int _currentStep = 0;

  late String _type;
  late int _value;
  late List<String> _categories;
  late List<String> _selectedItems;
  late List<String> _expandedCats;
  bool _showSuggestions = false;
  late List<String> _targetAudience;
  late List<String> _orderModesSelected;
  late String _color;
  String? _periodPreset;
  DateTime? _startDate;
  DateTime? _endDate;
  late bool _active;
  late String _minOrder;
  late String _maxDiscount;
  late String _usageLimit;
  late bool _promoCodeEnabled;
  late String _promoCode;
  late bool _firstOrderOnly;
  late bool _allTime;
  late List<String> _selectedSlots;
  String _minCovers = 'Aucun';

  bool _showCalendar = false;
  int _calMonth = DateTime.now().month - 1;
  int _calYear = DateTime.now().year;
  String _calSelecting = 'start';
  bool _showTimeSlots = false;

  bool get _isEdit => widget.offer?['id'] != null;

  @override
  void initState() {
    super.initState();
    final o = widget.offer;
    _type = (o?['type'] as String?) ?? 'pourcentage';
    _value = (o?['value'] as num?)?.toInt() ?? 15;
    _categories = List<String>.from(o?['categories'] ?? []);
    _selectedItems = List<String>.from(o?['selectedItems'] ?? []);
    _expandedCats = [];
    _targetAudience = List<String>.from(o?['targetAudience'] ?? ['tous']);
    _orderModesSelected = List<String>.from(o?['orderModes'] ?? ['reservation', 'livraison']);
    _color = (o?['color'] as String?) ?? 'orange';
    _periodPreset = o?['periodPreset'] as String?;
    _startDate = o?['startDate'] != null ? DateTime.tryParse(o!['startDate'].toString()) : null;
    _endDate = o?['endDate'] != null ? DateTime.tryParse(o!['endDate'].toString()) : null;
    _active = o?['active'] ?? true;
    _minOrder = o?['minOrder']?.toString() ?? '';
    _maxDiscount = o?['maxDiscount']?.toString() ?? '';
    _usageLimit = o?['usageLimit']?.toString() ?? '';
    _promoCodeEnabled = o?['promoCodeEnabled'] ?? false;
    _promoCode = (o?['promoCode'] as String?) ?? '';
    _firstOrderOnly = o?['firstOrderOnly'] ?? false;
    _allTime = o?['allTime'] ?? true;
    _selectedSlots = List<String>.from(o?['timeSlots'] ?? []);
    _minCovers = o?['minCovers']?.toString() ?? 'Aucun';
  }

  int get _targetCount {
    if (_targetAudience.contains('tous')) {
      final tousOpt = widget.targetingOptions.firstWhere(
        (t) => t['key'] == 'tous',
        orElse: () => {'count': 0},
      );
      return (tousOpt['count'] as int?) ?? 0;
    }
    return _targetAudience.fold<int>(0, (sum, key) {
      final opt = widget.targetingOptions.firstWhere(
        (t) => t['key'] == key,
        orElse: () => {'count': 0},
      );
      return sum + ((opt['count'] as int?) ?? 0);
    });
  }

  String get _catDisplay {
    if (_categories.isEmpty) return 'Toutes catégories';
    return _categories.map((c) {
      final cat = widget.categoriesData.firstWhere(
        (cd) => cd['key'] == c,
        orElse: () => {'label': c},
      );
      return cat['label'] as String;
    }).join(', ');
  }

  List<Map<String, dynamic>> get _smartSuggestions {
    final cats = widget.categoriesData;
    final suggestions = <Map<String, dynamic>>[];
    if (cats.isNotEmpty) {
      suggestions.add({
        'label': 'Sur toute la carte',
        'cats': cats.map((c) => c['key'] as String).toList(),
      });
    }
    for (final cat in cats) {
      suggestions.add({
        'label': 'Sur les ${cat['label']}',
        'cats': [cat['key'] as String],
      });
    }
    if (cats.length >= 2) {
      suggestions.add({
        'label': 'Sur les ${cats[0]['label']} et ${cats[1]['label']}',
        'cats': [cats[0]['key'] as String, cats[1]['key'] as String],
      });
    }
    if (cats.length >= 3) {
      suggestions.add({
        'label': 'Sur les ${cats[0]['label']}, ${cats[1]['label']} et ${cats[2]['label']}',
        'cats': [cats[0]['key'] as String, cats[1]['key'] as String, cats[2]['key'] as String],
      });
    }
    return suggestions;
  }

  List<int> get _presetValues => _type == 'pourcentage' ? _percentValues : _amountValues;
  String get _symbol => _type == 'pourcentage' ? '%' : '€';

  void _handleSave() {
    widget.onSave({
      ...(widget.offer ?? {}),
      'type': _type,
      'value': _value,
      'categories': _categories.isEmpty ? <String>[] : _categories,
      'selectedItems': _selectedItems,
      'targetAudience': _targetAudience,
      'orderModes': _orderModesSelected,
      'color': _color,
      'allTime': _startDate == null && _endDate == null && _allTime,
      'startDate': _startDate != null ? _toDateStr(_startDate) : null,
      'endDate': _endDate != null ? _toDateStr(_endDate) : null,
      'active': _active,
      'minOrder': _minOrder.isNotEmpty ? num.tryParse(_minOrder) : null,
      'maxDiscount': _maxDiscount.isNotEmpty ? num.tryParse(_maxDiscount) : null,
      'usageLimit': _usageLimit.isNotEmpty ? num.tryParse(_usageLimit) : null,
      'promoCodeEnabled': _promoCodeEnabled,
      'promoCode': _promoCode,
      'firstOrderOnly': _firstOrderOnly,
      'minCovers': _minCovers != 'Aucun' ? num.tryParse(_minCovers) : null,
      'timeSlots': _selectedSlots,
      'periodPreset': _periodPreset,
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmall = screenSize.width < 600;

    return Material(
      color: Colors.black54,
      child: GestureDetector(
        onTap: widget.onClose,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: isSmall ? screenSize.width * 0.95 : 520,
              constraints: BoxConstraints(
                maxHeight: screenSize.height * 0.9,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  _buildStepIndicator(),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: _buildStepContent(),
                    ),
                  ),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer, color: AppColors.accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _isEdit ? 'Modifier l\'offre' : 'Créer une offre promotionnelle',
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onClose,
            icon: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    const steps = ['Type', 'Catégories', 'Ciblage', 'Période', 'Conditions', 'Aperçu'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(steps.length, (i) {
          final isActive = i == _currentStep;
          final isDone = i < _currentStep;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? AppColors.accent
                        : isDone
                            ? AppColors.success
                            : AppColors.border,
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : Text(
                          '${i + 1}',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : AppColors.textTertiary,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps[i],
                  style: GoogleFonts.nunito(
                    fontSize: 9,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? AppColors.accent : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      case 3:
        return _buildStep4();
      case 4:
        return _buildStep5();
      case 5:
        return _buildStep6();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('TYPE DE RÉDUCTION', required: true),
        const SizedBox(height: 10),
        ...List.generate(_reductionTypes.length, (i) {
          final rt = _reductionTypes[i];
          final isSelected = _type == rt['key'];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildTypeCard(
              icon: rt['icon'] as IconData,
              label: rt['label'] as String,
              sub: rt['sub'] as String,
              isSelected: isSelected,
              onTap: () => setState(() => _type = rt['key'] as String),
            ),
          );
        }),
        if (_type != 'gratuit') ...[
          const SizedBox(height: 20),
          _sectionLabel('VALEUR DE LA RÉDUCTION', required: true),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetValues.map((v) {
              final isSelected = _value == v;
              return GestureDetector(
                onTap: () => setState(() => _value = v),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.accent : AppColors.surface,
                    border: Border.all(
                      color: isSelected ? AppColors.accent : AppColors.border,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '-$v$_symbol',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Personnalisé :',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                height: 40,
                child: TextField(
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.nunito(fontSize: 14),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    suffixText: _symbol,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    if (parsed != null) setState(() => _value = parsed);
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTypeCard({
    required IconData icon,
    required String label,
    required String sub,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent.withValues(alpha: 0.08) : AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent.withValues(alpha: 0.15) : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: isSelected ? AppColors.accent : AppColors.textSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.accent : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    sub,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.accent, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    final allCategories = _categories.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('PÉRIMÈTRE DE LA RÉDUCTION'),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => setState(() => _showSuggestions = !_showSuggestions),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Suggestions intelligentes',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  _showSuggestions ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        if (_showSuggestions) ...[
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: _smartSuggestions.map((s) {
                final cats = (s['cats'] as List).cast<String>();
                final catLabels = cats.map((c) {
                  final cat = widget.categoriesData.firstWhere(
                    (cd) => cd['key'] == c,
                    orElse: () => {'label': c},
                  );
                  return cat['label'] as String;
                }).join(', ');
                return InkWell(
                  onTap: () => setState(() {
                    _categories = List<String>.from(cats);
                    _selectedItems = [];
                    _showSuggestions = false;
                  }),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s['label'] as String,
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          catLabels,
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.categoriesData.map((cat) {
            final key = cat['key'] as String;
            final isSelected = _categories.contains(key);
            return GestureDetector(
              onTap: () => setState(() {
                if (isSelected) {
                  _categories.remove(key);
                } else {
                  _categories.add(key);
                }
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  cat['label'] as String,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        ...widget.categoriesData
            .where((c) => _categories.contains(c['key']) || allCategories)
            .map((cat) => _buildCategoryExpandGroup(cat)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sélection actuelle',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${allCategories ? 'Toutes catégories' : '${_categories.length} catégorie(s)'}${_selectedItems.isNotEmpty ? ' · ${_selectedItems.length} plat(s) spécifique(s)' : ''}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryExpandGroup(Map<String, dynamic> cat) {
    final key = cat['key'] as String;
    final items = (cat['items'] as List).cast<Map<String, dynamic>>();
    final isExpanded = _expandedCats.contains(key);

    return Column(
      children: [
        InkWell(
          onTap: () => setState(() {
            if (isExpanded) {
              _expandedCats.remove(key);
            } else {
              _expandedCats.add(key);
            }
          }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  isExpanded ? Icons.expand_more : Icons.chevron_right,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  cat['label'] as String,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${items.length} plats',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          ...items.map((item) {
            final itemId = item['id'] as String;
            final isChecked = _selectedItems.contains(itemId);
            return InkWell(
              onTap: () => setState(() {
                if (isChecked) {
                  _selectedItems.remove(itemId);
                } else {
                  _selectedItems.add(itemId);
                }
              }),
              child: Padding(
                padding: const EdgeInsets.only(left: 28, top: 6, bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: isChecked,
                        onChanged: (_) => setState(() {
                          if (isChecked) {
                            _selectedItems.remove(itemId);
                          } else {
                            _selectedItems.add(itemId);
                          }
                        }),
                        activeColor: AppColors.accent,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['name'] as String,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${(item['price'] as num).toStringAsFixed(2)}€',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('TYPOLOGIE DE CLIENTS (MULTICHOIX)'),
        const SizedBox(height: 10),
        ...widget.targetingOptions.map((t) {
          final key = t['key'] as String;
          final isSelected = _targetAudience.contains(key);
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => setState(() {
                if (key == 'tous') {
                  _targetAudience = ['tous'];
                } else {
                  final next = _targetAudience.where((k) => k != 'tous').toList();
                  if (next.contains(key)) {
                    next.remove(key);
                    _targetAudience = next.isEmpty ? ['tous'] : next;
                  } else {
                    next.add(key);
                    _targetAudience = next;
                  }
                }
              }),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.08) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: isSelected,
                        onChanged: (_) {},
                        activeColor: AppColors.accent,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(t['emoji'] as String, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t['label'] as String,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '(${t['count']} pers.)',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Text(
                'Total : ',
                style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
              ),
              Text(
                '$_targetCount clients ciblés',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _sectionLabel('MODES DE COMMANDE'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _orderModes.where((m) {
            final key = m['key']!;
            if (key == 'reservation' || key == 'qrcode') return widget.enabledModes.contains('reservation');
            if (key == 'emporter') return widget.enabledModes.contains('a_emporter');
            if (key == 'livraison') return widget.enabledModes.contains('livraison');
            return true;
          }).map((m) {
            final key = m['key']!;
            final isSelected = _orderModesSelected.contains(key);
            return GestureDetector(
              onTap: () => setState(() {
                if (isSelected) {
                  _orderModesSelected.remove(key);
                } else {
                  _orderModesSelected.add(key);
                }
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(m['emoji']!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      m['label']!,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppColors.accent : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('PÉRIODE DE VALIDITÉ'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _periodPresets.map((p) {
            final isSelected = _periodPreset == p['key'];
            return GestureDetector(
              onTap: () => setState(() {
                _periodPreset = p['key'];
                _allTime = false;
                final dates = _getPresetDates(p['key']!);
                _startDate = dates['start'];
                _endDate = dates['end'];
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  p['label']!,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _showCalendar = true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  _startDate != null && _endDate != null
                      ? 'Du ${_formatDateFr(_startDate)} au ${_formatDateFr(_endDate)}'
                      : 'Du XX/XX/XXXX au XX/XX/XXXX',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: _startDate != null ? AppColors.textPrimary : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => setState(() {
            _allTime = true;
            _startDate = null;
            _endDate = null;
            _periodPreset = null;
          }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: (_allTime && _startDate == null)
                  ? AppColors.accent.withValues(alpha: 0.1)
                  : AppColors.surface,
              border: Border.all(
                color: (_allTime && _startDate == null) ? AppColors.accent : AppColors.border,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Tout le temps par défaut',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: (_allTime && _startDate == null) ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _showTimeSlots = true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  'Tranches horaires',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_selectedSlots.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_selectedSlots.length}',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_showCalendar) _buildCalendarPopup(),
        if (_showTimeSlots) _buildTimeSlotsPopup(),
      ],
    );
  }

  Widget _buildStep5() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('MIN. COMMANDE'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _minOrderPresets.map((p) {
            final isSelected = _minOrder == p['value'];
            return GestureDetector(
              onTap: () => setState(() => _minOrder = p['value']!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  p['label']!,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        _sectionLabel('MAX. RÉDUCTION'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _maxDiscountPresets.map((p) {
            final isSelected = _maxDiscount == p['value'];
            return GestureDetector(
              onTap: () => setState(() => _maxDiscount = p['value']!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  p['label']!,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        _sectionLabel('LIMITE D\'UTILISATION'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _usageLimitOptions.map((p) {
            final isSelected = _usageLimit == p['value'];
            return GestureDetector(
              onTap: () => setState(() => _usageLimit = p['value']!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent.withValues(alpha: 0.1) : AppColors.surface,
                  border: Border.all(
                    color: isSelected ? AppColors.accent : AppColors.border,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  p['label']!,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.accent : AppColors.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        _sectionLabel('CODE PROMO'),
        const SizedBox(height: 10),
        Row(
          children: [
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _promoCodeEnabled,
                onChanged: (v) => setState(() => _promoCodeEnabled = v),
                activeColor: AppColors.accent,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _promoCodeEnabled ? 'Activé' : 'Désactivé',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        if (_promoCodeEnabled) ...[
          const SizedBox(height: 8),
          TextField(
            style: GoogleFonts.nunito(fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Entrez le code promo',
              hintStyle: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onChanged: (v) => setState(() => _promoCode = v),
            controller: TextEditingController(text: _promoCode)
              ..selection = TextSelection.collapsed(offset: _promoCode.length),
          ),
        ],
        const SizedBox(height: 20),
        _sectionLabel('PREMIÈRE COMMANDE UNIQUEMENT'),
        const SizedBox(height: 10),
        Row(
          children: [
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _firstOrderOnly,
                onChanged: (v) => setState(() => _firstOrderOnly = v),
                activeColor: AppColors.accent,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _firstOrderOnly ? 'Oui' : 'Non',
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep6() {
    final colorObj = _colors.firstWhere(
      (c) => c['key'] == _color,
      orElse: () => _colors[0],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('COULEUR'),
        const SizedBox(height: 10),
        Row(
          children: _colors.map((c) {
            final key = c['key'] as String;
            final isSelected = _color == key;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => setState(() => _color = key),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [c['start'] as Color, c['end'] as Color],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: isSelected
                        ? Border.all(color: AppColors.textPrimary, width: 2.5)
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        _sectionLabel('APERÇU'),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colorObj['start'] as Color, colorObj['end'] as Color],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _type == 'gratuit' ? '1 acheté\n= 1 offert' : '-$_value$_symbol',
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _catDisplay,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              if (_minOrder.isNotEmpty || _minCovers != 'Aucun') ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (_minOrder.isNotEmpty)
                      Text(
                        'Min. ${_minOrder}€',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    if (_minOrder.isNotEmpty && _minCovers != 'Aucun')
                      const SizedBox(width: 12),
                    if (_minCovers != 'Aucun')
                      Text(
                        'Min. $_minCovers couverts',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              ],
              if (_endDate != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Jusqu\'au ${_formatDateFr(_endDate)}',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _active
                      ? Colors.green.withValues(alpha: 0.3)
                      : Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _active ? 'Active' : 'Inactive',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildKpiCard(Icons.people, '~$_targetCount', 'Clients ciblés'),
            const SizedBox(width: 8),
            _buildKpiCard(Icons.trending_up, '+30%', 'Impact estimé'),
            const SizedBox(width: 8),
            _buildKpiCard(Icons.gps_fixed, 'x2.3', 'ROI prévu'),
          ],
        ),
        const SizedBox(height: 20),
        _sectionLabel('STATUT DE L\'OFFRE'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _active
                ? AppColors.success.withValues(alpha: 0.06)
                : AppColors.background,
            border: Border.all(
              color: _active ? AppColors.success : AppColors.border,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: _active ? AppColors.success : AppColors.textTertiary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Offre ${_active ? 'active' : 'inactive'}',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: _active,
                      onChanged: (v) => setState(() => _active = v),
                      activeColor: AppColors.success,
                    ),
                  ),
                ],
              ),
              Text(
                _active ? 'Visible par vos clients' : 'Non visible par vos clients',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.accent),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final isLastStep = _currentStep == 5;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Retour',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: TextButton(
                onPressed: widget.onClose,
                child: Text(
                  AppTranslations.get('cancel'),
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: isLastStep
                  ? _handleSave
                  : () => setState(() => _currentStep++),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastStep ? AppColors.success : AppColors.accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLastStep) ...[
                    const Icon(Icons.check, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    isLastStep
                        ? (_isEdit ? 'Mettre à jour' : 'Créer l\'offre')
                        : 'Suivant',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarPopup() {
    final daysInMonth = DateTime(_calYear, _calMonth + 2, 0).day;
    final firstDayWeekday = DateTime(_calYear, _calMonth + 1, 1).weekday;
    final firstDay = firstDayWeekday == 7 ? 6 : firstDayWeekday - 1;

    final calendarDays = <int?>[];
    for (var i = 0; i < firstDay; i++) {
      calendarDays.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      calendarDays.add(d);
    }

    bool isInRange(int? day) {
      if (day == null || _startDate == null || _endDate == null) return false;
      final d = DateTime(_calYear, _calMonth + 1, day);
      return d.isAfter(_startDate!) && d.isBefore(_endDate!);
    }

    bool isStartDay(int? day) {
      if (day == null || _startDate == null) return false;
      final d = DateTime(_calYear, _calMonth + 1, day);
      return d.year == _startDate!.year && d.month == _startDate!.month && d.day == _startDate!.day;
    }

    bool isEndDay(int? day) {
      if (day == null || _endDate == null) return false;
      final d = DateTime(_calYear, _calMonth + 1, day);
      return d.year == _endDate!.year && d.month == _endDate!.month && d.day == _endDate!.day;
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sélectionner une période',
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showCalendar = false),
                icon: const Icon(Icons.close, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _calSelecting == 'start'
                        ? AppColors.accent.withValues(alpha: 0.1)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _calSelecting == 'start' ? AppColors.accent : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Début',
                        style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                      ),
                      Text(
                        _startDate != null ? _formatDateFr(_startDate) : '--/--/----',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '→',
                  style: GoogleFonts.nunito(fontSize: 16, color: AppColors.textTertiary),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _calSelecting == 'end'
                        ? AppColors.accent.withValues(alpha: 0.1)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _calSelecting == 'end' ? AppColors.accent : AppColors.border,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Fin',
                        style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                      ),
                      Text(
                        _endDate != null ? _formatDateFr(_endDate) : '--/--/----',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() {
                  if (_calMonth == 0) {
                    _calMonth = 11;
                    _calYear--;
                  } else {
                    _calMonth--;
                  }
                }),
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              Text(
                '${_monthNames[_calMonth]} $_calYear',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  if (_calMonth == 11) {
                    _calMonth = 0;
                    _calYear++;
                  } else {
                    _calMonth++;
                  }
                }),
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: [
              ..._dayNames.map((d) => Center(
                    child: Text(
                      d,
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  )),
              ...calendarDays.map((day) {
                if (day == null) return const SizedBox.shrink();
                final isStart = isStartDay(day);
                final isEnd = isEndDay(day);
                final inRange = isInRange(day);
                return GestureDetector(
                  onTap: () => setState(() {
                    final date = DateTime(_calYear, _calMonth + 1, day);
                    if (_calSelecting == 'start') {
                      _startDate = date;
                      _endDate = null;
                      _calSelecting = 'end';
                    } else {
                      if (date.isBefore(_startDate!)) {
                        _endDate = _startDate;
                        _startDate = date;
                      } else {
                        _endDate = date;
                      }
                      _calSelecting = 'start';
                    }
                    _periodPreset = null;
                    _allTime = false;
                  }),
                  child: Container(
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: (isStart || isEnd)
                          ? AppColors.accent
                          : inRange
                              ? AppColors.accent.withValues(alpha: 0.15)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$day',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: (isStart || isEnd) ? FontWeight.w700 : FontWeight.w500,
                        color: (isStart || isEnd) ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _showCalendar = false),
                child: Text(
                  AppTranslations.get('cancel'),
                  style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => _showCalendar = false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                ),
                child: Text(
                  'Valider',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotsPopup() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tranches horaires',
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showTimeSlots = false),
                icon: const Icon(Icons.close, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _selectedSlots = _timeSlots.values.expand((s) => s).toList();
                }),
                child: Text(
                  'Tout sélectionner',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => setState(() => _selectedSlots = []),
                child: Text(
                  'Tout effacer',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${_selectedSlots.length} créneau(x)',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._timeSlots.entries.map((entry) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(
                      entry.key,
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: entry.value.map((slot) {
                      final isSelected = _selectedSlots.contains(slot);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (isSelected) {
                            _selectedSlots.remove(slot);
                          } else {
                            _selectedSlots.add(slot);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.accent : AppColors.surface,
                            border: Border.all(
                              color: isSelected ? AppColors.accent : AppColors.border,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            slot,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              )),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => setState(() => _showTimeSlots = false),
                child: Text(
                  AppTranslations.get('cancel'),
                  style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => setState(() => _showTimeSlots = false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                ),
                child: Text(
                  'Valider (${_selectedSlots.length})',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, {bool required = false}) {
    if (required) {
      return RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.nunito(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
          ),
          children: const [TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700))],
        ),
      );
    }
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }
}
