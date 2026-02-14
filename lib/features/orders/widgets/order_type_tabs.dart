import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/translations.dart';
import '../../../config/theme.dart';

class OrderTypeTabs extends StatefulWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  final Map<String, int> counts;
  final Map<String, int> activeCounts;
  final String selectedDate;
  final ValueChanged<String> onDateChanged;
  final String selectedTime;
  final ValueChanged<String> onTimeChanged;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onExport;
  final VoidCallback? onViewFloorPlan;
  final String? subStatusLabel;
  final List<(String, String)> subStatusOptions;
  final ValueChanged<String>? onSubStatusChanged;
  final String apiStatus;
  final DateTime? customDate;
  final ValueChanged<DateTime?>? onCustomDateChanged;
  final List<String>? enabledTypes;

  const OrderTypeTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    this.counts = const {},
    this.activeCounts = const {},
    this.selectedDate = 'all',
    required this.onDateChanged,
    this.selectedTime = 'all',
    required this.onTimeChanged,
    this.searchQuery = '',
    required this.onSearchChanged,
    this.onExport,
    this.onViewFloorPlan,
    this.subStatusLabel,
    this.subStatusOptions = const [],
    this.onSubStatusChanged,
    this.apiStatus = 'connected',
    this.customDate,
    this.onCustomDateChanged,
    this.enabledTypes,
  });

  static List<(String, String, IconData)> get _typeOptions => [
    ('livraison', AppTranslations.get('delivery'), Icons.delivery_dining),
    ('emporter', AppTranslations.get('takeaway'), Icons.shopping_bag_outlined),
    ('reservation', AppTranslations.get('reservation'), Icons.calendar_today),
  ];

  static List<(String, String)> get _dateOptionsLivraisonEmporter => [
    ('aujourd_hui', AppTranslations.get('today')),
    ('demain', AppTranslations.get('tomorrow')),
    ('apres_demain', AppTranslations.get('day_after_tomorrow')),
  ];

  static List<(String, String)> get _dateOptionsReservation => [
    ('all', AppTranslations.get('all_dates')),
    ('aujourd_hui', AppTranslations.get('today')),
    ('demain', AppTranslations.get('tomorrow')),
    ('apres_demain', AppTranslations.get('day_after_tomorrow')),
    ('cette_semaine', AppTranslations.get('this_week')),
    ('ce_mois', AppTranslations.get('this_month')),
    ('3_mois', AppTranslations.get('upcoming_3_months')),
    ('custom', AppTranslations.get('custom_date')),
  ];

  static List<(String, String)> getDateOptions(String orderType) {
    if (orderType == 'reservation') {
      return _dateOptionsReservation;
    }
    return _dateOptionsLivraisonEmporter;
  }

  static List<(String, String)> generateTimeSlots() {
    final slots = <(String, String)>[
      ('all', AppTranslations.get('all_hours')),
      ('maintenant', AppTranslations.get('now')),
    ];

    for (int h = 0; h < 24; h++) {
      for (int m = 0; m < 60; m += 30) {
        final hStr = h.toString().padLeft(2, '0');
        final mStr = m.toString().padLeft(2, '0');
        final endM = (m + 30) % 60;
        final endH = m + 30 >= 60 ? h + 1 : h;
        if (endH >= 24) continue;
        final endHStr = endH.toString().padLeft(2, '0');
        final endMStr = endM.toString().padLeft(2, '0');
        slots.add(('slot_${hStr}${mStr}', '$hStr:$mStr - $endHStr:$endMStr'));
      }
    }
    return slots;
  }

  @override
  State<OrderTypeTabs> createState() => _OrderTypeTabsState();
}

class _OrderTypeTabsState extends State<OrderTypeTabs> {
  late final List<(String, String)> _timeSlots;

  @override
  void initState() {
    super.initState();
    _timeSlots = OrderTypeTabs.generateTimeSlots();
  }

