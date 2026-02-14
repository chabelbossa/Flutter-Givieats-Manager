import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../core/responsive.dart';
import '../../../services/donation_service.dart';
import '../../../services/api_client.dart';

class _StatData {
  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final List<Color> gradient;
  const _StatData(this.icon, this.label, this.value, this.subtitle, this.gradient);
}

class _DonationData {
  final String name;
  final String amount;
  final String orderId;
  const _DonationData(this.name, this.amount, this.orderId);
}

const String _kPendingValue = '—';
const String _kPendingSubtitle = '(donnée en cours)';

List<_StatData> _buildDefaultStats() => [
  _StatData(Icons.people_outline, AppTranslations.get('beneficiaries'), _kPendingValue, _kPendingSubtitle, [const Color(0xFF7B1FA2), const Color(0xFF9C27B0)]),
  _StatData(Icons.favorite_outline, AppTranslations.get('distributed'), _kPendingValue, _kPendingSubtitle, [const Color(0xFFFFAF3B), const Color(0xFFFF9239)]),
  _StatData(Icons.trending_up, AppTranslations.get('in_progress'), _kPendingValue, _kPendingSubtitle, [const Color(0xFF43A047), const Color(0xFF66BB6A)]),
];

const _defaultDonations = <_DonationData>[];

class CagnotteScreen extends ConsumerStatefulWidget {
  const CagnotteScreen({super.key});

  @override
  ConsumerState<CagnotteScreen> createState() => _CagnotteScreenState();
}

class _CagnotteScreenState extends ConsumerState<CagnotteScreen> {
  bool _isLoading = true;
  static final DonationService _donationService = DonationService();

  List<_StatData> _stats = [];
  List<_DonationData> _donations = List.from(_defaultDonations);
  String _cagnotteAmount = '— €';

