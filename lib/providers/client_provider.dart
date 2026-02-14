import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/client_service.dart';

class ClientState {
  final List<Map<String, dynamic>> clients;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? selectedClient;
  final List<Map<String, dynamic>> clientCommandes;

  const ClientState({
    this.clients = const [],
    this.isLoading = false,
    this.error,
    this.selectedClient,
    this.clientCommandes = const [],
  });

  ClientState copyWith({
    List<Map<String, dynamic>>? clients,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? selectedClient,
    List<Map<String, dynamic>>? clientCommandes,
  }) {
    return ClientState(
      clients: clients ?? this.clients,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedClient: selectedClient ?? this.selectedClient,
      clientCommandes: clientCommandes ?? this.clientCommandes,
    );
  }
}

class ClientNotifier extends StateNotifier<ClientState> {
  final ClientService _service = ClientService();

  ClientNotifier() : super(const ClientState());

  Future<void> loadClients({Map<String, dynamic>? filters}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final clients = await _service.fetchClients(filters: filters);
      state = state.copyWith(clients: clients, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadClientDetail(String restaurantId, String clientId) async {
    final detail = await _service.fetchClientDetail(restaurantId, clientId);
    final commandes = await _service.fetchClientCommandes(restaurantId, clientId);
    state = state.copyWith(selectedClient: detail, clientCommandes: commandes);
  }

  Future<bool> updateClientNotes(String restaurantId, String clientId, String notes) async {
    return await _service.updateClientNotes(restaurantId, clientId, notes);
  }

  Future<void> exportClients(String restaurantId) async {
    await _service.exportClients(restaurantId);
  }
}

final clientProvider = StateNotifierProvider<ClientNotifier, ClientState>((ref) {
  return ClientNotifier();
});
