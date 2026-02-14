import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
const Color _kBrandOrange = Color(0xFFFFAF3B);
const Color _kBrandPurple = Color(0xFF700CBF);
const Color _kBrandDark = Color(0xFF2D2D2D);

enum GiveatsLogoVariant { light, dark, purpleBg, orangeBg }

class GiveatsLogo extends StatelessWidget {
  final GiveatsLogoVariant variant;
  final double iconSize;
  final bool showText;
  final bool showSubtitle;
  final double? textSize;
  final double? spacing;

  const GiveatsLogo({
    super.key,
    this.variant = GiveatsLogoVariant.light,
    this.iconSize = 40,
    this.showText = true,
    this.showSubtitle = false,
    this.textSize,
    this.spacing,
  });

  const GiveatsLogo.iconOnly({
    super.key,
    this.variant = GiveatsLogoVariant.light,
    this.iconSize = 40,
  })  : showText = false,
        showSubtitle = false,
        textSize = null,
        spacing = null;

  const GiveatsLogo.splash({
    super.key,
    this.variant = GiveatsLogoVariant.dark,
  })  : iconSize = 100,
        showText = true,
        showSubtitle = true,
        textSize = 36,
        spacing = 20;

  const GiveatsLogo.sidebar({
    super.key,
    this.variant = GiveatsLogoVariant.purpleBg,
    this.iconSize = 32,
  })  : showText = true,
        showSubtitle = false,
        textSize = 18,
        spacing = 0;

  const GiveatsLogo.auth({
    super.key,
    this.variant = GiveatsLogoVariant.dark,
    this.iconSize = 44,
  })  : showText = true,
        showSubtitle = false,
        textSize = 22,
        spacing = 0;

  Color get _circleColor {
    switch (variant) {
      case GiveatsLogoVariant.light:
        return _kBrandPurple;
      case GiveatsLogoVariant.dark:
      case GiveatsLogoVariant.orangeBg:
        return _kBrandOrange;
      case GiveatsLogoVariant.purpleBg:
        return _kBrandOrange;
    }
  }

  Color get _gColor {
    switch (variant) {
      case GiveatsLogoVariant.light:
        return _kBrandDark;
      case GiveatsLogoVariant.dark:
      case GiveatsLogoVariant.orangeBg:
        return Colors.white;
      case GiveatsLogoVariant.purpleBg:
        return Colors.white;
    }
  }

  Color get _giveColor {
    switch (variant) {
      case GiveatsLogoVariant.light:
        return _kBrandDark;
      case GiveatsLogoVariant.dark:
      case GiveatsLogoVariant.orangeBg:
        return Colors.white;
      case GiveatsLogoVariant.purpleBg:
        return Colors.white;
    }
  }

  Color get _eatsColor {
    switch (variant) {
      case GiveatsLogoVariant.light:
        return _kBrandPurple;
      case GiveatsLogoVariant.dark:
        return _kBrandOrange;
      case GiveatsLogoVariant.orangeBg:
        return _kBrandPurple;
      case GiveatsLogoVariant.purpleBg:
        return _kBrandOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!showText) {
      return _GiveatsCircleLogo(
        size: iconSize,
        circleColor: _circleColor,
        gColor: _gColor,
      );
    }

    final effectiveTextSize = textSize ?? (iconSize * 0.5);

    if (showSubtitle) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GiveatsCircleLogo(size: iconSize, circleColor: _circleColor, gColor: _gColor),
          SizedBox(height: spacing ?? 20),
          _GiveatsWordmark(
            giveColor: _giveColor,
            eatsColor: _eatsColor,
            fontSize: effectiveTextSize,
          ),
          const SizedBox(height: 4),
          Text(
            'Manager',
            style: GoogleFonts.nunito(
              fontSize: effectiveTextSize * 0.44,
              fontWeight: FontWeight.w600,
              color: _eatsColor,
              letterSpacing: 2,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _GiveatsCircleLogo(
          size: effectiveTextSize * 1.3,
          circleColor: _circleColor,
          gColor: _gColor,
        ),
        SizedBox(width: effectiveTextSize * 0.25),
        _GiveatsWordmark(
          giveColor: _giveColor,
          eatsColor: _eatsColor,
          fontSize: effectiveTextSize,
        ),
      ],
    );
  }
}

class _GiveatsWordmark extends StatelessWidget {
  final Color giveColor;
  final Color eatsColor;
  final double fontSize;

  const _GiveatsWordmark({
    required this.giveColor,
    required this.eatsColor,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Giv',
            style: GoogleFonts.nunito(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: giveColor,
              height: 1.2,
            ),
          ),
          TextSpan(
            text: 'eats',
            style: GoogleFonts.nunito(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: eatsColor,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _GiveatsCircleLogo extends StatelessWidget {
  final double size;
  final Color circleColor;
  final Color gColor;

  const _GiveatsCircleLogo({
    required this.size,
    required this.circleColor,
    required this.gColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: circleColor, width: size * 0.07),
      ),
      child: Center(
        child: Text(
          'G',
          style: GoogleFonts.nunito(
            fontSize: size * 0.48,
            fontWeight: FontWeight.w900,
            color: gColor,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
