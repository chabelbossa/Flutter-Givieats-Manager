import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../data/tables.dart';

Map<String, dynamic>? _getServiceTimerInfo(DateTime? startedAt, {int durationMin = 45, int extraMin = 0}) {
  if (startedAt == null) return null;
  final clampedExtraMin = extraMin.clamp(0, 30);
  final totalDuration = (durationMin + clampedExtraMin) * 60;
  final elapsed = DateTime.now().difference(startedAt).inSeconds;
  final remaining = totalDuration - elapsed;
  final elapsedMin = elapsed ~/ 60;
  final isNearEnd = remaining <= 10 * 60 && remaining > 0;
  final isOvertime = remaining <= 0;
  final extensionCount = (clampedExtraMin / 15).floor();
  final canExtend = extensionCount < 2;
  final hasReachedBaseDuration = elapsedMin >= durationMin;
  Color color = const Color(0xFF22C55E);
  if (elapsedMin >= 45 || isOvertime) {
    color = const Color(0xFFEF4444);
  } else if (elapsedMin >= 30 || isNearEnd) {
    color = const Color(0xFFFF9800);
  }
  final displayMin = elapsed ~/ 60;
  final displaySec = elapsed % 60;
  final display = '${displayMin.toString().padLeft(2, '0')}:${displaySec.toString().padLeft(2, '0')}';
  return {
    'elapsed': elapsed,
    'remaining': remaining,
    'isNearEnd': isNearEnd,
    'isOvertime': isOvertime,
    'color': color,
    'display': display,
    'totalDuration': totalDuration,
    'canExtend': canExtend,
    'hasReachedBaseDuration': hasReachedBaseDuration,
  };
}

String _formatDateDisplay(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return 'Choisir la tranche de date';
  try {
    final parts = dateStr.split('-');
    final day = int.parse(parts[2]);
    final month = int.parse(parts[1]);
    final months = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
    return '$day ${months[month - 1]} ${parts[0]}';
  } catch (_) {
    return dateStr;
  }
}

