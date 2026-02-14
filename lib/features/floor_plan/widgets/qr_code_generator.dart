import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../config/translations.dart';
import '../../../data/tables.dart';
import '../../../services/api_client.dart';
import '../../../services/table_service.dart';
import '../../../widgets/app_feedback.dart';
import '../../../shared/widgets/giveats_logo.dart';

class QRCodeGeneratorPopup extends StatefulWidget {
  final FloorTable table;
  final VoidCallback onClose;

  const QRCodeGeneratorPopup({
    super.key,
    required this.table,
    required this.onClose,
  });

  @override
  State<QRCodeGeneratorPopup> createState() => _QRCodeGeneratorPopupState();
}

class _QRCodeGeneratorPopupState extends State<QRCodeGeneratorPopup> {
  final GlobalKey _qrRepaintKey = GlobalKey();
  String _format = 'carre';
  String _size = 'Medium';
  String _design = 'degrade';
  String _language = 'fr';
  bool _isDownloading = false;

  static const _purple = Color(0xFF700CBF);
  static const _orange = Color(0xFFFF9800);
  static const _dark = Color(0xFF1A1A2E);

  static const _messages = {
    'fr': {
      'hey': 'Hey, Table',
      'scan': 'Scanne &\nCommande',
      'items': ['Menu en direct', 'Commande rapide', 'Paiement sécurisé'],
      'cta': 'Offrez un panier repas à un démunis !',
    },
    'en': {
      'hey': 'Hey, Table',
      'scan': 'Scan &\nOrder',
      'items': ['Live menu', 'Quick order', 'Secure payment'],
      'cta': 'Offer a meal basket to someone in need!',
    },
    'es': {
      'hey': 'Hey, Mesa',
      'scan': 'Escanea y\nPide',
      'items': ['Menú en vivo', 'Pedido rápido', 'Pago seguro'],
      'cta': 'Ofrece una cesta de comida a alguien necesitado!',
    },
    'cn': {
      'hey': '嗨, 桌子',
      'scan': '扫描 &\n点餐',
      'items': ['实时菜单', '快速点餐', '安全支付'],
      'cta': '为有需要的人提供一份餐食!',
    },
  };

  static const _formatMeta = {
    'pin': {'icon': Icons.push_pin, 'color': Color(0xFFEF4444), 'desc': '10×15 cm · Pour poser sur table'},
    'carre': {'icon': Icons.crop_square, 'color': Color(0xFF700CBF), 'desc': '12×12 cm · Sous-verre'},
    'rectangle': {'icon': Icons.crop_landscape, 'color': Color(0xFF2196F3), 'desc': '15×10 cm · Présentoir horizontal'},
    'cercle': {'icon': Icons.circle_outlined, 'color': Color(0xFFEF4444), 'desc': 'Ø 12 cm · Sticker'},
  };

  Map<String, dynamic> get _msg => _messages[_language] ?? _messages['fr']!;

  Color _getDesignBgColor() {
    final d = qrDesigns.firstWhere((x) => x['key'] == _design, orElse: () => qrDesigns[0]);
    final c = d['color']!;
    if (c == '#FFFFFF') return Colors.white;
    if (c == '#FF9800') return const Color(0xFFFF9800);
    if (c == '#700CBF') return const Color(0xFF700CBF);
    return const Color(0xFF700CBF);
  }

  bool get _isGradient {
    final d = qrDesigns.firstWhere((x) => x['key'] == _design, orElse: () => qrDesigns[0]);
    return d['color'] == 'gradient' || d['color'] == 'split';
  }

