import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';

class _StatusConfig {
  final IconData icon;
  final Color color;
  final String label;
  final Color bg;

  const _StatusConfig({
    required this.icon,
    required this.color,
    required this.label,
    required this.bg,
  });
}

class ApiStatusIndicator extends StatefulWidget {
  final String apiStatus;
  final String? apiError;
  final DateTime? lastSync;
  final VoidCallback? onRefresh;
  final bool isSyncing;

  const ApiStatusIndicator({
    super.key,
    required this.apiStatus,
    this.apiError,
    this.lastSync,
    this.onRefresh,
    this.isSyncing = false,
  });

  @override
  State<ApiStatusIndicator> createState() => _ApiStatusIndicatorState();
}

class _ApiStatusIndicatorState extends State<ApiStatusIndicator>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _spinController;

  static final Map<String, _StatusConfig> _statusConfigs = {
    'connected': const _StatusConfig(
      icon: Icons.cloud,
      color: Color(0xFF22C55E),
      label: 'API connectée',
      bg: Color(0x1522C55E),
    ),
    'syncing': const _StatusConfig(
      icon: Icons.refresh,
      color: Color(0xFFFF9800),
      label: 'Synchronisation...',
      bg: Color(0x15FF9800),
    ),
    'connecting': const _StatusConfig(
      icon: Icons.refresh,
      color: Color(0xFFFF9800),
      label: 'Connexion...',
      bg: Color(0x15FF9800),
    ),
    'disconnected': const _StatusConfig(
      icon: Icons.cloud_off,
      color: Color(0xFF9E9E9E),
      label: 'Hors ligne',
      bg: Color(0x159E9E9E),
    ),
    'error': const _StatusConfig(
      icon: Icons.error_outline,
      color: Color(0xFFEF4444),
      label: 'Erreur API',
      bg: Color(0x15EF4444),
    ),
    'auth_failed': const _StatusConfig(
      icon: Icons.wifi_off,
      color: Color(0xFFEF4444),
      label: 'Authentification échouée',
      bg: Color(0x15EF4444),
    ),
    'no_credentials': const _StatusConfig(
      icon: Icons.cloud_off,
      color: Color(0xFF9E9E9E),
      label: 'Mode démo',
      bg: Color(0x159E9E9E),
    ),
  };

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _updateSpinning();
  }

  @override
  void didUpdateWidget(covariant ApiStatusIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateSpinning();
  }

  void _updateSpinning() {
    final isSpinning = widget.apiStatus == 'syncing' || widget.apiStatus == 'connecting';
    if (isSpinning) {
      _spinController.repeat();
    } else {
      _spinController.stop();
      _spinController.reset();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '--';
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    final s = date.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  _StatusConfig get _config =>
      _statusConfigs[widget.apiStatus] ?? _statusConfigs['disconnected']!;

  bool get _isSpinning =>
      widget.apiStatus == 'syncing' || widget.apiStatus == 'connecting';

  Widget _buildIcon(double size, Color color, {bool spin = false}) {
    final icon = Icon(_config.icon, size: size, color: color);
    if (spin && _isSpinning) {
      return RotationTransition(
        turns: _spinController,
        child: icon,
      );
    }
    return icon;
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: config.bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: config.color.withValues(alpha: 0.19)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildIcon(14, config.color, spin: true),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    config.label,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: config.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(16),
            constraints: const BoxConstraints(minWidth: 240),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildIcon(18, config.color),
                    const SizedBox(width: 8),
                    Text(
                      config.label,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (widget.apiError != null && widget.apiError!.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.apiError!,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: const Color(0xFFDC2626),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  'Dernière synchro: ${_formatTime(widget.lastSync)}',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Restaurant: Uchiwa's club (ID: 1)",
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (widget.onRefresh != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: widget.isSyncing
                        ? null
                        : () {
                            widget.onRefresh!();
                            setState(() => _expanded = false);
                          },
                    child: Opacity(
                      opacity: widget.isSyncing ? 0.6 : 1.0,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            widget.isSyncing
                                ? RotationTransition(
                                    turns: _spinController,
                                    child: const Icon(Icons.refresh, size: 14, color: Color(0xFF374151)),
                                  )
                                : const Icon(Icons.refresh, size: 14, color: Color(0xFF374151)),
                            const SizedBox(width: 6),
                            Text(
                              widget.isSyncing ? 'Synchronisation...' : 'Rafraîchir',
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF374151),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
