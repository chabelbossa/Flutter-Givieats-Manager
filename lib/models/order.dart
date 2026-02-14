class OrderItemTopping {
  final String nom;
  final double prix;
  final List<OrderItemTopping> sousToppings;

  OrderItemTopping({
    required this.nom,
    this.prix = 0.0,
    this.sousToppings = const [],
  });

  factory OrderItemTopping.fromJson(dynamic json) {
    if (json is String) {
      return OrderItemTopping(nom: json);
    }
    if (json is Map<String, dynamic>) {
      return OrderItemTopping(
        nom: json['nom'] ?? '',
        prix: (json['prix'] ?? 0).toDouble(),
        sousToppings: (json['sousToppings'] as List?)
                ?.map((e) => OrderItemTopping.fromJson(e))
                .toList() ??
            [],
      );
    }
    return OrderItemTopping(nom: json.toString());
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prix': prix,
        if (sousToppings.isNotEmpty)
          'sousToppings': sousToppings.map((e) => e.toJson()).toList(),
      };

  double get totalPrice {
    double total = prix;
    for (final st in sousToppings) {
      total += st.prix;
    }
    return total;
  }
}

class OrderItem {
  final String nom;
  final double prix;
  final int quantite;
  final String? infos;
  final String? image;
  final String? commentaire;
  final List<OrderItemTopping> toppings;

