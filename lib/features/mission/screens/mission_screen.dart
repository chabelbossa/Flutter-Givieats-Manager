import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../config/theme.dart';
import '../../../core/responsive.dart';
import '../../../services/association_service.dart';
import '../../../services/donation_service.dart';

class _KeyFigure {
  final int id;
  final String stat;
  final String text;
  final List<Color> gradient;
  const _KeyFigure(this.id, this.stat, this.text, this.gradient);
}

class _Statistic {
  final int id;
  final String value;
  final String label;
  final List<Color> gradient;
  const _Statistic(this.id, this.value, this.label, this.gradient);
}

class _Association {
  final int id;
  final String name;
  final String description;
  final List<Color> gradient;
  const _Association(this.id, this.name, this.description, this.gradient);
}

const String _kPending = '—';
const String _kPendingSub = '(donnée en cours)';

const _defaultKeyFigures = [
  _KeyFigure(1, _kPending, _kPendingSub, [Color(0xD9FF9800), Color(0xD9F57C00)]),
  _KeyFigure(2, _kPending, _kPendingSub, [Color(0xFF7B1FA2), Color(0xFF9C27B0)]),
  _KeyFigure(3, _kPending, _kPendingSub, [Color(0xD943A047), Color(0xD966BB6A)]),
  _KeyFigure(4, _kPending, _kPendingSub, [Color(0xFFFFAF3B), Color(0xFFFF9239)]),
];

const _defaultStatistics = [
  _Statistic(1, _kPending, _kPendingSub, [Color(0xFFE91E63), Color(0xFFFF5252)]),
  _Statistic(2, _kPending, _kPendingSub, [Color(0xFF7B1FA2), Color(0xFF9C27B0)]),
  _Statistic(3, _kPending, _kPendingSub, [Color(0xFFFF9800), Color(0xFFF57C00)]),
];

const _defaultAssociations = <_Association>[];

const _gradientPool = [
  [Color(0xFFE91E63), Color(0xFFFF5252)],
  [Color(0xFF7B1FA2), Color(0xFF9C27B0)],
  [Color(0xFFFF9800), Color(0xFFF57C00)],
  [Color(0xFF43A047), Color(0xFF66BB6A)],
  [Color(0xFFFFAF3B), Color(0xFFFF9239)],
  [Color(0xFF2196F3), Color(0xFF42A5F5)],
];