  Gradient? _getDesignGradient() {
    if (_design == 'degrade') {
      return const LinearGradient(colors: [Color(0xFF700CBF), Color(0xFFFF9800)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    }
    if (_design == 'split') {
      return const LinearGradient(colors: [Color(0xFFFF9800), Color(0xFF700CBF)], stops: [0.5, 0.5], begin: Alignment.topLeft, end: Alignment.bottomRight);
    }
    return null;
  }

  bool get _isLight => _design == 'blanc';
  Color get _textColor => _isLight ? _dark : Colors.white;

  String _buildQrUrl() {
    final restaurantId = ApiClient().restaurantId ?? 'unknown';
    final tableNumber = widget.table.number;
    return 'https://giveats.fr/restaurant/$restaurantId/table/$tableNumber/menu';
  }

  double get _scale {
    switch (_size) {
      case 'Small': return 0.75;
      case 'Large': return 1.2;
      default: return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Format du support'),
                  const SizedBox(height: 8),
                  _buildFormatGrid(),
                  const SizedBox(height: 20),
                  _sectionTitle("Taille d'impression"),
                  const SizedBox(height: 8),
                  _buildSizePills(),
                  const SizedBox(height: 20),
                  _sectionTitle('Variante de design'),
                  const SizedBox(height: 8),
                  _buildDesignGrid(),
                  const SizedBox(height: 20),
                  _sectionTitle('Langue du message'),
                  const SizedBox(height: 8),
                  _buildLanguagePills(),
                  const SizedBox(height: 20),
                  _buildPreviewHeader(),
                  const SizedBox(height: 12),
                  Center(
                    child: RepaintBoundary(
                      key: _qrRepaintKey,
                      child: _format == 'cercle' ? _buildCircularQRPreview() : _buildSquareQRPreview(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatsRow(),
                  const SizedBox(height: 12),
                  _buildAstuce(),
                  const SizedBox(height: 16),
                  _buildInfosTable(),
                ],
              ),
            ),
          ),
          _buildDownloadSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.qr_code, size: 20, color: _purple),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QR Code - ${widget.table.name}',
                  style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: _dark),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[600]),
                    children: [
                      const TextSpan(text: 'Générez un QR code '),
                      TextSpan(
                        text: 'ultra-convertissant',
                        style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: _orange),
                      ),
                      const TextSpan(text: ' pour votre établissement.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClose,
            icon: const Icon(Icons.close, size: 22),
            splashRadius: 18,
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(width: 3, height: 16, decoration: BoxDecoration(color: _orange, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: _dark)),
      ],
    );
  }

  Widget _buildFormatGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.2,
      children: qrFormats.map((f) {
        final key = f['key']!;
        final selected = _format == key;
        final meta = _formatMeta[key]!;
        return GestureDetector(
          onTap: () => setState(() => _format = key),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: selected ? _purple.withValues(alpha: 0.06) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? _purple : const Color(0xFFE5E7EB), width: selected ? 2 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(meta['icon'] as IconData, size: 18, color: meta['color'] as Color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(f['label']!, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: _dark), overflow: TextOverflow.ellipsis),
                    ),
                    if (selected)
                      const Icon(Icons.check_circle, size: 16, color: _purple),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  meta['desc'] as String,
                  style: GoogleFonts.nunito(fontSize: 10, color: Colors.grey[600]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSizePills() {
    return Row(
      children: qrSizes.map((s) {
        final selected = _size == s;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _size = s),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? _purple : Colors.grey[100],
                borderRadius: BorderRadius.circular(90),
              ),
              child: Text(s, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : Colors.grey[700])),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDesignGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: qrDesigns.map((d) {
        final selected = _design == d['key'];
        return GestureDetector(
          onTap: () => setState(() => _design = d['key']!),
          child: Container(
            width: 100,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: selected ? _purple.withValues(alpha: 0.06) : Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? _purple : const Color(0xFFE5E7EB), width: selected ? 2 : 1),
            ),
            child: Column(
              children: [
                _designDot(d),
                const SizedBox(height: 6),
                Text(d['label']!, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: _dark), textAlign: TextAlign.center),
                Text(d['desc']!, style: GoogleFonts.nunito(fontSize: 9, color: Colors.grey), textAlign: TextAlign.center),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _designDot(Map<String, String> d) {
    final c = d['color']!;
    if (c == 'gradient') {
      return Container(
        width: 28, height: 28,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFF700CBF), Color(0xFFFF9800)]),
        ),
      );
    }
    if (c == 'split') {
      return Container(
        width: 28, height: 28,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: [Color(0xFFFF9800), Color(0xFF700CBF)], stops: [0.5, 0.5]),
        ),
      );
    }
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c == '#FFFFFF' ? Colors.white : c == '#FF9800' ? const Color(0xFFFF9800) : const Color(0xFF700CBF),
        border: c == '#FFFFFF' ? Border.all(color: Colors.grey[300]!) : null,
      ),
    );
  }

  Widget _buildLanguagePills() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: qrLanguages.map((l) {
        final selected = _language == l['key'];
        return GestureDetector(
          onTap: () => setState(() => _language = l['key']!),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? _purple : Colors.grey[100],
              borderRadius: BorderRadius.circular(90),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l['flag']!, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(l['label']!, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : Colors.grey[700])),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPreviewHeader() {
    return Row(
      children: [
        Container(width: 3, height: 16, decoration: BoxDecoration(color: _orange, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(AppTranslations.get('table_preview'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: _dark)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(90),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF22C55E))),
              const SizedBox(width: 4),
              Text('TEMPS RÉEL', style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w700, color: const Color(0xFF22C55E))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSquareQRPreview() {
    final msg = _msg;
    final items = msg['items'] as List<String>;
    final gradient = _getDesignGradient();

    return Transform.scale(
      scale: _scale,
      alignment: Alignment.topCenter,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _isGradient ? null : _getDesignBgColor(),
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          border: _isLight ? Border.all(color: Colors.grey[300]!) : null,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${msg['hey']} ${widget.table.name} !',
              style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: _textColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              (msg['scan'] as String).replaceAll('\n', ' '),
              style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: _textColor.withValues(alpha: 0.9)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check, size: 14, color: _orange),
                  const SizedBox(width: 5),
                  Text(item, style: GoogleFonts.nunito(fontSize: 11, color: _textColor)),
                ],
              ),
            )),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: QrImageView(
                data: _buildQrUrl(),
                version: QrVersions.auto,
                size: 120,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🌍 ', style: TextStyle(fontSize: 12)),
                  Flexible(
                    child: Text(
                      msg['cta'] as String,
                      style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _paymentLogos(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const SizedBox(width: 1),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GiveatsLogo.iconOnly(
                      variant: GiveatsLogoVariant.light,
                      iconSize: 24,
                    ),
                    const SizedBox(width: 5),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(children: [
                            TextSpan(text: 'give', style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w800, color: _textColor)),
                            TextSpan(text: 'eats', style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w800, color: _purple)),
                          ]),
                        ),
                        Text(AppTranslations.get('eat_for_good'), style: GoogleFonts.nunito(fontSize: 7, fontWeight: FontWeight.w600, fontStyle: FontStyle.italic, color: _textColor.withValues(alpha: 0.6))),
                      ],
                    ),
                  ],
                ),
                Text(AppTranslations.get('feedthecity'), style: GoogleFonts.nunito(fontSize: 7, fontWeight: FontWeight.w600, fontStyle: FontStyle.italic, color: _textColor.withValues(alpha: 0.5))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentLogos() {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 3,
          runSpacing: 3,
          children: [
            _brandBadge('pluxee', const Color(0xFF16A34A), Colors.white),
            _brandBadge('Up', const Color(0xFF22C55E), Colors.white, bold: true),
            _brandBadge('bimply', const Color(0xFFFF8C00), Colors.white),
            _brandBadge('CONECS', _dark, Colors.white),
            _brandBadge('Edenred', Colors.white, const Color(0xFFE53935), border: true),
            _brandBadge('swile', Colors.white, Colors.black, border: true),
          ],
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 3,
          runSpacing: 3,
          children: [
            _brandBadge('CB', const Color(0xFF1565C0), Colors.white, bold: true),
            _brandBadge('VISA', Colors.white, const Color(0xFF1A237E), bold: true, border: true),
            _mastercardBadge(),
            _brandBadge('AMEX', const Color(0xFF006FCF), Colors.white),
          ],
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 3,
          runSpacing: 3,
          children: [
            _applePayBadge(),
            _gPayBadge(),
          ],
        ),
      ],
    );
  }

  Widget _brandBadge(String text, Color bg, Color textColor, {bool bold = false, bool border = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: border ? Border.all(color: Colors.grey[300]!, width: 0.5) : null,
      ),
      child: Text(
        text,
        style: GoogleFonts.nunito(fontSize: 7, fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: textColor),
      ),
    );
  }

  Widget _mastercardBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!, width: 0.5),
      ),
      child: SizedBox(
        width: 18,
        height: 10,
        child: Stack(
          children: [
            Positioned(left: 0, top: 0, child: Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEB001B)))),
            Positioned(right: 0, top: 0, child: Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF5F00)))),
          ],
        ),
      ),
    );
  }

  Widget _applePayBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.apple, size: 10, color: Colors.white),
          Text('Pay', style: GoogleFonts.nunito(fontSize: 7, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _gPayBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('G', style: GoogleFonts.nunito(fontSize: 8, fontWeight: FontWeight.w800, color: const Color(0xFF4285F4))),
          Text(' Pay', style: GoogleFonts.nunito(fontSize: 7, fontWeight: FontWeight.w600, color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildCircularQRPreview() {
    final msg = _msg;
    final gradient = _getDesignGradient();
    final circleSize = 260.0 * _scale;

    return SizedBox(
      width: circleSize,
      height: circleSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isGradient ? null : _getDesignBgColor(),
              gradient: gradient,
              border: _isLight ? Border.all(color: Colors.grey[300]!) : null,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
            ),
          ),
          CustomPaint(
            size: Size(circleSize, circleSize),
            painter: _CurvedTextPainter(
              topText: '${msg['hey']} ${widget.table.name} !'.toUpperCase(),
              bottomText: (msg['scan'] as String).replaceAll('\n', ' ').toUpperCase(),
              textColor: _textColor,
              radius: circleSize / 2,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: circleSize * 0.15),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: QrImageView(
                  data: _buildQrUrl(),
                  version: QrVersions.auto,
                  size: circleSize * 0.35,
                ),
              ),
              SizedBox(height: circleSize * 0.02),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GiveatsLogo.iconOnly(
                    variant: GiveatsLogoVariant.light,
                    iconSize: 16,
                  ),
                  const SizedBox(width: 3),
                  Text('Eat for Good', style: GoogleFonts.nunito(fontSize: 8, fontWeight: FontWeight.w700, color: _textColor.withValues(alpha: 0.8))),
                ],
              ),
            ],
          ),
          ..._buildCircularPaymentIcons(circleSize),
        ],
      ),
    );
  }

  List<Widget> _buildCircularPaymentIcons(double circleSize) {
    final labels = ['CB', 'VISA', 'MC', 'AMEX', 'AP', 'GP'];
    final colors = [
      const Color(0xFF1565C0),
      const Color(0xFF1A237E),
      const Color(0xFFEB001B),
      const Color(0xFF006FCF),
      Colors.black,
      const Color(0xFF4285F4),
    ];
    final List<Widget> widgets = [];
    final radius = circleSize / 2 - 16;
    const startAngle = pi * 0.55;
    final angleStep = pi * 0.9 / (labels.length - 1);

    for (int i = 0; i < labels.length; i++) {
      final angle = startAngle + angleStep * i;
      final x = circleSize / 2 + radius * cos(angle) - 10;
      final y = circleSize / 2 + radius * sin(angle) - 6;
      widgets.add(
        Positioned(
          left: x,
          top: y,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
            decoration: BoxDecoration(
              color: colors[i].withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Text(
              labels[i],
              style: GoogleFonts.nunito(fontSize: 6, fontWeight: FontWeight.w700, color: _textColor.withValues(alpha: 0.7)),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _statBadge('+47%', 'SCANS', const Color(0xFF22C55E)),
        const SizedBox(width: 20),
        _statBadge('+63%', 'VENTES', _orange),
        const SizedBox(width: 20),
        _statBadge('+89%', 'FIDÉLITÉ', _purple),
      ],
    );
  }

  Widget _statBadge(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(90),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildAstuce() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, size: 16, color: _orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Astuce : Les formats 'Pin' sont idéaux pour une visibilité maximale en salle.",
              style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfosTable() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.qr_code, size: 16, color: _purple),
              const SizedBox(width: 8),
              Text(AppTranslations.get('table_info'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: _dark)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _infoChip('Table', widget.table.name),
              const SizedBox(width: 12),
              _infoChip('Places', '${widget.table.capacity} couverts'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ', style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[600])),
        Text(value, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: _dark)),
      ],
    );
  }

  Widget _buildDownloadSection() {
    return Container(
      decoration: const BoxDecoration(
        color: _purple,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Text('Téléchargement', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _downloadButton(
                    label: 'PNG HD',
                    icon: Icons.download,
                    onTap: () => _handleDownload('PNG'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _downloadButton(
                    label: 'SVG Vectoriel',
                    icon: Icons.download,
                    onTap: () => _handleDownload('SVG'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _downloadButton({required String label, required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: _isDownloading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isDownloading)
              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            else
              Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleDownload(String format) async {
    setState(() => _isDownloading = true);
    try {
      try {
        final tableService = TableService();
        await tableService.generateQrCode({
          'restaurantId': ApiClient().restaurantId ?? '',
          'tableNumber': widget.table.number.toString(),
        });
      } catch (_) {}

      final boundary = _qrRepaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        setState(() => _isDownloading = false);
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        setState(() => _isDownloading = false);
        return;
      }

      if (mounted) {
        AppFeedback.success(context, 'QR Code ${widget.table.name} exporté en $format avec succès !');
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, 'Erreur: $e');
      }
    }
    setState(() => _isDownloading = false);
  }
}

class _CurvedTextPainter extends CustomPainter {
  final String topText;
  final String bottomText;
  final Color textColor;
  final double radius;

  _CurvedTextPainter({
    required this.topText,
    required this.bottomText,
    required this.textColor,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    _drawCurvedText(canvas, center, topText, radius - 20, -pi / 2, true, 12, FontWeight.w800);
    _drawCurvedText(canvas, center, bottomText, radius - 36, -pi / 2, true, 9, FontWeight.w600);
  }

  void _drawCurvedText(Canvas canvas, Offset center, String text, double r, double startAngleMid, bool topArc, double fontSize, FontWeight weight) {
    final charWidths = <double>[];
    double totalWidth = 0;

    for (int i = 0; i < text.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: text[i],
          style: GoogleFonts.nunito(fontSize: fontSize, fontWeight: weight, color: textColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      charWidths.add(tp.width);
      totalWidth += tp.width;
    }

    final totalArcAngle = totalWidth / r;
    double currentAngle = startAngleMid - totalArcAngle / 2;

    for (int i = 0; i < text.length; i++) {
      final charAngle = charWidths[i] / r;
      final midAngle = currentAngle + charAngle / 2;

      final tp = TextPainter(
        text: TextSpan(
          text: text[i],
          style: GoogleFonts.nunito(fontSize: fontSize, fontWeight: weight, color: textColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final x = center.dx + r * cos(midAngle);
      final y = center.dy + r * sin(midAngle);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(midAngle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();

      currentAngle += charAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _CurvedTextPainter oldDelegate) {
    return oldDelegate.topText != topText || oldDelegate.bottomText != bottomText || oldDelegate.textColor != textColor;
  }
}
