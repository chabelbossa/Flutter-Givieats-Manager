import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class ToastData {
  final String id;
  final String type;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final Map<String, dynamic>? data;
  final DateTime createdAt;

  ToastData({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.data,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

class BottomLeftToasts extends StatefulWidget {
  final List<ToastData> toasts;
  final Function(String id) onDismiss;
  final Function(ToastData toast) onAction;

  const BottomLeftToasts({
    super.key,
    required this.toasts,
    required this.onDismiss,
    required this.onAction,
  });

  @override
  State<BottomLeftToasts> createState() => _BottomLeftToastsState();
}

class _BottomLeftToastsState extends State<BottomLeftToasts> {
  final Map<String, bool> _dismissing = {};

  void _dismiss(String id) {
    setState(() => _dismissing[id] = true);
    Future.delayed(const Duration(milliseconds: 300), () {
      widget.onDismiss(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.toasts.length > 3
        ? widget.toasts.sublist(widget.toasts.length - 3)
        : widget.toasts;

    return Positioned(
      bottom: 24,
      left: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: visible.asMap().entries.map((entry) {
          final toast = entry.value;
          final isDismissing = _dismissing[toast.id] == true;

          return _ToastCard(
            toast: toast,
            isDismissing: isDismissing,
            onClose: () => _dismiss(toast.id),
            onAction: () => widget.onAction(toast),
          );
        }).toList(),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  final ToastData toast;
  final bool isDismissing;
  final VoidCallback onClose;
  final VoidCallback onAction;

  const _ToastCard({
    required this.toast,
    required this.isDismissing,
    required this.onClose,
    required this.onAction,
  });

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _ToastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDismissing && !oldWidget.isDismissing) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCancellation = widget.toast.type == 'cancellation';
    final accentColor = isCancellation ? AppColors.error : AppColors.primary;
    final icon = isCancellation ? Icons.cancel_rounded : Icons.rate_review_rounded;
    final actionLabel = widget.toast.actionLabel ??
        (isCancellation ? 'Voir la commande' : 'Répondre');

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            width: 340,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 80,
                    color: accentColor,
                  ),
                  const SizedBox(width: 12),
                  Icon(icon, color: accentColor, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.toast.title,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.toast.subtitle,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: widget.onAction,
                            child: Text(
                              actionLabel,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: AppColors.textTertiary),
                    onPressed: widget.onClose,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