  @override
  void initState() {
    super.initState();
    _stats = _buildDefaultStats();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      final restaurantId = ApiClient().restaurantId;

      final results = await Future.wait([
        _donationService.fetchDons(restaurantId: restaurantId)
            .timeout(const Duration(seconds: 6), onTimeout: () => <Map<String, dynamic>>[])
            .catchError((_) => <Map<String, dynamic>>[]),
        _donationService.fetchImpactSocial()
            .timeout(const Duration(seconds: 6), onTimeout: () => null)
            .catchError((_) => null),
        restaurantId != null 
            ? _donationService.fetchCagnotteRestaurants()
                .timeout(const Duration(seconds: 6), onTimeout: () => <Map<String, dynamic>>[])
                .catchError((_) => <Map<String, dynamic>>[])
            : Future.value(<Map<String, dynamic>>[]),
      ]);

      final dons = results[0] as List<Map<String, dynamic>>;
      final impact = results[1] as Map<String, dynamic>?;
      final cagnotteList = results[2] as List<Map<String, dynamic>>;

      if (mounted) {
        setState(() {
          if (dons.isNotEmpty) {
            _donations = dons.map((d) => _DonationData(
              (d['prenomClient'] ?? d['clientPrenom'] ?? d['nom'] ?? d['name'] ?? 'Anonyme').toString(),
              (d['montant'] ?? d['amount'] ?? '0').toString(),
              (d['commandeRef'] ?? d['orderId'] ?? d['commande'] ?? '').toString(),
            )).toList();
          }

          if (impact != null) {
            final beneficiaires = (impact['beneficiaires'] ?? impact['totalBeneficiaires'] ?? '').toString();
            final distribues = (impact['paniersDistribues'] ?? impact['totalPaniers'] ?? '').toString();
            final enCours = (impact['commandesActives'] ?? impact['enCours'] ?? '').toString();

            _stats = [
              _StatData(Icons.people_outline, AppTranslations.get('beneficiaries'), beneficiaires.isNotEmpty ? beneficiaires : _kPendingValue, beneficiaires.isNotEmpty ? AppTranslations.get('persons_helped') : _kPendingSubtitle, [const Color(0xFF7B1FA2), const Color(0xFF9C27B0)]),
              _StatData(Icons.favorite_outline, AppTranslations.get('distributed'), distribues.isNotEmpty ? distribues : _kPendingValue, distribues.isNotEmpty ? AppTranslations.get('baskets_total') : _kPendingSubtitle, [const Color(0xFFFFAF3B), const Color(0xFFFF9239)]),
              _StatData(Icons.trending_up, AppTranslations.get('in_progress'), enCours.isNotEmpty ? enCours : _kPendingValue, enCours.isNotEmpty ? AppTranslations.get('active_orders') : _kPendingSubtitle, [const Color(0xFF43A047), const Color(0xFF66BB6A)]),
            ];

            final montantCagnotte = impact['montantCagnotte'] ?? impact['cagnotte'] ?? impact['totalDons'];
            if (montantCagnotte != null) {
              _cagnotteAmount = '${montantCagnotte.toString().replaceAll('.', ',')} €';
            }
          }

          if (cagnotteList.isNotEmpty) {
            final myCagnotte = cagnotteList.firstWhere(
              (c) => c['restaurant']?.toString().contains(restaurantId ?? '') == true,
              orElse: () => cagnotteList.first,
            );
            final montant = myCagnotte['montant'] ?? myCagnotte['total'] ?? myCagnotte['solde'];
            if (montant != null) {
              _cagnotteAmount = '${montant.toString().replaceAll('.', ',')} €';
            }
          }

          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: Responsive.screenPadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _isLoading ? _buildShimmerStatsRow(isTablet) : _buildStatsRow(isTablet),
              const SizedBox(height: 24),
              _isLoading ? _buildShimmerMainContent(isTablet) : _buildMainContent(isTablet),
              const SizedBox(height: 24),
              _isLoading ? _buildShimmerDonations() : _buildDonationsSection(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shimmerBox({required double width, required double height, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildShimmerStatsRow(bool isTablet) {
    final cards = List.generate(3, (_) => _buildShimmerStatCard());
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: isTablet
          ? Row(children: cards.asMap().entries.map((e) => Expanded(
              child: Padding(padding: EdgeInsets.only(left: e.key > 0 ? 12 : 0), child: e.value),
            )).toList())
          : Column(children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList()),
    );
  }

  Widget _buildShimmerStatCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerBox(width: 44, height: 44, radius: 10),
          const SizedBox(height: 12),
          _shimmerBox(width: 80, height: 14),
          const SizedBox(height: 8),
          _shimmerBox(width: 60, height: 28),
          const SizedBox(height: 6),
          _shimmerBox(width: 100, height: 12),
        ],
      ),
    );
  }

  Widget _buildShimmerMainContent(bool isTablet) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: isTablet
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _shimmerBox(width: double.infinity, height: 220, radius: 16)),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: Column(children: [
                  _shimmerBox(width: double.infinity, height: 100, radius: 16),
                  const SizedBox(height: 16),
                  _shimmerBox(width: double.infinity, height: 100, radius: 16),
                ])),
              ],
            )
          : Column(children: [
              _shimmerBox(width: double.infinity, height: 200, radius: 16),
              const SizedBox(height: 16),
              _shimmerBox(width: double.infinity, height: 90, radius: 16),
              const SizedBox(height: 16),
              _shimmerBox(width: double.infinity, height: 90, radius: 16),
            ]),
    );
  }

  Widget _buildShimmerDonations() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shimmerBox(width: 180, height: 20),
            const SizedBox(height: 16),
            ...List.generate(3, (_) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _shimmerBox(width: double.infinity, height: 44, radius: 10),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(bool isTablet) {
    return isTablet
        ? Row(children: _stats.asMap().entries.map((e) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: e.key > 0 ? 12 : 0),
                child: _buildStatCard(e.value),
              ),
            );
          }).toList())
        : Column(children: _stats.map((s) => Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildStatCard(s))).toList());
  }

  Widget _buildStatCard(_StatData stat) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: stat.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(stat.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 12),
          Text(stat.label, style: GoogleFonts.nunito(fontSize: 13, color: Colors.white70, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(stat.value, style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 2),
          Text(stat.subtitle, style: GoogleFonts.nunito(fontSize: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isTablet) {
    if (isTablet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildCagnotteCard()),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: Column(children: [_buildInfoCard1(), const SizedBox(height: 16), _buildInfoCard2()])),
        ],
      );
    }
    return Column(
      children: [
        _buildCagnotteCard(),
        const SizedBox(height: 16),
        _buildInfoCard1(),
        const SizedBox(height: 16),
        _buildInfoCard2(),
      ],
    );
  }

  Widget _buildCagnotteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('solidarity_fund'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(_cagnotteAmount, style: GoogleFonts.nunito(fontSize: 40, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  AppTranslations.get('micro_donation_desc'),
                  style: GoogleFonts.nunito(fontSize: 13, color: Colors.white70, height: 1.5),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard1() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.get('commission_info'),
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => context.go('/mission'),
            child: Row(
              children: [
                Text(
                  AppTranslations.get('learn_more_missions'),
                  style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 16, color: AppColors.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard2() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.get('unsold_value'),
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.go('/aide-alimentaire'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.accent,
                side: const BorderSide(color: AppColors.accent),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(AppTranslations.get('sell_unsold'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('donation_history'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          ..._donations.asMap().entries.map((entry) {
            final d = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
                  children: [
                    TextSpan(text: d.name, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    TextSpan(text: ' ${AppTranslations.get('just_donated')} '),
                    TextSpan(text: '${d.amount}€', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: AppColors.success)),
                    const TextSpan(text: ' sur la commande '),
                    TextSpan(text: d.orderId, style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