class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key});

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  String _activeTab = 'chiffres';
  bool _isLoading = true;

  static final AssociationService _associationService = AssociationService();
  static final DonationService _donationService = DonationService();

  List<_KeyFigure> _keyFigures = List.from(_defaultKeyFigures);
  List<_Statistic> _statistics = List.from(_defaultStatistics);
  List<_Association> _associations = List.from(_defaultAssociations);

  static const _tabs = [
    {'key': 'chiffres', 'label': 'Chiffres clés'},
    {'key': 'statistiques', 'label': 'Statistiques'},
    {'key': 'associations', 'label': 'Asso partenaires'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _associationService.fetchInfosChiffresCles()
            .timeout(const Duration(seconds: 6), onTimeout: () => <Map<String, dynamic>>[])
            .catchError((_) => <Map<String, dynamic>>[]),
        _associationService.fetchInfosStats()
            .timeout(const Duration(seconds: 6), onTimeout: () => <Map<String, dynamic>>[])
            .catchError((_) => <Map<String, dynamic>>[]),
        _associationService.fetchAssociationPartenaires()
            .timeout(const Duration(seconds: 6), onTimeout: () => <Map<String, dynamic>>[])
            .catchError((_) => <Map<String, dynamic>>[]),
        _donationService.fetchImpactSocial()
            .timeout(const Duration(seconds: 6), onTimeout: () => null)
            .catchError((_) => null),
      ]);

      final chiffresCles = results[0] as List<Map<String, dynamic>>;
      final stats = results[1] as List<Map<String, dynamic>>;
      final associations = results[2] as List<Map<String, dynamic>>;
      final impact = results[3] as Map<String, dynamic>?;

      if (mounted) {
        setState(() {
          if (chiffresCles.isNotEmpty) {
            _keyFigures = chiffresCles.asMap().entries.map((entry) {
              final item = entry.value;
              final i = entry.key;
              return _KeyFigure(
                i + 1,
                (item['chiffre'] ?? item['stat'] ?? item['valeur'] ?? '').toString(),
                (item['description'] ?? item['texte'] ?? item['text'] ?? '').toString(),
                _gradientPool[i % _gradientPool.length],
              );
            }).toList();
          }

          if (stats.isNotEmpty) {
            _statistics = stats.asMap().entries.map((entry) {
              final item = entry.value;
              final i = entry.key;
              return _Statistic(
                i + 1,
                (item['valeur'] ?? item['value'] ?? item['chiffre'] ?? '').toString(),
                (item['label'] ?? item['description'] ?? item['texte'] ?? '').toString(),
                _gradientPool[i % _gradientPool.length],
              );
            }).toList();
          } else if (impact != null) {
            final impactStats = <_Statistic>[];
            if (impact['repasOfferts'] != null) {
              impactStats.add(_Statistic(1, impact['repasOfferts'].toString(), 'Repas offerts ce mois', _gradientPool[0]));
            }
            if (impact['associationsAidees'] != null) {
              impactStats.add(_Statistic(2, impact['associationsAidees'].toString(), 'Associations aidées', _gradientPool[1]));
            }
            if (impact['beneficiaires'] != null || impact['totalBeneficiaires'] != null) {
              impactStats.add(_Statistic(3, (impact['beneficiaires'] ?? impact['totalBeneficiaires']).toString(), 'Bénéficiaires aidés', _gradientPool[2]));
            }
            if (impact['platsSuspendus'] != null) {
              impactStats.add(_Statistic(4, impact['platsSuspendus'].toString(), 'Repas offerts ce mois via plats suspendus', _gradientPool[3]));
            }
            if (impact['commandesSolidaires'] != null) {
              impactStats.add(_Statistic(5, impact['commandesSolidaires'].toString(), 'Commandes solidaires ce mois', _gradientPool[4]));
            }
            if (impact['restaurantsPartenaires'] != null) {
              impactStats.add(_Statistic(6, impact['restaurantsPartenaires'].toString(), 'Restaurants partenaires', _gradientPool[5]));
            }
            if (impactStats.isNotEmpty) {
              _statistics = impactStats;
            }
          }

          if (associations.isNotEmpty) {
            _associations = associations.asMap().entries.map((entry) {
              final item = entry.value;
              final i = entry.key;
              return _Association(
                i + 1,
                (item['nom'] ?? item['name'] ?? item['titre'] ?? '').toString(),
                (item['description'] ?? item['texte'] ?? '').toString(),
                _gradientPool[i % _gradientPool.length],
              );
            }).toList();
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
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "La mission Giveats : combattre l'insécurité alimentaire",
                    style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: _tabs.map((tab) {
                  final isActive = _activeTab == tab['key'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = tab['key']!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
                        ),
                        child: Text(
                          tab['label']!,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: Responsive.screenPadding(context),
                child: _isLoading
                    ? _buildShimmerContent(isTablet)
                    : _activeTab == 'chiffres'
                        ? _buildChiffres(isTablet)
                        : _activeTab == 'statistiques'
                            ? _buildStatistiques(isTablet)
                            : _buildAssociations(isTablet),
              ),
            ),
          ],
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

  Widget _buildShimmerContent(bool isTablet) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade50,
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isTablet ? 2 : 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isTablet ? 1.8 : 2.2,
            ),
            itemCount: 4,
            itemBuilder: (context, i) => _shimmerBox(
              width: double.infinity,
              height: double.infinity,
              radius: 16,
            ),
          ),
          const SizedBox(height: 24),
          _shimmerBox(width: double.infinity, height: 180, radius: 16),
        ],
      ),
    );
  }

  Widget _buildChiffres(bool isTablet) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isTablet ? 2 : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: isTablet ? 1.8 : 2.2,
          ),
          itemCount: _keyFigures.length,
          itemBuilder: (context, i) {
            final kf = _keyFigures[i];
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: kf.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(kf.stat, style: GoogleFonts.nunito(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(kf.text, style: GoogleFonts.nunito(fontSize: 14, color: Colors.white.withValues(alpha: 0.9), height: 1.4)),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Container(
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
              Text('En savoir plus', style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Text(
                "Giveats s'engage à combattre l'insécurité alimentaire en France en connectant les restaurants partenaires "
                "avec les associations d'aide alimentaire. Chaque commande passée sur notre plateforme contribue à offrir "
                'des repas aux personnes en situation de précarité. Notre mission est de créer un écosystème solidaire '
                "où la restauration devient un levier d'action sociale, permettant à chacun d'accéder à une alimentation "
                'de qualité. Ensemble, nous pouvons faire la différence et garantir que personne ne soit laissé de côté.',
                style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildStatistiques(bool isTablet) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 3 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isTablet ? 1.4 : 1.2,
      ),
      itemCount: _statistics.length,
      itemBuilder: (context, i) {
        final stat = _statistics[i];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: stat.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(stat.value, style: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 8),
              Text(stat.label, style: GoogleFonts.nunito(fontSize: 13, color: Colors.white.withValues(alpha: 0.9), height: 1.3), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAssociations(bool isTablet) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 3 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isTablet ? 1.0 : 0.85,
      ),
      itemCount: _associations.length,
      itemBuilder: (context, i) {
        final asso = _associations[i];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: asso.gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(asso.name, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(asso.description, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
