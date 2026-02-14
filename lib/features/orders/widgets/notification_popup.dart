import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../models/order.dart';

class NotificationPopup extends StatelessWidget {
  final List<Map<String, dynamic>> notifications;
  final void Function(String) onDismiss;
  final void Function(Order) onOrderClick;

  const NotificationPopup({
    super.key,
    required this.notifications,
    required this.onDismiss,
    required this.onOrderClick,
  });

  @override
  Widget build(BuildContext context) {
    if (notifications.isEmpty) return const SizedBox.shrink();

    return Positioned(
      top: 16,
      right: 16,
      child: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: notifications.take(5).toList().asMap().entries.map((entry) {
            final notif = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NotificationToast(
                notification: notif,
                onDismiss: onDismiss,
                onOrderClick: onOrderClick,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NotificationToast extends StatefulWidget {
  final Map<String, dynamic> notification;
  final void Function(String) onDismiss;
  final void Function(Order) onOrderClick;

  const _NotificationToast({
    required this.notification,
    required this.onDismiss,
    required this.onOrderClick,
  });

  @override
  State<_NotificationToast> createState() => _NotificationToastState();
}

class _NotificationToastState extends State<_NotificationToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) _dismiss();
    });
  }

  void _dismiss() {
    _controller.reverse().then((_) {
      if (mounted) {
        final id = widget.notification['id']?.toString() ?? '';
        widget.onDismiss(id);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCancelled = widget.notification['notifType'] == 'cancel';
    final bgColor = isCancelled ? const Color(0xFF700CBF) : const Color(0xFFFF9800);
    final shadowColor = isCancelled
        ? const Color(0x59700CBF)
        : const Color(0x59FF9800);

    final order = widget.notification['order'];
    final orderType = (order is Map ? order['type'] : order is Order ? order.type : '') ?? '';
    final table = order is Map ? order['tableNumber'] : order is Order ? order.tableNumber : null;
    final orderId = order is Map
        ? (order['numeroCommande'] ?? order['id'] ?? '')
        : order is Order
            ? order.numeroCommande
            : '';

    String message;
    if (isCancelled) {
      final isReservation = orderType.toLowerCase().contains('réservation') || table != null;
      final isEmporter = orderType.toLowerCase().contains('emporter');
      if (isReservation) {
        message = AppTranslations.get('notif_cancelled_reservation_msg').replaceAll('{table}', table?.toString() ?? '?');
      } else if (isEmporter) {
        message = AppTranslations.get('notif_cancelled_takeaway_msg').replaceAll('{id}', orderId.toString());
      } else {
        message = AppTranslations.get('notif_cancelled_delivery_msg').replaceAll('{id}', orderId.toString());
      }
    } else {
      final isReservation = orderType.toLowerCase().contains('réservation') || table != null;
      final isEmporter = orderType.toLowerCase().contains('emporter');
      if (isReservation) {
        message = AppTranslations.get('notif_new_reservation_msg').replaceAll('{table}', table?.toString() ?? '?');
      } else if (isEmporter) {
        message = AppTranslations.get('notif_new_takeaway_msg');
      } else {
        message = AppTranslations.get('notif_new_delivery_msg');
      }
    }

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 40, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: _dismiss,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
              Text(
                message,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  if (order is Order) {
                    widget.onOrderClick(order);
                  } else if (order is Map<String, dynamic>) {
                    widget.onOrderClick(Order.fromJson(order));
                  }
                  _dismiss();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${AppTranslations.get('view_order_btn')} $orderId',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: bgColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
