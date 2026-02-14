import '../config/constants.dart';

import '../models/delivery.dart';
import 'api_client.dart';
import 'demo_mode_service.dart';

class DeliveryService {
  final ApiClient _api = ApiClient();
  final DemoModeService _demo = DemoModeService();

  Future<List<DeliveryProvider>> fetchProviders() async {
    if (_demo.isDemoMode) return [];
    final response = await _api.get(ApiConstants.prestatairesLivraison);
    return _api.parseCollection(response.data, DeliveryProvider.fromJson);
  }

  Future<List<DeliveryFee>> fetchFees() async {
    if (_demo.isDemoMode) return [];
    final response = await _api.get(ApiConstants.fraisLivraisons);
    return _api.parseCollection(response.data, DeliveryFee.fromJson);
  }

  Future<List<LivraisonCommande>> fetchLivraisons() async {
    if (_demo.isDemoMode) return [];
    final response = await _api.get(ApiConstants.livraisonCommandes);
    return _api.parseCollection(response.data, LivraisonCommande.fromJson);
  }

  Future<LivraisonCommande?> fetchLivraisonForOrder(String commandeId) async {
    if (_demo.isDemoMode) return null;
    try {
      final response = await _api.get(
        ApiConstants.livraisonCommandes,
        queryParameters: {'commandeClient': '/api/commandes-clients/$commandeId'},
      );
      final items = _api.parseCollection(response.data, LivraisonCommande.fromJson);
      return items.isNotEmpty ? items.first : null;
    } catch (_) {
      return null;
    }
  }

  Future<LivraisonCommande> createLivraison({
    required String commandeClientId,
    required String prestataireId,
  }) async {
    if (_demo.isDemoMode) {
      return LivraisonCommande(
        id: 'demo-livraison-${DateTime.now().millisecondsSinceEpoch}',
        statut: 'en_attente',
        prestataireId: prestataireId,
      );
    }
    final data = {
      'commandeClient': '/api/commandes-clients/$commandeClientId',
      'prestataire': '/api/prestataire%20livraison%20commandes/$prestataireId',
    };
    final response = await _api.post(ApiConstants.livraisonCommandeNew, data: data);
    return LivraisonCommande.fromJson(response.data);
  }

  Future<LivraisonCommande?> dispatchToProvider({
    required String commandeClientId,
    required String prestataireId,
  }) async {
    if (_demo.isDemoMode) return null;
    try {
      return await createLivraison(
        commandeClientId: commandeClientId,
        prestataireId: prestataireId,
      );
    } catch (_) {
      return null;
    }
  }

  Future<LivraisonCommande?> autoDispatch({
    required String commandeClientId,
    required List<DeliveryProvider> providers,
    required List<DeliveryFee> fees,
  }) async {
    if (_demo.isDemoMode) return null;
    if (providers.isEmpty) return null;

    final ranked = _rankProviders(providers, fees);

    for (final provider in ranked) {
      final result = await dispatchToProvider(
        commandeClientId: commandeClientId,
        prestataireId: provider.id,
      );
      if (result != null) return result;
    }
    return null;
  }

  List<DeliveryProvider> _rankProviders(
    List<DeliveryProvider> providers,
    List<DeliveryFee> fees,
  ) {
    final feeByProvider = <String, double>{};
    for (final fee in fees) {
      if (fee.prestataireId != null && fee.montant != null) {
        feeByProvider[fee.prestataireId!] = fee.montant!;
      }
    }

    final sorted = List<DeliveryProvider>.from(providers);
    sorted.sort((a, b) {
      final feeA = feeByProvider[a.id] ?? double.maxFinite;
      final feeB = feeByProvider[b.id] ?? double.maxFinite;
      return feeA.compareTo(feeB);
    });

    return sorted;
  }
}
