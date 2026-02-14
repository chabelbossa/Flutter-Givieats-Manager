class Restaurant {
  final String? id;
  final String nom;
  final String? adresse;
  final String? ville;
  final String? codePostal;
  final String? telephone;
  final String? telephoneReservation;
  final String? email;
  final String? siret;
  final String? description;
  final String? precisions;
  final String? histoire;
  final String? logoUrl;
  final String? photoUrl;
  final List<String> photosPlats;
  final List<String> photos;
  final String? typeCuisine;
  final String? typeId;
  final List<String> tags;
  final List<String> tagIds;
  final Map<String, dynamic>? horaires;
  final bool livraisonActive;
  final bool aEmporterActive;
  final bool surPlaceActive;
  final List<String> modeCommande;
  final List<String> cartesAcceptees;
  final List<String> detailsRestaurant;
  final String? pays;
  final List<String> unavailableDates;

  Restaurant({
    this.id,
    required this.nom,
    this.adresse,
    this.ville,
    this.codePostal,
    this.telephone,
    this.telephoneReservation,
    this.email,
    this.siret,
    this.description,
    this.precisions,
    this.histoire,
    this.logoUrl,
    this.photoUrl,
    this.photosPlats = const [],
    this.photos = const [],
    this.typeCuisine,
    this.typeId,
    this.tags = const [],
    this.tagIds = const [],
    this.horaires,
    this.livraisonActive = true,
    this.aEmporterActive = true,
    this.surPlaceActive = true,
    this.modeCommande = const [],
    this.cartesAcceptees = const [],
    this.detailsRestaurant = const [],
    this.pays,
    this.unavailableDates = const [],
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    String? id = json['id']?.toString();
    if (id == null || id.isEmpty) {
      final atId = json['@id']?.toString() ?? '';
      final match = RegExp(r'/(\d+)$').firstMatch(atId);
      if (match != null) id = match.group(1);
    }

    final List<String> platPhotos = [];
    for (int i = 1; i <= 4; i++) {
      final url = json['contentUrlPhotoPlatBanniere$i']?.toString();
      if (url != null && url.isNotEmpty) platPhotos.add(url);
    }

    List<String> tagNames = [];
    List<String> tagIdsList = [];
    final rawTags = json['tags'];
    if (rawTags is List) {
      for (final t in rawTags) {
        if (t is Map) {
          final tName = t['nom']?.toString() ?? t['name']?.toString() ?? t['label']?.toString();
          if (tName != null) tagNames.add(tName);
          final tId = t['@id']?.toString() ?? t['id']?.toString();
          if (tId != null) tagIdsList.add(tId);
        } else if (t is String) {
          tagNames.add(t);
        }
      }
    }

    String? typeLabel;
    String? typeIdStr;
    final rawType = json['type'];
    if (rawType is Map) {
      typeLabel = rawType['nom']?.toString() ?? rawType['name']?.toString() ?? rawType['label']?.toString();
      typeIdStr = rawType['@id']?.toString() ?? rawType['id']?.toString();
    } else if (rawType is String) {
      typeLabel = rawType;
    }
    typeLabel ??= json['typeCuisine']?.toString();

    final modeCmd = (json['modeCommandeProposee'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final cartes = (json['carteRestaurantAccepter'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final details = (json['detailsRestaurant'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final unavail = (json['unavailableDates'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Restaurant(
      id: id,
      nom: json['nomRestaurant']?.toString() ?? json['nom']?.toString() ?? json['name']?.toString() ?? '',
      adresse: json['adressePostale']?.toString() ?? json['adresse']?.toString() ?? json['address']?.toString(),
      ville: json['ville']?.toString() ?? json['city']?.toString(),
      pays: json['pays']?.toString() ?? json['country']?.toString(),
      codePostal: json['codePostal']?.toString() ?? json['zipCode']?.toString(),
      telephone: json['numeroTelephoneRestaurant']?.toString() ?? json['telephone']?.toString() ?? json['phone']?.toString(),
      telephoneReservation: json['numeroTelephoneReservation']?.toString(),
      email: json['emailRestaurant']?.toString() ?? json['email']?.toString(),
      siret: json['numeroSiret']?.toString() ?? json['siret']?.toString(),
      description: json['description']?.toString(),
      precisions: json['precisionsAjouter']?.toString(),
      histoire: json['histoireRestaurant']?.toString(),
      logoUrl: json['contentUrlLogoRestaurant']?.toString() ?? json['logoUrl']?.toString() ?? json['logo']?.toString(),
      photoUrl: json['contentUrlPhotoRestaurant']?.toString(),
      photosPlats: platPhotos,
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
      typeCuisine: typeLabel,
      typeId: typeIdStr,
      tags: tagNames,
      tagIds: tagIdsList,
      horaires: json['horaires'] ?? json['schedule'],
      livraisonActive: modeCmd.any((m) => m.toLowerCase().contains('livraison')),
      aEmporterActive: modeCmd.any((m) => m.toLowerCase().contains('emporter')),
      surPlaceActive: modeCmd.any((m) => m.toLowerCase().contains('place')),
      modeCommande: modeCmd,
      cartesAcceptees: cartes,
      detailsRestaurant: details,
      unavailableDates: unavail,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'nomRestaurant': nom,
    if (adresse != null) 'adressePostale': adresse,
    if (telephone != null) 'numeroTelephoneRestaurant': telephone,
    if (telephoneReservation != null) 'numeroTelephoneReservation': telephoneReservation,
    if (email != null) 'emailRestaurant': email,
    if (siret != null) 'numeroSiret': siret,
    if (precisions != null) 'precisionsAjouter': precisions,
    if (histoire != null) 'histoireRestaurant': histoire,
  };

  Restaurant copyWith({
    String? id,
    String? nom,
    String? adresse,
    String? ville,
    String? codePostal,
    String? telephone,
    String? telephoneReservation,
    String? email,
    String? siret,
    String? description,
    String? precisions,
    String? histoire,
    String? logoUrl,
    String? photoUrl,
    List<String>? photosPlats,
    List<String>? photos,
    String? typeCuisine,
    String? typeId,
    List<String>? tags,
    List<String>? tagIds,
    Map<String, dynamic>? horaires,
    bool? livraisonActive,
    bool? aEmporterActive,
    bool? surPlaceActive,
    List<String>? modeCommande,
    List<String>? cartesAcceptees,
    List<String>? detailsRestaurant,
    String? pays,
    List<String>? unavailableDates,
  }) {
    return Restaurant(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      ville: ville ?? this.ville,
      pays: pays ?? this.pays,
      codePostal: codePostal ?? this.codePostal,
      telephone: telephone ?? this.telephone,
      telephoneReservation: telephoneReservation ?? this.telephoneReservation,
      email: email ?? this.email,
      siret: siret ?? this.siret,
      description: description ?? this.description,
      precisions: precisions ?? this.precisions,
      histoire: histoire ?? this.histoire,
      logoUrl: logoUrl ?? this.logoUrl,
      photoUrl: photoUrl ?? this.photoUrl,
      photosPlats: photosPlats ?? this.photosPlats,
      photos: photos ?? this.photos,
      typeCuisine: typeCuisine ?? this.typeCuisine,
      typeId: typeId ?? this.typeId,
      tags: tags ?? this.tags,
      tagIds: tagIds ?? this.tagIds,
      horaires: horaires ?? this.horaires,
      livraisonActive: livraisonActive ?? this.livraisonActive,
      aEmporterActive: aEmporterActive ?? this.aEmporterActive,
      surPlaceActive: surPlaceActive ?? this.surPlaceActive,
      modeCommande: modeCommande ?? this.modeCommande,
      cartesAcceptees: cartesAcceptees ?? this.cartesAcceptees,
      detailsRestaurant: detailsRestaurant ?? this.detailsRestaurant,
      unavailableDates: unavailableDates ?? this.unavailableDates,
    );
  }
}
