import '../config/constants.dart';
import 'api_client.dart';
import 'demo_data_source.dart';
import 'demo_mode_service.dart';

class DashboardStats {
  final int totalCommandes;
  final double chiffreAffaires;
  final int commandesLivraison;
  final int commandesAEmporter;
  final int commandesReservation;
  final int commandesSurPlace;
  final int commandesEnCours;
  final int commandesTerminees;
  final int commandesAnnulees;
  final double panierMoyen;
  final double noteMoyenne;
  final int nouveauxClients;
  final Map<String, dynamic> raw;

  DashboardStats({
    this.totalCommandes = 0,
    this.chiffreAffaires = 0,
    this.commandesLivraison = 0,
    this.commandesAEmporter = 0,
    this.commandesReservation = 0,
    this.commandesSurPlace = 0,
    this.commandesEnCours = 0,
    this.commandesTerminees = 0,
    this.commandesAnnulees = 0,
    this.panierMoyen = 0,
    this.noteMoyenne = 0,
    this.nouveauxClients = 0,
    this.raw = const {},
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalCommandes: _toInt(json['totalCommandes'] ?? json['total_commandes'] ?? json['nombreCommandes'] ?? json['commandesHonorees']),
      chiffreAffaires: _toDouble(json['chiffreAffaires'] ?? json['chiffre_affaires'] ?? json['revenue'] ?? json['encaissements']),
      commandesLivraison: _toInt(json['commandesLivraison'] ?? json['commandes_livraison'] ?? json['livraison']),
      commandesAEmporter: _toInt(json['commandesAEmporter'] ?? json['commandes_a_emporter'] ?? json['aEmporter']),
      commandesReservation: _toInt(json['commandesReservation'] ?? json['commandes_reservation'] ?? json['reservation']),
      commandesSurPlace: _toInt(json['commandesSurPlace'] ?? json['commandes_sur_place'] ?? json['surPlace']),
      commandesEnCours: _toInt(json['commandesEnCours'] ?? json['commandes_en_cours'] ?? json['enCours']),
      commandesTerminees: _toInt(json['commandesTerminees'] ?? json['commandes_terminees'] ?? json['terminees']),
      commandesAnnulees: _toInt(json['commandesAnnulees'] ?? json['commandes_annulees'] ?? json['annulees'] ?? json['commandesManquees']),
      panierMoyen: _toDouble(json['panierMoyen'] ?? json['panier_moyen'] ?? json['averageBasket'] ?? json['prixMoyen']),
      noteMoyenne: _toDouble(json['noteMoyenne'] ?? json['note_moyenne'] ?? json['averageRating']),
      nouveauxClients: _toInt(json['nouveauxClients'] ?? json['nouveaux_clients'] ?? json['newClients']),
      raw: json,
    );
  }

  static int _toInt(dynamic v) => v is int ? v : (v is double ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0);
  static double _toDouble(dynamic v) => v is double ? v : (v is int ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0);
}

class DashboardService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<DashboardStats?> fetchStats({String? restaurantId, String? dateDebut, String? dateFin}) async {
    if (_demo.isDemoMode) {
      return DashboardStats.fromJson(DemoDataSource.dashboardStats);
    }
    final restId = restaurantId ?? _api.restaurantId;
    if (restId == null) return null;
    try {
      final data = <String, dynamic>{};
      if (dateDebut != null) data['dateDebut'] = dateDebut;
      if (dateFin != null) data['dateFin'] = dateFin;

      final response = await _api.post(
        ApiConstants.dashboardStats(restId),
        data: data.isNotEmpty ? data : {},
      );
      final responseData = response.data;
      final statsData = responseData is Map<String, dynamic> && responseData.containsKey('stats')
          ? responseData['stats'] as Map<String, dynamic>
          : (responseData is Map<String, dynamic> ? responseData : <String, dynamic>{});
      return DashboardStats.fromJson(statsData);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchRandomFeedback() async {
    if (_demo.isDemoMode) {
      return DemoDataSource.randomFeedback;
    }
    try {
      final response = await _api.get(ApiConstants.feedbacksRandomDaily);
      return response.data;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchRandomComment() async {
    if (_demo.isDemoMode) {
      return DemoDataSource.randomComment;
    }
    try {
      final response = await _api.get(ApiConstants.commentairesRandomDaily);
      return response.data;
    } catch (_) {
      return null;
    }
  }
}