String _getTodayStr() {
  final d = DateTime.now();
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String _getCurrentTimeSlot() {
  final d = DateTime.now();
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute < 30 ? '00' : '30';
  return '$h:$m';
}

class TableActionPopup extends StatefulWidget {
  final FloorTable table;
  final VoidCallback onClose;
  final Function(String action, dynamic tableOrData) onAction;
  final Map<String, int>? tableColors;
  final Map<String, int>? pinColors;
  final bool assignMode;
  final Map<String, dynamic>? assignOrder;
  final List<Map<String, dynamic>>? orders;
  final String? planDateFilter;
  final String? planTimeFilter;
  final Function(String orderId)? onOpenOrderModal;

  const TableActionPopup({
    super.key,
    required this.table,
    required this.onClose,
    required this.onAction,
    this.tableColors,
    this.pinColors,
    this.assignMode = false,
    this.assignOrder,
    this.orders,
    this.planDateFilter,
    this.planTimeFilter,
    this.onOpenOrderModal,
  });

  @override
  State<TableActionPopup> createState() => _TableActionPopupState();
}

class _TableActionPopupState extends State<TableActionPopup> {
  static const _purple = Color(0xFF700CBF);
  static const _orange = Color(0xFFFF9800);

  Timer? _timer;
  bool _showBlockForm = false;
  late int _assignConvives;

  @override
  void initState() {
    super.initState();
    _showBlockForm = widget.table.tableState == 'bloquee';
    final orderConvives = (widget.assignOrder?['nombrePersonnes'] as int?) ?? 1;
    _assignConvives = min(orderConvives, widget.table.capacity);
    if (widget.table.serviceStartedAt != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isDisponible => widget.table.tableState == 'disponible';
  bool get _isBloquee => widget.table.tableState == 'bloquee';
  bool get _isReservee => widget.table.pinStatus == 'reservee';
  bool get _isOccupee => widget.table.pinStatus == 'occupee';
  bool get _isLibre => widget.table.pinStatus == 'libre';
  bool get _isLibreBientot => widget.table.pinStatus == 'libre_bientot';
  bool get _hasOrder => widget.table.assignedOrderId != null;

  Map<String, dynamic>? get _linkedOrder {
    if (!_hasOrder || widget.orders == null) return null;
    try {
      return widget.orders!.firstWhere((o) => o['id'] == widget.table.assignedOrderId);
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> get _groupMembers {
    final lo = _linkedOrder;
    if (lo == null || lo['groupId'] == null || widget.orders == null) return [];
    return widget.orders!.where((o) => o['groupId'] == lo['groupId']).toList();
  }

  bool get _canAssign {
    return widget.assignMode && (_isDisponible || _isLibreBientot) && widget.table.pinStatus != 'bloquee';
  }

  bool get _capacityOk {
    if (!widget.assignMode || widget.assignOrder == null) return true;
    final orderConvives = (widget.assignOrder!['nombrePersonnes'] as int?) ?? 1;
    return orderConvives <= widget.table.capacity + 1;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.table;
    final stateInfo = tableStates[t.tableState];
    final stateLabel = stateInfo?['label'] as String? ?? t.tableState;
    final stateColorVal = widget.tableColors?[t.tableState] ?? stateInfo?['color'] as int? ?? 0xFF999999;
    final stateColor = Color(stateColorVal);

    final pinInfo = pinStatuses[t.pinStatus];
    final pinLabel = pinInfo?['label'] as String? ?? t.pinStatus;
    final pinColorVal = widget.pinColors?[t.pinStatus] ?? pinInfo?['color'] as int? ?? 0xFF999999;
    final pinColor = Color(pinColorVal);

    final titleState = _isBloquee ? 'DEBLOQUER' : stateLabel;
    final titleStateColor = _isBloquee ? const Color(0xFF333333) : stateColor;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: GoogleFonts.nunito(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A2E),
                      ),
                      children: [
                        TextSpan(text: 'TABLE ${t.number} ('),
                        TextSpan(text: titleState, style: TextStyle(color: titleStateColor, fontWeight: FontWeight.w700)),
                        const TextSpan(text: ' - '),
                        TextSpan(text: pinLabel, style: TextStyle(color: pinColor, fontWeight: FontWeight.w700)),
                        const TextSpan(text: ')'),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!widget.assignMode && _isDisponible && _isLibre && !_showBlockForm && !_isBloquee)
                    _buildSimpleActions(),
                  if (!widget.assignMode && _showBlockForm && !_isReservee && !_isOccupee)
                    _BlockTableForm(
                      table: t,
                      onAction: widget.onAction,
                      onClose: widget.onClose,
                      isBlocked: _isBloquee,
                      planDateFilter: widget.planDateFilter,
                      planTimeFilter: widget.planTimeFilter,
                    ),
                  if (!widget.assignMode && _isBloquee && !_showBlockForm)
                    _buildUnblockButton(),
                  if ((_hasOrder || t.manualReservation != null) && t.assignedClient != null && (_isReservee || _isOccupee || _isLibreBientot))
                    _buildReservationInfo(t, pinColor),
                  _buildActionsSection(t),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleActions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _showBlockForm = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Text(AppTranslations.get('block_table')),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => widget.onAction('reserve_manual', widget.table),
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Text(AppTranslations.get('reserve_manually')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnblockButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => setState(() => _showBlockForm = true),
          style: ElevatedButton.styleFrom(
            backgroundColor: _orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
            textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          child: const Text('Débloquer la table'),
        ),
      ),
    );
  }

  Widget _buildReservationInfo(FloorTable t, Color pinColor) {
    final members = _groupMembers;
    final hasGroup = members.length > 1;

    final timerInfo = _getServiceTimerInfo(
      t.serviceStartedAt,
      durationMin: t.serviceDurationMin ?? 45,
      extraMin: t.serviceExtraMin ?? 0,
    );
    final hasReachedBaseDuration = timerInfo?['hasReachedBaseDuration'] as bool? ?? false;
    final elapsedMin = timerInfo != null ? (timerInfo['elapsed'] as int) ~/ 60 : 0;
    final show45minNotif = hasReachedBaseDuration || elapsedMin >= 45;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          ...(hasGroup
              ? members.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final member = entry.value;
                  return _buildGuestRow(
                    clientName: member['client'] as String? ?? '?',
                    role: (member['groupRole'] == 'hote') ? 'Hôte' : 'Guest',
                    orderId: member['id'] as String?,
                    orderNumber: member['numeroCommande']?.toString(),
                    showTimer: idx == 0,
                    showPlus15: idx == 0,
                    table: t,
                    isFirst: idx == 0,
                  );
                }).toList()
              : [
                  _buildGuestRow(
                    clientName: t.assignedClient ?? '?',
                    role: t.assignedRole == 'hote' ? 'Hôte' : t.assignedRole == 'guest' ? 'Guest' : null,
                    orderId: _linkedOrder?['id'] as String?,
                    orderNumber: _linkedOrder?['numeroCommande']?.toString(),
                    manualReservation: !_hasOrder ? t.manualReservation : null,
                    showTimer: true,
                    showPlus15: true,
                    table: t,
                    isFirst: true,
                  ),
                ]),
          if (show45minNotif && t.serviceStartedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFEF4444)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Cela fait 45 min que le client est sur la table',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFEF4444),
                        ),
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

  Widget _buildGuestRow({
    required String clientName,
    String? role,
    String? orderId,
    String? orderNumber,
    Map<String, dynamic>? manualReservation,
    required bool showTimer,
    required bool showPlus15,
    required FloorTable table,
    required bool isFirst,
  }) {
    final timerInfo = showTimer ? _getServiceTimerInfo(
      table.serviceStartedAt,
      durationMin: table.serviceDurationMin ?? 45,
      extraMin: table.serviceExtraMin ?? 0,
    ) : null;

    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 0 : 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                clientName.isNotEmpty ? clientName[0].toUpperCase() : '?',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _purple,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$clientName${role != null ? ' ($role)' : ''}',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                if (orderId != null && orderNumber != null)
                  GestureDetector(
                    onTap: () => widget.onAction('open_order_modal', {'orderId': orderId}),
                    child: Text(
                      'Réservation: #$orderNumber',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: _purple,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                if (manualReservation != null)
                  Text(
                    '${manualReservation['date']} à ${manualReservation['time']} · ${table.convives ?? '?'} pers.',
                    style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          if (showTimer) ...[
            if (timerInfo != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: timerInfo['color'] as Color),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time, size: 12, color: timerInfo['color'] as Color),
                    const SizedBox(width: 4),
                    Text(
                      timerInfo['display'] as String,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: timerInfo['color'] as Color,
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                '0:00',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[400],
                ),
              ),
          ],
          if (showPlus15) ...[
            const SizedBox(width: 6),
            Builder(builder: (_) {
              final canExtend = timerInfo?['canExtend'] as bool? ?? true;
              return GestureDetector(
                onTap: canExtend ? () => widget.onAction('add_15_min', table) : null,
                child: Opacity(
                  opacity: canExtend ? 1.0 : 0.4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: canExtend ? _orange.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: canExtend ? _orange.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      canExtend ? '+ 15 MIN' : 'MAX',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: canExtend ? _orange : Colors.grey,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildActionsSection(FloorTable t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.assignMode) ...[
          if (_canAssign && _capacityOk) _buildAssignSection(t),
          if (_canAssign && !_capacityOk)
            _buildWarning('Capacité insuffisante (${(widget.assignOrder?['nombrePersonnes'] as int?) ?? 1} convives pour ${t.capacity} places, max +1)'),
          if (!_isDisponible && !_isBloquee && !_isLibreBientot)
            _buildWarning("Cette table n'est pas disponible"),
          if (_isBloquee) ...[
            _buildWarning('Cette table est bloquée'),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => widget.onAction('unblock', t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                child: Text(AppTranslations.get('unblock_table')),
              ),
            ),
          ],
        ],
        if (!widget.assignMode && (_isReservee || _isOccupee || _isLibreBientot) && (_hasOrder || t.manualReservation != null)) ...[
          if (t.serviceStartedAt == null && _isReservee) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => widget.onAction('change_table', t),
                icon: const Icon(Icons.swap_horiz, size: 16),
                label: Text(AppTranslations.get('change_table')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2196F3),
                  side: const BorderSide(color: Color(0xFF2196F3)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  textStyle: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: t.serviceStartedAt == null ? () => widget.onAction('start_service', t) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: t.serviceStartedAt == null ? _orange : Colors.grey[400],
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Opacity(
                opacity: t.serviceStartedAt != null ? 0.5 : 1.0,
                child: const Text('Démarrer le service'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: t.serviceStartedAt != null ? () => widget.onAction('close_service', t) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: t.serviceStartedAt != null ? _purple : Colors.grey[400],
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey[300],
                disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Opacity(
                opacity: t.serviceStartedAt == null ? 0.5 : 1.0,
                child: const Text('Cloturer le service'),
              ),
            ),
          ),
          if ((_isOccupee || _isLibreBientot) && t.serviceStartedAt != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => widget.onAction('assign_after_close', t),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _purple,
                  side: const BorderSide(color: _purple),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  textStyle: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                child: const Text('Assigner la table après la fin de ce repas'),
              ),
            ),
          ],
          if (t.nextClient != null && t.nextReservationTime != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2196F3).withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: Color(0xFF2196F3)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.nunito(fontSize: 12, color: const Color(0xFF1565C0)),
                        children: [
                          TextSpan(text: AppTranslations.get('next_client')),
                          const TextSpan(text: ' : '),
                          TextSpan(
                            text: '${t.nextClient}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' à ${t.nextReservationTime}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildAssignSection(FloorTable t) {
    final maxConvives = t.capacity + 1;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Text(
                'Nombre de convives',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _stepperButton('−', () {
                    setState(() => _assignConvives = max(1, _assignConvives - 1));
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$_assignConvives',
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  _stepperButton('+', () {
                    setState(() => _assignConvives = min(maxConvives, _assignConvives + 1));
                  }),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              widget.onAction('assign', {
                ...{
                  'id': t.id,
                  'number': t.number,
                  'capacity': t.capacity,
                  'assignConvives': _assignConvives,
                },
              });
            },
            icon: const Icon(Icons.location_on, size: 16),
            label: Text(AppTranslations.get('assign_table')),
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepperButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A2E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWarning(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Text(
        text,
        style: GoogleFonts.nunito(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFF57C00),
        ),
      ),
    );
  }
}

class _BlockTableForm extends StatefulWidget {
  final FloorTable table;
  final Function(String action, dynamic tableOrData) onAction;
  final VoidCallback onClose;
  final bool isBlocked;
  final String? planDateFilter;
  final String? planTimeFilter;

  const _BlockTableForm({
    required this.table,
    required this.onAction,
    required this.onClose,
    required this.isBlocked,
    this.planDateFilter,
    this.planTimeFilter,
  });

  @override
  State<_BlockTableForm> createState() => _BlockTableFormState();
}

class _BlockTableFormState extends State<_BlockTableForm> {
  static const _purple = Color(0xFF700CBF);
  static const _orange = Color(0xFFFF9800);

  late String _blockDate;
  late String _blockTime;
  late String _blockComment;
  bool _showCalendar = false;
  bool _showTimePicker = false;

  @override
  void initState() {
    super.initState();
    final defaultDate = widget.planDateFilter ?? _getTodayStr();
    final defaultTime = widget.planTimeFilter ?? _getCurrentTimeSlot();
    _blockDate = (widget.table.blockInfo?['date'] as String?) ?? defaultDate;
    _blockTime = (widget.table.blockInfo?['time'] as String?) ?? defaultTime;
    _blockComment = (widget.table.blockInfo?['comment'] as String?) ?? '';
  }

  List<String> get _allTimeSlots {
    final slots = <String>[];
    for (int h = 9; h <= 23; h++) {
      for (int m = 0; m < 60; m += 30) {
        slots.add('${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}');
      }
    }
    return slots;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _showCalendar = !_showCalendar;
                _showTimePicker = false;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _formatDateDisplay(_blockDate),
                      style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF1A1A2E)),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey[600]),
                ],
              ),
            ),
          ),
          if (_showCalendar)
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _InlineDatePicker(
                value: _blockDate,
                onChange: (v) {
                  setState(() {
                    _blockDate = v;
                    _showCalendar = false;
                  });
                },
              ),
            ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                _showTimePicker = !_showTimePicker;
                _showCalendar = false;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _blockTime.isNotEmpty ? _blockTime : "Choisir la tranche d'heure",
                      style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF1A1A2E)),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey[600]),
                ],
              ),
            ),
          ),
          if (_showTimePicker)
            Container(
              margin: const EdgeInsets.only(top: 4),
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: _allTimeSlots.map((slot) {
                  final isActive = slot == _blockTime;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _blockTime = slot;
                        _showTimePicker = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      color: isActive ? _purple.withValues(alpha: 0.1) : Colors.transparent,
                      child: Text(
                        slot,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive ? _purple : const Color(0xFF1A1A2E),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: TextField(
              maxLength: 150,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit...',
                hintStyle: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[400]),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(12),
                counterText: '',
              ),
              style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF1A1A2E)),
              onChanged: (v) => _blockComment = v,
              controller: TextEditingController(text: _blockComment)..selection = TextSelection.fromPosition(TextPosition(offset: _blockComment.length)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              '150 caractères max.',
              style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.isBlocked
                      ? null
                      : () {
                          widget.onAction('block', {
                            'table': widget.table,
                            'blockInfo': {
                              'date': _blockDate,
                              'time': _blockTime,
                              'comment': _blockComment,
                            },
                          });
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isBlocked ? Colors.grey[400] : _purple,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                    textStyle: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  child: Text(AppTranslations.get('block_table')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: widget.isBlocked
                      ? () => widget.onAction('unblock', widget.table)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isBlocked ? _orange : Colors.grey[400],
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    disabledForegroundColor: Colors.white.withValues(alpha: 0.7),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                    textStyle: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  child: Text(AppTranslations.get('unblock_table')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InlineDatePicker extends StatefulWidget {
  final String value;
  final Function(String) onChange;

  const _InlineDatePicker({
    required this.value,
    required this.onChange,
  });

  @override
  State<_InlineDatePicker> createState() => _InlineDatePickerState();
}

class _InlineDatePickerState extends State<_InlineDatePicker> {
  static const _purple = Color(0xFF700CBF);
  static const _monthsFr = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
  static const _daysFr = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

  late int _viewMonth;
  late int _viewYear;
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.value;
    try {
      final parts = widget.value.split('-');
      _viewYear = int.parse(parts[0]);
      _viewMonth = int.parse(parts[1]);
    } catch (_) {
      final now = DateTime.now();
      _viewYear = now.year;
      _viewMonth = now.month;
    }
  }

  String _formatDateStr(int y, int m, int d) {
    return '$y-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayStr = _formatDateStr(today.year, today.month, today.day);
    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final firstDayOfWeek = (DateTime(_viewYear, _viewMonth, 1).weekday - 1) % 7;

    final cells = <int?>[];
    for (int i = 0; i < firstDayOfWeek; i++) cells.add(null);
    for (int d = 1; d <= daysInMonth; d++) cells.add(d);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (_viewMonth == 1) { _viewMonth = 12; _viewYear--; }
                    else { _viewMonth--; }
                  });
                },
                child: const Icon(Icons.chevron_left, size: 22),
              ),
              Text(
                '${_monthsFr[_viewMonth - 1]} $_viewYear',
                style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (_viewMonth == 12) { _viewMonth = 1; _viewYear++; }
                    else { _viewMonth++; }
                  });
                },
                child: const Icon(Icons.chevron_right, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: _daysFr.map((d) => Expanded(
              child: Center(
                child: Text(d, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey[500])),
              ),
            )).toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: cells.length,
            itemBuilder: (context, index) {
              final day = cells[index];
              if (day == null) return const SizedBox.shrink();
              final dateStr = _formatDateStr(_viewYear, _viewMonth, day);
              final isSelected = dateStr == _selected;
              final isToday = dateStr == todayStr;

              return GestureDetector(
                onTap: () {
                  setState(() => _selected = dateStr);
                  widget.onChange(dateStr);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? _purple : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isToday && !isSelected ? Border.all(color: _purple, width: 2) : null,
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : isToday ? _purple : const Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
