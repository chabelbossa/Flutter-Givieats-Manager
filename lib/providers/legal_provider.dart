import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/legal_service.dart';

class LegalState {
  final String? cgv;
  final String? mentionsLegales;
  final String? politiqueConfidentialite;
  final bool isLoading;
  final String? error;
  final String? cgvVersion;
  final String? privacyVersion;
  final bool needsAcceptance;
  final String? lastAcceptedCgv;
  final String? lastAcceptedPrivacy;

  const LegalState({
    this.cgv,
    this.mentionsLegales,
    this.politiqueConfidentialite,
    this.isLoading = false,
    this.error,
    this.cgvVersion,
    this.privacyVersion,
    this.needsAcceptance = false,
    this.lastAcceptedCgv,
    this.lastAcceptedPrivacy,
  });

  LegalState copyWith({
    String? cgv,
    String? mentionsLegales,
    String? politiqueConfidentialite,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? cgvVersion,
    String? privacyVersion,
    bool? needsAcceptance,
    String? lastAcceptedCgv,
    String? lastAcceptedPrivacy,
  }) {
    return LegalState(
      cgv: cgv ?? this.cgv,
      mentionsLegales: mentionsLegales ?? this.mentionsLegales,
      politiqueConfidentialite: politiqueConfidentialite ?? this.politiqueConfidentialite,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      cgvVersion: cgvVersion ?? this.cgvVersion,
      privacyVersion: privacyVersion ?? this.privacyVersion,
      needsAcceptance: needsAcceptance ?? this.needsAcceptance,
      lastAcceptedCgv: lastAcceptedCgv ?? this.lastAcceptedCgv,
      lastAcceptedPrivacy: lastAcceptedPrivacy ?? this.lastAcceptedPrivacy,
    );
  }
}

class LegalNotifier extends StateNotifier<LegalState> {
  final LegalService _service = LegalService();

  LegalNotifier() : super(const LegalState());

  Future<void> loadCgv() async {
    if (state.cgv != null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final content = await _service.fetchCgv();
    state = state.copyWith(
      cgv: content,
      isLoading: false,
      error: content == null ? 'failed' : null,
    );
  }

  Future<void> loadMentionsLegales() async {
    if (state.mentionsLegales != null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final content = await _service.fetchMentionsLegales();
    state = state.copyWith(
      mentionsLegales: content,
      isLoading: false,
      error: content == null ? 'failed' : null,
    );
  }

  Future<void> loadPolitiqueConfidentialite() async {
    if (state.politiqueConfidentialite != null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final content = await _service.fetchPolitiqueConfidentialite();
    state = state.copyWith(
      politiqueConfidentialite: content,
      isLoading: false,
      error: content == null ? 'failed' : null,
    );
  }

  Future<void> checkLegalAcceptance() async {
    final versions = await _service.fetchLegalVersions();
    if (versions == null) return;

    final cgvVersion = versions['cgv_version'] ?? '';
    final privacyVersion = versions['privacy_version'] ?? '';

    if (cgvVersion.isEmpty && privacyVersion.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final lastCgv = prefs.getString('accepted_cgv_version');
    final lastPrivacy = prefs.getString('accepted_privacy_version');

    final needsAccept = (cgvVersion.isNotEmpty && cgvVersion != lastCgv) ||
        (privacyVersion.isNotEmpty && privacyVersion != lastPrivacy);

    state = state.copyWith(
      cgvVersion: cgvVersion,
      privacyVersion: privacyVersion,
      lastAcceptedCgv: lastCgv,
      lastAcceptedPrivacy: lastPrivacy,
      needsAcceptance: needsAccept,
    );
  }

  Future<bool> acceptTerms(String restaurantId) async {
    final success = await _service.acceptLegalTerms(restaurantId);
    if (success) {
      final prefs = await SharedPreferences.getInstance();
      if (state.cgvVersion != null && state.cgvVersion!.isNotEmpty) {
        await prefs.setString('accepted_cgv_version', state.cgvVersion!);
      }
      if (state.privacyVersion != null && state.privacyVersion!.isNotEmpty) {
        await prefs.setString('accepted_privacy_version', state.privacyVersion!);
      }
      state = state.copyWith(
        needsAcceptance: false,
        lastAcceptedCgv: state.cgvVersion,
        lastAcceptedPrivacy: state.privacyVersion,
      );
    }
    return success;
  }
}

final legalProvider = StateNotifierProvider<LegalNotifier, LegalState>((ref) {
  return LegalNotifier();
});