  OrderItem({
    required this.nom,
    required this.prix,
    this.quantite = 1,
    this.infos,
    this.image,
    this.commentaire,
    this.toppings = const [],
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      nom: json['nom'] ?? '',
      prix: (json['prix'] ?? 0).toDouble(),
      quantite: json['quantite'] ?? json['quantity'] ?? 1,
      infos: json['infos'] ?? json['description'],
      image: json['image'],
      commentaire: json['commentaire'] ?? json['comment'],
      toppings: (json['toppings'] as List?)
              ?.map((e) => OrderItemTopping.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prix': prix,
        'quantite': quantite,
        if (infos != null) 'infos': infos,
        if (image != null) 'image': image,
        if (commentaire != null) 'commentaire': commentaire,
        'toppings': toppings.map((e) => e.toJson()).toList(),
      };

  double get toppingsTotal {
    double total = 0;
    for (final t in toppings) {
      total += t.totalPrice;
    }
    return total;
  }

  double get subtotal {
    return (prix + toppingsTotal) * (quantite > 0 ? quantite : 1);
  }
}

class Order {
  final String id;
  final String? apiId;
  final String client;
  final String? clientId;
  final String telephone;
  final DateTime date;
  final String? heure;
  final DateTime? dateSaisie;
  final DateTime? dateService;
  final double prix;
  final String type;
  final String etat;
  final String? etatReel;
  final String numeroCommande;
  final String? groupId;
  final String? groupRole;
  final bool commandeGroupee;
  final bool emergency;
  final String? serviceStatus;
  final String? deliveryStatus;
  final List<OrderItem> repas;
  final int? nombrePersonnes;
  final String? tableNumber;
  final DateTime? reservationPour;
  final String? reservationPourLabel;
  final String? commentaire;
  final String? etatFacture;
  final double? empreinteCB;
  final bool? terrasse;
  final bool? repasSolidaire;
  final Map<String, dynamic>? livreur;
  final String? trackingMapLink;
  final String? deliveryProviderId;
  final String? deliveryProviderName;
  final String? qrCode;
  final bool? listeAttente;
  final int? listeAttentePosition;
  final int? listeAttenteTotale;
  final int? serviceStartedAt;
  final int? serviceDurationMin;
  final int? serviceExtraMin;
  final int? prepTime;
  final bool? avecCouverts;
  final String source;

  Order({
    required this.id,
    this.apiId,
    required this.client,
    this.clientId,
    this.telephone = '',
    required this.date,
    this.heure,
    this.dateSaisie,
    this.dateService,
    required this.prix,
    required this.type,
    required this.etat,
    this.etatReel,
    required this.numeroCommande,
    this.groupId,
    this.groupRole,
    this.commandeGroupee = false,
    this.emergency = false,
    this.serviceStatus,
    this.deliveryStatus,
    this.repas = const [],
    this.nombrePersonnes,
    this.tableNumber,
    this.reservationPour,
    this.reservationPourLabel,
    this.commentaire,
    this.etatFacture,
    this.empreinteCB,
    this.terrasse,
    this.repasSolidaire,
    this.livreur,
    this.trackingMapLink,
    this.deliveryProviderId,
    this.deliveryProviderName,
    this.qrCode,
    this.listeAttente,
    this.listeAttentePosition,
    this.listeAttenteTotale,
    this.serviceStartedAt,
    this.serviceDurationMin,
    this.serviceExtraMin,
    this.prepTime,
    this.avecCouverts,
    this.source = 'local',
  });

  bool get isGroupHost => groupRole == 'hote';
  bool get isGroupGuest => groupRole == 'guest';
  bool get isGrouped =>
      commandeGroupee || (groupId != null && groupId!.isNotEmpty);
  bool get isCancelled {
    final ef = (etatFacture ?? '').toLowerCase();
    return ef.contains('annul') && !etat.toLowerCase().contains('traité');
  }

  String get typeLabel {
    switch (type.toLowerCase()) {
      case 'livraison':
        return 'Livraison';
      case 'a_emporter':
      case 'à emporter':
        return 'À emporter';
      case 'reservation':
      case 'réservation':
        return 'Réservation';
      case 'sur_place':
        return 'Sur place';
      default:
        return type;
    }
  }

  static final _resNumRe = RegExp(r'GE-RES|réservation|reservation', caseSensitive: false);
  static final _empNumRe = RegExp(r'GE-EMP|emporter|takeaway', caseSensitive: false);
  static final _livNumRe = RegExp(r'GE-LIV|livraison|delivery', caseSensitive: false);

  bool matchesTypeFilter(String filter) {
    if (filter == 'all') return true;
    final t = type.toLowerCase();
    final num = numeroCommande;
    switch (filter) {
      case 'livraison':
        return t == 'livraison' || t == 'delivery' || _livNumRe.hasMatch(num);
      case 'emporter':
        return t == 'à emporter' || t == 'a_emporter' || t == 'takeaway' || _empNumRe.hasMatch(num);
      case 'reservation':
        return t == 'réservation' || t == 'reservation' || t == 'sur_place' || _resNumRe.hasMatch(num);
      default:
        return true;
    }
  }

  bool _isServiceExpired() {
    final ds = dateService ?? reservationPour;
    if (ds == null) return false;
    return ds.isBefore(DateTime.now());
  }

  bool matchesStatusFilter(String statusColumn) {
    if (statusColumn == 'all') return true;
    final e = etat.toLowerCase();
    final ef = (etatFacture ?? '').toLowerCase();
    final er = (etatReel ?? '').toLowerCase();
    final ss = serviceStatus;
    final ds = deliveryStatus;

    switch (statusColumn) {
      case 'upcoming':
        if (ef.contains('annul')) {
          return !_isServiceExpired();
        }
        if (!e.contains('nouvelle')) return false;
        return !_isServiceExpired();

      case 'pending':
        if (ef.contains('annul') && !e.contains('traité')) {
          if (_isServiceExpired() || e.contains('nouvelle')) return false;
          return true;
        }
        if (_isServiceExpired() && e.contains('nouvelle')) return false;
        return e.contains('en attente de préparation') || e.contains('traiter');

      case 'service':
        if (_isServiceExpired() && e.contains('nouvelle')) return false;
        return e.contains('cours de service') ||
            e.contains('en cuisine') ||
            e.contains('en préparation') ||
            e.contains('prêt') ||
            (ss != null && ss.isNotEmpty && !e.contains('traité') && !e.contains('nouvelle'));

      case 'completed':
        if (e.contains('nouvelle') && _isServiceExpired()) return true;
        if (ef.contains('annul')) return true;
        return e.contains('traité') ||
            er.contains('servi au') ||
            er.contains('clôturé') ||
            er.contains('livré') ||
            er.contains('annul') ||
            er.contains('refus') ||
            (ds != null && ds.isNotEmpty);

      default:
        return true;
    }
  }

  static String _resolveType(Map<String, dynamic> json) {
    final raw = json['type'] ?? json['orderType'] ?? json['typeCommande'] ?? json['modeCommande'];
    if (raw != null && raw.toString().isNotEmpty) {
      final t = raw.toString().toLowerCase().trim();
      if (t.contains('réservation') || t.contains('reservation') || t == 'sur_place') return 'réservation';
      if (t.contains('emporter') || t == 'a_emporter' || t == 'takeaway') return 'à emporter';
      if (t.contains('livraison') || t == 'delivery') return 'livraison';
      return raw.toString();
    }
    final num = (json['numeroCommande'] ?? json['orderNumber'] ?? '').toString();
    if (_resNumRe.hasMatch(num)) return 'réservation';
    if (_empNumRe.hasMatch(num)) return 'à emporter';
    if (_livNumRe.hasMatch(num)) return 'livraison';
    if (json['tableNumber'] != null || json['reservationPour'] != null || json['nombrePersonnes'] != null) return 'réservation';
    if (json['livreur'] != null) return 'livraison';
    return 'livraison';
  }

  static List<OrderItem> _parseRepas(dynamic raw) {
    if (raw == null) return [];
    if (raw is! List) return [];
    final items = <OrderItem>[];
    for (final e in raw) {
      try {
        if (e is Map<String, dynamic>) {
          items.add(OrderItem.fromJson(e));
        } else if (e is Map) {
          items.add(OrderItem.fromJson(Map<String, dynamic>.from(e)));
        }
      } catch (_) {
        continue;
      }
    }
    return items;
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    DateTime? parseDateService() {
      final ds = json['dateService'] ?? json['serviceDate'];
      if (ds == null) return null;
      return DateTime.tryParse(ds.toString().replaceAll(' ', 'T'));
    }

    DateTime? parseDateSaisie() {
      final ds = json['dateSaisie'] ?? json['entryDate'];
      if (ds == null) return null;
      return DateTime.tryParse(ds.toString().replaceAll(' ', 'T'));
    }

    return Order(
      id: json['id']?.toString() ?? '',
      apiId: json['apiId']?.toString() ?? json['@id']?.toString(),
      client: json['client'] ?? json['clientName'] ?? '',
      clientId: json['clientId'],
      telephone: json['telephone'] ?? json['phone'] ?? '',
      date: DateTime.tryParse(
              json['date'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
      heure: json['heure'],
      dateSaisie: parseDateSaisie(),
      dateService: parseDateService(),
      prix: (json['prix'] ?? json['totalPrice'] ?? 0).toDouble(),
      type: _resolveType(json),
      etat: json['etat'] ?? json['status'] ?? '',
      etatReel: json['etatReel'] ?? json['realStatus'],
      numeroCommande: json['numeroCommande'] ?? json['orderNumber'] ?? '',
      groupId: json['groupId'],
      groupRole: json['groupRole'],
      commandeGroupee: json['commandeGroupee'] ?? false,
      emergency: json['emergency'] ?? json['urgent'] ?? false,
      serviceStatus: json['serviceStatus'],
      deliveryStatus: json['deliveryStatus'],
      repas: _parseRepas(json['repas']),
      nombrePersonnes: json['nombrePersonnes'] != null
          ? int.tryParse(json['nombrePersonnes'].toString())
          : json['guestCount'],
      tableNumber: json['tableNumber']?.toString(),
      reservationPour: json['reservationPour'] != null
          ? DateTime.tryParse(json['reservationPour'].toString())
          : null,
      reservationPourLabel: json['reservationPour'] is String
          ? json['reservationPour']
          : null,
      commentaire: json['commentaire'] ?? json['comment'],
      etatFacture: json['etatFacture'] ?? json['invoiceStatus'],
      empreinteCB: json['empreinteCB'] != null
          ? (json['empreinteCB'] is num
              ? json['empreinteCB'].toDouble()
              : double.tryParse(json['empreinteCB'].toString()))
          : null,
      terrasse: json['terrasse'],
      repasSolidaire: json['repasSolidaire'],
      livreur: json['livreur'] is Map<String, dynamic>
          ? json['livreur']
          : null,
      trackingMapLink: json['trackingMapLink'],
      deliveryProviderId: json['deliveryProviderId'] ?? json['prestataireId'],
      deliveryProviderName: json['deliveryProviderName'] ?? json['prestataireName'],
      qrCode: json['qrCode'],
      listeAttente: json['listeAttente'],
      listeAttentePosition: json['listeAttentePosition'],
      listeAttenteTotale: json['listeAttenteTotale'],
      serviceStartedAt: json['serviceStartedAt'],
      serviceDurationMin: json['serviceDurationMin'],
      serviceExtraMin: json['serviceExtraMin'],
      prepTime: json['prepTime'],
      avecCouverts: json['avecCouverts'],
      source: json['_source'] ?? 'api',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'client': client,
        if (clientId != null) 'clientId': clientId,
        'telephone': telephone,
        'date': date.toIso8601String(),
        if (heure != null) 'heure': heure,
        if (dateService != null) 'dateService': dateService!.toIso8601String(),
        'prix': prix,
        'type': type,
        'etat': etat,
        'numeroCommande': numeroCommande,
        if (groupId != null) 'groupId': groupId,
        if (groupRole != null) 'groupRole': groupRole,
        'commandeGroupee': commandeGroupee,
        'emergency': emergency,
        if (serviceStatus != null) 'serviceStatus': serviceStatus,
        if (deliveryStatus != null) 'deliveryStatus': deliveryStatus,
        'repas': repas.map((e) => e.toJson()).toList(),
        if (nombrePersonnes != null) 'nombrePersonnes': nombrePersonnes,
        if (tableNumber != null) 'tableNumber': tableNumber,
        if (commentaire != null) 'commentaire': commentaire,
        if (etatFacture != null) 'etatFacture': etatFacture,
        if (trackingMapLink != null) 'trackingMapLink': trackingMapLink,
        if (deliveryProviderId != null) 'deliveryProviderId': deliveryProviderId,
        if (deliveryProviderName != null) 'deliveryProviderName': deliveryProviderName,
      };

  Order copyWith({
    String? id,
    String? apiId,
    String? client,
    String? clientId,
    String? telephone,
    DateTime? date,
    String? heure,
    DateTime? dateSaisie,
    DateTime? dateService,
    double? prix,
    String? type,
    String? etat,
    String? etatReel,
    String? numeroCommande,
    String? groupId,
    String? groupRole,
    bool? commandeGroupee,
    bool? emergency,
    String? serviceStatus,
    String? deliveryStatus,
    List<OrderItem>? repas,
    int? nombrePersonnes,
    String? tableNumber,
    DateTime? reservationPour,
    String? reservationPourLabel,
    String? commentaire,
    String? etatFacture,
    double? empreinteCB,
    bool? terrasse,
    bool? repasSolidaire,
    Map<String, dynamic>? livreur,
    String? trackingMapLink,
    String? deliveryProviderId,
    String? deliveryProviderName,
    String? qrCode,
    bool? listeAttente,
    int? listeAttentePosition,
    int? listeAttenteTotale,
    int? serviceStartedAt,
    int? serviceDurationMin,
    int? serviceExtraMin,
    int? prepTime,
    bool? avecCouverts,
    String? source,
  }) {
    return Order(
      id: id ?? this.id,
      apiId: apiId ?? this.apiId,
      client: client ?? this.client,
      clientId: clientId ?? this.clientId,
      telephone: telephone ?? this.telephone,
      date: date ?? this.date,
      heure: heure ?? this.heure,
      dateSaisie: dateSaisie ?? this.dateSaisie,
      dateService: dateService ?? this.dateService,
      prix: prix ?? this.prix,
      type: type ?? this.type,
      etat: etat ?? this.etat,
      etatReel: etatReel ?? this.etatReel,
      numeroCommande: numeroCommande ?? this.numeroCommande,
      groupId: groupId ?? this.groupId,
      groupRole: groupRole ?? this.groupRole,
      commandeGroupee: commandeGroupee ?? this.commandeGroupee,
      emergency: emergency ?? this.emergency,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      repas: repas ?? this.repas,
      nombrePersonnes: nombrePersonnes ?? this.nombrePersonnes,
      tableNumber: tableNumber ?? this.tableNumber,
      reservationPour: reservationPour ?? this.reservationPour,
      reservationPourLabel: reservationPourLabel ?? this.reservationPourLabel,
      commentaire: commentaire ?? this.commentaire,
      etatFacture: etatFacture ?? this.etatFacture,
      empreinteCB: empreinteCB ?? this.empreinteCB,
      terrasse: terrasse ?? this.terrasse,
      repasSolidaire: repasSolidaire ?? this.repasSolidaire,
      livreur: livreur ?? this.livreur,
      trackingMapLink: trackingMapLink ?? this.trackingMapLink,
      deliveryProviderId: deliveryProviderId ?? this.deliveryProviderId,
      deliveryProviderName: deliveryProviderName ?? this.deliveryProviderName,
      qrCode: qrCode ?? this.qrCode,
      listeAttente: listeAttente ?? this.listeAttente,
      listeAttentePosition: listeAttentePosition ?? this.listeAttentePosition,
      listeAttenteTotale: listeAttenteTotale ?? this.listeAttenteTotale,
      serviceStartedAt: serviceStartedAt ?? this.serviceStartedAt,
      serviceDurationMin: serviceDurationMin ?? this.serviceDurationMin,
      serviceExtraMin: serviceExtraMin ?? this.serviceExtraMin,
      prepTime: prepTime ?? this.prepTime,
      avecCouverts: avecCouverts ?? this.avecCouverts,
      source: source ?? this.source,
    );
  }
}
