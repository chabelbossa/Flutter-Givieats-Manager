import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';

class FloatingPauseButton extends StatefulWidget {
  final String mode;
  final bool isPaused;
  final ValueChanged<bool> onPauseChanged;
  final Set<String> enabledModes;

  const FloatingPauseButton({
    super.key,
    required this.mode,
    required this.isPaused,
    required this.onPauseChanged,
    this.enabledModes = const {'livraison', 'a_emporter', 'reservation'},
  });

  @override
  State<FloatingPauseButton> createState() => _FloatingPauseButtonState();
}

class _FloatingPauseButtonState extends State<FloatingPauseButton>
    with SingleTickerProviderStateMixin {
  bool _showPopup = false;
  bool _isExpanded = false;
  Timer? _pauseTimer;
  Timer? _autoHideTimer;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;

  static const _modeConfig = {
    'livraison': _ModeConfig(
      icon: Icons.local_shipping_outlined,
      label: 'Commandes Livraison',
    ),
    'a_emporter': _ModeConfig(
      icon: Icons.shopping_bag_outlined,
      label: 'Commandes À emporter',
    ),
    'reservation': _ModeConfig(
      icon: Icons.calendar_today_outlined,
      label: 'Commandes Réservation',
    ),
  };

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _pauseTimer?.cancel();
    _autoHideTimer?.cancel();
    _slideController.dispose();
    super.dispose();
  }

  void _expand() {
    _autoHideTimer?.cancel();
    setState(() => _isExpanded = true);
    _slideController.forward();
    _scheduleAutoHide();
  }

  void _collapse() {
    _autoHideTimer?.cancel();
    _slideController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _isExpanded = false;
          _showPopup = false;
        });
      }
    });
  }

  void _scheduleAutoHide() {
    _autoHideTimer?.cancel();
    _autoHideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isExpanded && !_showPopup) {
        _collapse();
      }
    });
  }

  void _onButtonTap() {
    if (!_isExpanded) {
      _expand();
      return;
    }
    if (widget.isPaused) {
      _pauseTimer?.cancel();
      _pauseTimer = null;
      widget.onPauseChanged(false);
      setState(() => _showPopup = false);
      _collapse();
    } else {
      setState(() => _showPopup = !_showPopup);
      if (_showPopup) {
        _autoHideTimer?.cancel();
      } else {
        _scheduleAutoHide();
      }
    }
  }

  void _pauseMode(String duration) {
    _pauseTimer?.cancel();
    _pauseTimer = null;
    widget.onPauseChanged(true);
    setState(() => _showPopup = false);
    _collapse();

    if (duration == '2h') {
      _pauseTimer = Timer(const Duration(hours: 2), () {
        if (!mounted) return;
        widget.onPauseChanged(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _modeConfig[widget.mode];
    if (config == null) return const SizedBox.shrink();
    if (!widget.enabledModes.contains(widget.mode)) return const SizedBox.shrink();

    return Positioned(
      bottom: 24,
      right: 0,
      child: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          final buttonWidth = _measureButtonWidth(config);
          const peekWidth = 28.0;
          final totalSlide = buttonWidth - peekWidth + 16;
          final offset = totalSlide * (1.0 - _slideAnimation.value);

          return Transform.translate(
            offset: Offset(offset, 0),
            child: child,
          );
        },
        child: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_showPopup) _buildPopup(),
              GestureDetector(
                onTap: _onButtonTap,
                onHorizontalDragEnd: (details) {
                  if (details.primaryVelocity != null) {
                    if (details.primaryVelocity! > 100) {
                      _collapse();
                    } else if (details.primaryVelocity! < -100) {
                      _expand();
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(90),
                    border: Border.all(
                      color: widget.isPaused ? AppColors.accent : AppColors.border,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isPaused ? AppColors.accent : AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        config.icon,
                        size: 16,
                        color: widget.isPaused ? AppColors.textTertiary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        config.label,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: widget.isPaused ? AppColors.textTertiary : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _isExpanded ? Icons.chevron_right : Icons.chevron_left,
                        size: 16,
                        color: widget.isPaused ? AppColors.textTertiary : AppColors.textSecondary,
                      ),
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

  double _measureButtonWidth(_ModeConfig config) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: config.label,
        style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return 16 + 8 + 8 + 16 + 6 + textPainter.width + 6 + 16 + 16;
  }

  Widget _buildPopup() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mettre en pause',
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildRadioOption(
            '2h',
            'Indisponible 2h (période de Rush)',
          ),
          const SizedBox(height: 8),
          _buildRadioOption(
            'indefinite',
            "Indisponible jusqu'à nouvel ordre",
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(String duration, String label) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _pauseMode(duration),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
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

class _ModeConfig {
  final IconData icon;
  final String label;

  const _ModeConfig({required this.icon, required this.label});
}
