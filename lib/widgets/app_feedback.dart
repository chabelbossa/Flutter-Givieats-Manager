import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum FeedbackType { success, error, warning, info }

class AppFeedback {
  static void show(
    BuildContext context, {
    required String message,
    FeedbackType type = FeedbackType.success,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    final colors = _getColors(type);
    final icon = _getIcon(type);

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        duration: duration,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: colors.bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: colors.iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    onAction();
                  },
                  child: Text(
                    actionLabel,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.iconColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.success);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.error, duration: const Duration(seconds: 5));

  static void warning(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.warning);

  static void info(BuildContext context, String message) =>
      show(context, message: message, type: FeedbackType.info);

  static void saved(BuildContext context) =>
      success(context, 'Votre modification a bien été enregistrée');

  static void deleted(BuildContext context) =>
      success(context, 'Suppression effectuée avec succès');

  static void networkError(BuildContext context) =>
      error(context, 'Erreur de connexion. Vérifiez votre réseau.');

  static void apiError(BuildContext context, [String? detail]) =>
      error(context, detail ?? 'Une erreur est survenue. Veuillez réessayer.');

  static IconData _getIcon(FeedbackType type) {
    switch (type) {
      case FeedbackType.success:
        return Icons.check_circle_rounded;
      case FeedbackType.error:
        return Icons.error_rounded;
      case FeedbackType.warning:
        return Icons.warning_amber_rounded;
      case FeedbackType.info:
        return Icons.info_rounded;
    }
  }

  static _FeedbackColors _getColors(FeedbackType type) {
    switch (type) {
      case FeedbackType.success:
        return const _FeedbackColors(
          bg: Color(0xFFE8F5E9),
          border: Color(0xFFA5D6A7),
          text: Color(0xFF2E7D32),
          iconBg: Color(0xFFC8E6C9),
          iconColor: Color(0xFF388E3C),
          shadow: Color(0x1A4CAF50),
        );
      case FeedbackType.error:
        return const _FeedbackColors(
          bg: Color(0xFFFFEBEE),
          border: Color(0xFFEF9A9A),
          text: Color(0xFFC62828),
          iconBg: Color(0xFFFFCDD2),
          iconColor: Color(0xFFD32F2F),
          shadow: Color(0x1AE53935),
        );
      case FeedbackType.warning:
        return const _FeedbackColors(
          bg: Color(0xFFFFF3E0),
          border: Color(0xFFFFCC80),
          text: Color(0xFFE65100),
          iconBg: Color(0xFFFFE0B2),
          iconColor: Color(0xFFF57C00),
          shadow: Color(0x1AFF9800),
        );
      case FeedbackType.info:
        return const _FeedbackColors(
          bg: Color(0xFFF3E5F5),
          border: Color(0xFFCE93D8),
          text: Color(0xFF6A1B9A),
          iconBg: Color(0xFFE1BEE7),
          iconColor: Color(0xFF7B1FA2),
          shadow: Color(0x1A700CBF),
        );
    }
  }
}

class _FeedbackColors {
  final Color bg;
  final Color border;
  final Color text;
  final Color iconBg;
  final Color iconColor;
  final Color shadow;

  const _FeedbackColors({
    required this.bg,
    required this.border,
    required this.text,
    required this.iconBg,
    required this.iconColor,
    required this.shadow,
  });
}
