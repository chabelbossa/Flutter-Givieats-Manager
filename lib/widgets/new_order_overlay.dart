import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/order.dart';

class NewOrderOverlay extends StatefulWidget {
  final List<Order> pendingOrders;
  final VoidCallback onDismissAll;
  final void Function(Order order) onViewOrder;
  final bool isStandbyMode;

  const NewOrderOverlay({
    super.key,
    required this.pendingOrders,
    required this.onDismissAll,
    required this.onViewOrder,
    required this.isStandbyMode,
  });

  @override
  State<NewOrderOverlay> createState() => _NewOrderOverlayState();
}

class _NewOrderOverlayState extends State<NewOrderOverlay>
    with TickerProviderStateMixin {
  bool _showFullScreen = false;
  final List<_MiniPopupData> _miniPopups = [];
  late AnimationController _fullScreenController;
  late Animation<double> _fullScreenFade;
  Set<String> _knownOrderIds = {};

  @override
  void initState() {
    super.initState();
    _fullScreenController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fullScreenFade = CurvedAnimation(
      parent: _fullScreenController,
      curve: Curves.easeOut,
    );

    if (widget.isStandbyMode && widget.pendingOrders.isNotEmpty) {
      _showFullScreen = true;
      _fullScreenController.forward();
    } else {
      _addMiniPopupsForOrders(widget.pendingOrders);
    }
    _knownOrderIds = widget.pendingOrders.map((o) => o.id).toSet();
  }

  @override
  void didUpdateWidget(covariant NewOrderOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newOrders = widget.pendingOrders
        .where((o) => !_knownOrderIds.contains(o.id))
        .toList();

    if (newOrders.isNotEmpty) {
      _knownOrderIds.addAll(newOrders.map((o) => o.id));

      if (widget.isStandbyMode && !_showFullScreen && _miniPopups.isEmpty) {
        setState(() => _showFullScreen = true);
        _fullScreenController.forward();
      } else if (!_showFullScreen) {
        _addMiniPopupsForOrders(newOrders);
      }
    }

    if (widget.isStandbyMode &&
        !oldWidget.isStandbyMode &&
        widget.pendingOrders.isNotEmpty &&
        !_showFullScreen &&
        _miniPopups.isEmpty) {
      setState(() => _showFullScreen = true);
      _fullScreenController.forward();
    }
  }

  void _addMiniPopupsForOrders(List<Order> orders) {
    for (final order in orders) {
      final existing = _miniPopups.any((p) => p.order.id == order.id);
      if (!existing) {
        final controller = AnimationController(
          duration: const Duration(milliseconds: 350),
          vsync: this,
        );
        final data = _MiniPopupData(
          order: order,
          controller: controller,
          fadeIn: CurvedAnimation(parent: controller, curve: Curves.easeOut),
        );
        setState(() => _miniPopups.add(data));
        controller.forward();
        _scheduleAutoDismiss(data);
      }
    }
  }

  void _scheduleAutoDismiss(_MiniPopupData data) {
    data.autoTimer = Timer(const Duration(seconds: 6), () {
      _dismissMiniPopup(data);
    });
  }

  void _dismissMiniPopup(_MiniPopupData data) {
    data.autoTimer?.cancel();
    data.controller.reverse().then((_) {
      if (mounted) {
        setState(() => _miniPopups.remove(data));
        data.controller.dispose();
        if (_miniPopups.isEmpty) {
          widget.onDismissAll();
        }
      }
    });
  }

  void _onCloseFullScreen() {
    _fullScreenController.reverse().then((_) {
      if (mounted) {
        setState(() => _showFullScreen = false);
        _addMiniPopupsForOrders(widget.pendingOrders);
      }
    });
  }

  @override
  void dispose() {
    _fullScreenController.dispose();
    for (final p in _miniPopups) {
      p.autoTimer?.cancel();
      p.controller.dispose();
    }
    super.dispose();
  }

  String _orderTypeLabel(Order order) {
    final t = order.type.toLowerCase();
    if (t.contains('livraison') || t == 'delivery') return 'Livraison';
    if (t.contains('emporter') || t == 'a_emporter' || t == 'takeaway') {
      return 'À Emporter';
    }
    if (t.contains('réservation') || t.contains('reservation') || t == 'sur_place') {
      return 'Réservation';
    }
    return order.typeLabel;
  }

  String _combinedTypes(List<Order> orders) {
    final types = orders.map(_orderTypeLabel).toSet().toList();
    if (types.length == 1) return types.first;
    if (types.length == 2) return '${types[0]} & ${types[1]}';
    return types.join(' & ');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_showFullScreen) _buildFullScreen(context),
        ..._buildMiniPopups(context),
      ],
    );
  }

  Widget _buildFullScreen(BuildContext context) {
    final count = widget.pendingOrders.length;
    final typesText = _combinedTypes(widget.pendingOrders);

    return FadeTransition(
      opacity: _fullScreenFade,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFFFF9800),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 16,
                right: 16,
                child: GestureDetector(
                  onTap: _onCloseFullScreen,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.2),
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Center(
                          child: Text(
                            '$count',
                            style: GoogleFonts.nunito(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Vous avez $count nouvelle${count > 1 ? 's' : ''} commande${count > 1 ? 's' : ''}',
                        style: GoogleFonts.nunito(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        typesText,
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF700CBF),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'en attente d\'acceptation',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ...widget.pendingOrders.map((order) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onTap: () => widget.onViewOrder(order),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'voir la commande ${order.numeroCommande}',
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFFF9800),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMiniPopups(BuildContext context) {
    if (_showFullScreen) return [];
    final popups = <Widget>[];
    for (int i = 0; i < _miniPopups.length; i++) {
      final data = _miniPopups[i];
      final topOffset = 16.0 + (i * 140.0);
      popups.add(
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          top: topOffset,
          right: 16,
          child: FadeTransition(
            opacity: data.fadeIn,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0),
                end: Offset.zero,
              ).animate(data.fadeIn),
              child: Dismissible(
                key: ValueKey('popup_${data.order.id}'),
                direction: DismissDirection.up,
                onDismissed: (_) => _dismissMiniPopup(data),
                child: _MiniPopupCard(
                  order: data.order,
                  typeLabel: _orderTypeLabel(data.order),
                  onClose: () => _dismissMiniPopup(data),
                  onViewOrder: () => widget.onViewOrder(data.order),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return popups;
  }
}

class _MiniPopupData {
  final Order order;
  final AnimationController controller;
  final Animation<double> fadeIn;
  Timer? autoTimer;

  _MiniPopupData({
    required this.order,
    required this.controller,
    required this.fadeIn,
  });
}

class _MiniPopupCard extends StatelessWidget {
  final Order order;
  final String typeLabel;
  final VoidCallback onClose;
  final VoidCallback onViewOrder;

  const _MiniPopupCard({
    required this.order,
    required this.typeLabel,
    required this.onClose,
    required this.onViewOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      decoration: BoxDecoration(
        color: const Color(0xFFFF9800),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59FF9800),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Vous avez une nouvelle commande $typeLabel en attente d\'acceptation !',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.45,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onViewOrder,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'voir la commande ${order.numeroCommande}',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFF9800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