  String _getDateLabel() {
    if (widget.selectedDate == 'custom' && widget.customDate != null) {
      return DateFormat('dd MMM yyyy', 'fr_FR').format(widget.customDate!);
    }
    final dateOptions = OrderTypeTabs.getDateOptions(widget.selected);
    return dateOptions.firstWhere(
      (o) => o.$1 == widget.selectedDate,
      orElse: () => dateOptions.first,
    ).$2;
  }

  String _getTimeLabel() {
    if (widget.selectedTime == 'maintenant') return AppTranslations.get('now');
    return _timeSlots.firstWhere(
      (o) => o.$1 == widget.selectedTime,
      orElse: () => _timeSlots.first,
    ).$2;
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.customDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      widget.onCustomDateChanged?.call(picked);
      widget.onDateChanged('custom');
    }
  }

  void _handleDateSelection(String value) {
    if (value == 'custom') {
      _pickCustomDate();
    } else {
      widget.onCustomDateChanged?.call(null);
      widget.onDateChanged(value);
    }
  }

  bool _isDateOptionAvailableForCurrentType(String dateOption) {
    final availableOptions = OrderTypeTabs.getDateOptions(widget.selected);
    return availableOptions.any((o) => o.$1 == dateOption);
  }

  void _validateAndResetDateIfNeeded() {
    // If the current selected date is not available for the new order type, reset it
    if (!_isDateOptionAvailableForCurrentType(widget.selectedDate)) {
      final availableOptions = OrderTypeTabs.getDateOptions(widget.selected);
      widget.onCustomDateChanged?.call(null);
      widget.onDateChanged(availableOptions.first.$1);
    }
  }

  @override
  void didUpdateWidget(OrderTypeTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    // When the selected order type changes, validate the selected date
    if (oldWidget.selected != widget.selected) {
      _validateAndResetDateIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTypeTabs(),
        const SizedBox(height: 12),
        _buildFiltersRow(),
      ],
    );
  }

  Widget _buildTypeTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: OrderTypeTabs._typeOptions.where((t) {
                if (widget.enabledTypes == null || widget.enabledTypes!.isEmpty) return true;
                return widget.enabledTypes!.contains(t.$1);
              }).map((t) {
                final isSelected = widget.selected == t.$1;
                final count = widget.counts[t.$1] ?? 0;
                final activeCount = widget.activeCounts[t.$1] ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => widget.onChanged(t.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected ? null : Border.all(color: Colors.transparent),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.$2,
                            style: GoogleFonts.nunito(
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          if (count > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.3)
                                    : AppColors.textSecondary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          if (activeCount > 0) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.5)
                                    : AppColors.accent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$activeCount',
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
                );
              }).toList(),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.apiStatus == 'connected' ? AppColors.success : AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.apiStatus == 'connected' ? AppTranslations.get('api_connected') : AppTranslations.get('api_error'),
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: widget.apiStatus == 'connected' ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.onExport != null) ...[
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: widget.onExport,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.download, size: 13, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        AppTranslations.get('export_order_history'),
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersRow() {
    final dateLabel = _getDateLabel();
    final timeLabel = _getTimeLabel();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (widget.subStatusOptions.isNotEmpty && widget.onSubStatusChanged != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _FilterDropdown(
                  label: widget.subStatusLabel ?? widget.subStatusOptions.first.$2,
                  items: widget.subStatusOptions.map((o) => PopupMenuItem<String>(
                    value: o.$1,
                    child: Text(
                      o.$2,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  )).toList(),
                  onSelected: widget.onSubStatusChanged!,
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterDropdown(
                label: dateLabel,
                items: OrderTypeTabs.getDateOptions(widget.selected).map((o) => PopupMenuItem<String>(
                  value: o.$1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (o.$1 == 'custom') ...[
                        const Icon(Icons.calendar_month, size: 16, color: AppColors.accent),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        o.$2,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: widget.selectedDate == o.$1 ? FontWeight.w700 : FontWeight.w400,
                          color: widget.selectedDate == o.$1 ? AppColors.accent : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
                onSelected: _handleDateSelection,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _TimeFilterDropdown(
                label: timeLabel,
                selectedTime: widget.selectedTime,
                timeSlots: _timeSlots,
                onSelected: widget.onTimeChanged,
              ),
            ),
            if (widget.onViewFloorPlan != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: widget.onViewFloorPlan,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.table_restaurant, size: 15, color: AppColors.textPrimary),
                        const SizedBox(width: 6),
                        Text(
                          AppTranslations.get('view_floor_plan'),
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            SizedBox(
              width: 280,
              height: 38,
              child: TextField(
                controller: TextEditingController(text: widget.searchQuery),
                onChanged: widget.onSearchChanged,
                style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: AppTranslations.get('search_order_alt'),
                  hintStyle: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary),
                  prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.textTertiary),
                  prefixIconConstraints: const BoxConstraints(minWidth: 36),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String label;
  final List<PopupMenuItem<String>> items;
  final ValueChanged<String> onSelected;

  const _FilterDropdown({
    required this.label,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (_) => items,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _TimeFilterDropdown extends StatelessWidget {
  final String label;
  final String selectedTime;
  final List<(String, String)> timeSlots;
  final ValueChanged<String> onSelected;

  const _TimeFilterDropdown({
    required this.label,
    required this.selectedTime,
    required this.timeSlots,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showTimeModal(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showTimeModal(BuildContext context) {
    final services = <String, List<(String, String)>>{
      AppTranslations.get('now'): [('maintenant', AppTranslations.get('now'))],
      AppTranslations.get('breakfast'): [],
      AppTranslations.get('lunch'): [],
      'Happy Hour': [],
      AppTranslations.get('dinner'): [],
      'Late Night': [],
    };

    for (final slot in timeSlots) {
      if (slot.$1 == 'all' || slot.$1 == 'maintenant') continue;
      final time = slot.$1.replaceFirst('slot_', '');
      final hour = int.tryParse(time.substring(0, 2)) ?? 0;
      final min = int.tryParse(time.substring(2, 4)) ?? 0;
      final totalMin = hour * 60 + min;

      if (totalMin < 660) {
        services[AppTranslations.get('breakfast')]!.add(slot);
      } else if (totalMin < 960) {
        services[AppTranslations.get('lunch')]!.add(slot);
      } else if (totalMin < 1080) {
        services['Happy Hour']!.add(slot);
      } else if (totalMin < 1290) {
        services[AppTranslations.get('dinner')]!.add(slot);
      } else {
        services['Late Night']!.add(slot);
      }
    }

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Text(
                        AppTranslations.get('custom_time'),
                        style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          onSelected('all');
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          AppTranslations.get('all_hours'),
                          style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: services.entries.where((e) => e.value.isNotEmpty).map((entry) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              entry.key.toUpperCase(),
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: entry.value.map((slot) {
                              final isSelected = selectedTime == slot.$1;
                              final isMaintenant = slot.$1 == 'maintenant';
                              return GestureDetector(
                                onTap: () {
                                  onSelected(slot.$1);
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.accent
                                        : isMaintenant
                                            ? const Color(0xFFFFF3E0)
                                            : Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.accent
                                          : isMaintenant
                                              ? AppColors.accent.withValues(alpha: 0.4)
                                              : AppColors.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isMaintenant)
                                        Padding(
                                          padding: const EdgeInsets.only(right: 6),
                                          child: Icon(Icons.access_time, size: 14, color: isSelected ? Colors.white : AppColors.accent),
                                        ),
                                      Text(
                                        slot.$2,
                                        style: GoogleFonts.nunito(
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                          color: isSelected ? Colors.white : AppColors.textPrimary,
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
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
