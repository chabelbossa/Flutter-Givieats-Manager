class DeliveryProvider {
  final String id;
  final String? apiId;
  final String nom;
  final List<String> livraisons;
  final double? fraisLivraison;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DeliveryProvider({
    required this.id,
    this.apiId,
    required this.nom,
    this.livraisons = const [],
    this.fraisLivraison,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryProvider.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] ?? json['@id'] ?? '').toString();
    final cleanId = rawId.replaceAll(RegExp(r'.*/'), '');
    return DeliveryProvider(
      id: cleanId,
      apiId: json['@id']?.toString(),
      nom: json['nom'] ?? json['name'] ?? '',
      livraisons: (json['livraisons'] is List)
          ? (json['livraisons'] as List).map((e) => e.toString()).toList()
          : [],
      fraisLivraison: json['fraisLivraison'] != null
          ? (json['fraisLivraison'] is num ? json['fraisLivraison'].toDouble() : double.tryParse(json['fraisLivraison'].toString()))
          : null,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  bool get isStuart => nom.toLowerCase().contains('stuart');
  bool get isUberEats => nom.toLowerCase().contains('uber');

  String get displayName {
    if (isStuart) return 'Stuart';
    if (isUberEats) return 'Uber Eats';
    return nom;
  }

  String get iconAsset {
    if (isStuart) return 'stuart';
    if (isUberEats) return 'uber';
    return 'default';
  }
}

class DeliveryFee {
  final String id;
  final String? apiId;
  final String? prestataireId;
  final double? montant;
  final String? devise;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DeliveryFee({
    required this.id,
    this.apiId,
    this.prestataireId,
    this.montant,
    this.devise,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryFee.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] ?? json['@id'] ?? '').toString();
    final cleanId = rawId.replaceAll(RegExp(r'.*/'), '');
    final prestaIri = json['prestataire'];
    final prestaId = prestaIri is String ? prestaIri.replaceAll(RegExp(r'.*/'), '') : prestaIri?.toString();
    return DeliveryFee(
      id: cleanId,
      apiId: json['@id']?.toString(),
      prestataireId: prestaId,
      montant: json['montant'] != null
          ? (json['montant'] is num ? json['montant'].toDouble() : double.tryParse(json['montant'].toString()))
          : null,
      devise: json['devise'] ?? json['currency'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }
}

class LivraisonCommande {
  final String id;
  final String? apiId;
  final String? commandeClientId;
  final String? prestataireId;
  final String? prestataireName;
  final String? pays;
  final String? contactLivreur;
  final String? telephoneLivreur;
  final String? nomLivreur;
  final String? trackingMapLink;
  final String? statut;
  final String? createdBy;
  final DateTime? createdAt;

  LivraisonCommande({
    required this.id,
    this.apiId,
    this.commandeClientId,
    this.prestataireId,
    this.prestataireName,
    this.pays,
    this.contactLivreur,
    this.telephoneLivreur,
    this.nomLivreur,
    this.trackingMapLink,
    this.statut,
    this.createdBy,
    this.createdAt,
  });

  factory LivraisonCommande.fromJson(Map<String, dynamic> json) {
    final rawId = (json['id'] ?? json['@id'] ?? '').toString();
    final cleanId = rawId.replaceAll(RegExp(r'.*/'), '');
    final cmdIri = json['commandeClient'];
    final cmdId = cmdIri is String ? cmdIri.replaceAll(RegExp(r'.*/'), '') : cmdIri?['id']?.toString();
    final prestaIri = json['prestataire'];
    String? prestaId;
    String? prestaName;
    if (prestaIri is Map) {
      prestaId = (prestaIri['id'] ?? prestaIri['@id'] ?? '').toString().replaceAll(RegExp(r'.*/'), '');
      prestaName = prestaIri['nom'] ?? prestaIri['name'];
    } else if (prestaIri is String) {
      prestaId = prestaIri.replaceAll(RegExp(r'.*/'), '');
    }

    final contact = json['contactLivreur'];
    String? phone;
    String? name;
    if (contact is Map) {
      phone = contact['telephone'] ?? contact['phone'];
      name = contact['nom'] ?? contact['name'];
    } else if (contact is String) {
      phone = contact;
    }

    return LivraisonCommande(
      id: cleanId,
      apiId: json['@id']?.toString(),
      commandeClientId: cmdId,
      prestataireId: prestaId,
      prestataireName: prestaName,
      pays: json['pays'] is String ? json['pays'] : (json['pays'] is Map ? json['pays']['nom'] : null),
      contactLivreur: contact?.toString(),
      telephoneLivreur: phone ?? json['telephoneLivreur'] ?? json['contactLivreur'],
      nomLivreur: name ?? json['nomLivreur'],
      trackingMapLink: json['trackingMapLink'],
      statut: json['statut'] ?? json['status'],
      createdBy: json['createdBy'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  bool get hasTrackingLink => trackingMapLink != null && trackingMapLink!.isNotEmpty;
  bool get hasDriverContact => (nomLivreur != null && nomLivreur!.isNotEmpty) || (telephoneLivreur != null && telephoneLivreur!.isNotEmpty);
}
