import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';

enum GiveatsButtonVariant { primary, secondary, outline, text, danger }
enum GiveatsButtonSize { small, medium, large }

class GiveatsButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final GiveatsButtonVariant variant;
  final GiveatsButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const GiveatsButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = GiveatsButtonVariant.primary,
    this.size = GiveatsButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = _colors;
    final (vPad, hPad, fontSize) = _sizing;

    Widget child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: fontSize,
            height: fontSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(fg),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: fontSize + 2, color: fg),
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ],
    );

    final buttonStyle = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(bg),
      foregroundColor: WidgetStatePropertyAll(fg),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(vertical: vPad, horizontal: hPad),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(90),
          side: border != null ? BorderSide(color: border) : BorderSide.none,
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: child,
      ),
    );
  }

  (Color bg, Color fg, Color? border) get _colors {
    switch (variant) {
      case GiveatsButtonVariant.primary:
        return (AppColors.primary, Colors.white, null);
      case GiveatsButtonVariant.secondary:
        return (AppColors.accent, Colors.white, null);
      case GiveatsButtonVariant.outline:
        return (Colors.transparent, AppColors.primary, AppColors.primary);
      case GiveatsButtonVariant.text:
        return (Colors.transparent, AppColors.primary, null);
      case GiveatsButtonVariant.danger:
        return (AppColors.error, Colors.white, null);
    }
  }

  (double vPad, double hPad, double fontSize) get _sizing {
    switch (size) {
      case GiveatsButtonSize.small:
        return (8.0, 16.0, 12.0);
      case GiveatsButtonSize.medium:
        return (12.0, 24.0, 14.0);
      case GiveatsButtonSize.large:
        return (16.0, 32.0, 16.0);
    }
  }
}
