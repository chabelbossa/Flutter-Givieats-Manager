class MenuRestaurant {
  final String id;
  final String nom;
  final String description;
  final bool actif;
  final String type;
  final List<String> categorieIds;
  final Map<String, dynamic> raw;

  MenuRestaurant({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.actif = true,
    this.type = '',
    this.categorieIds = const [],
    this.raw = const {},
  });

  factory MenuRestaurant.fromJson(Map<String, dynamic> json) {
    return MenuRestaurant(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      actif: json['actif'] ?? json['isActive'] ?? true,
      type: (json['type'] ?? '').toString(),
      categorieIds: (json['categorieIds'] as List?)?.map((e) => e.toString()).toList() ??
          (json['categories'] as List?)?.map((e) => e is Map ? (e['id'] ?? e['@id'] ?? '').toString() : e.toString()).toList() ?? [],
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'actif': actif,
    'type': type,
  };
}

class MenuCategory {
  final String id;
  final String nom;
  final String description;
  final bool actif;
  final String menuId;
  final int ordre;
  final Map<String, dynamic> raw;

  MenuCategory({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.actif = true,
    this.menuId = '',
    this.ordre = 0,
    this.raw = const {},
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      actif: json['actif'] ?? json['isActive'] ?? true,
      menuId: (json['menuId'] ?? json['menu'] ?? '').toString(),
      ordre: json['ordre'] ?? json['position'] ?? 0,
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'actif': actif,
    if (menuId.isNotEmpty) 'menuId': menuId,
  };
}

class MenuItem {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final bool actif;
  final String categorieId;
  final String image;
  final List<String> allergenes;
  final List<String> diet;
  final String type;
  final List<String> supplementIds;
  final List<String> menuIds;
  final Map<String, dynamic> raw;

  MenuItem({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.prix = 0,
    this.actif = true,
    this.categorieId = '',
    this.image = '',
    this.allergenes = const [],
    this.diet = const [],
    this.type = '',
    this.supplementIds = const [],
    this.menuIds = const [],
    this.raw = const {},
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    final p = json['prix'] ?? json['price'] ?? 0;
    return MenuItem(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? 'Sans nom').toString(),
      description: (json['description'] ?? '').toString(),
      prix: p is double ? p : (p is int ? p.toDouble() : double.tryParse(p.toString()) ?? 0),
      actif: json['actif'] ?? json['isActive'] ?? true,
      categorieId: (json['categorieId'] ?? json['categorie'] ?? '').toString(),
      image: (json['image'] ?? json['photo'] ?? json['imageUrl'] ?? '').toString(),
      allergenes: (json['allergenes'] as List?)?.map((e) => e.toString()).toList() ?? [],
      diet: (json['diet'] as List?)?.map((e) => e.toString()).toList() ?? [],
      type: (json['type'] ?? json['typeItem'] ?? '').toString(),
      supplementIds: (json['supplementIds'] as List?)?.map((e) => e.toString()).toList() ?? [],
      menuIds: (json['menuIds'] as List?)?.map((e) => e.toString()).toList() ?? [],
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'prix': prix,
    'actif': actif,
    if (categorieId.isNotEmpty) 'categorieId': categorieId,
    'allergenes': allergenes,
    'diet': diet,
    'type': type,
    'supplementIds': supplementIds,
  };
}

class MenuExtra {
  final String id;
  final String nom;
  final String description;
  final double prix;
  final bool actif;
  final bool obligatoire;
  final bool multiple;
  final int min;
  final int max;
  final String groupeId;
  final String image;
  final Map<String, dynamic> raw;

  MenuExtra({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.prix = 0,
    this.actif = true,
    this.obligatoire = false,
    this.multiple = false,
    this.min = 0,
    this.max = 0,
    this.groupeId = '',
    this.image = '',
    this.raw = const {},
  });

  factory MenuExtra.fromJson(Map<String, dynamic> json) {
    final p = json['prix'] ?? json['price'] ?? 0;
    return MenuExtra(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      prix: p is double ? p : (p is int ? p.toDouble() : double.tryParse(p.toString()) ?? 0),
      actif: json['actif'] ?? json['isActive'] ?? true,
      obligatoire: json['obligatoire'] ?? false,
      multiple: json['multiple'] ?? false,
      min: json['min'] ?? 0,
      max: json['max'] ?? 0,
      groupeId: (json['groupeId'] ?? json['groupe'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'prix': prix,
    'actif': actif,
    'obligatoire': obligatoire,
    'multiple': multiple,
    'min': min,
    'max': max,
    if (groupeId.isNotEmpty) 'groupeId': groupeId,
  };
}

class MenuGroupeExtra {
  final String id;
  final String nom;
  final String description;
  final String type;
  final bool obligatoire;
  final int min;
  final int? max;
  final int? maxPerItem;
  final List<String> supplementIds;
  final List<ContextualPrice> contextualPrices;
  final List<String> subGroupIds;
  final Map<String, dynamic> raw;

  MenuGroupeExtra({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.type = 'multiple',
    this.obligatoire = false,
    this.min = 0,
    this.max,
    this.maxPerItem,
    this.supplementIds = const [],
    this.contextualPrices = const [],
    this.subGroupIds = const [],
    this.raw = const {},
  });

  factory MenuGroupeExtra.fromJson(Map<String, dynamic> json) {
    final ctxPrices = (json['contextualPrices'] as List?)
        ?.map((e) => ContextualPrice.fromJson(e as Map<String, dynamic>))
        .toList() ?? [];
    return MenuGroupeExtra(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? 'multiple').toString(),
      obligatoire: json['obligatoire'] ?? false,
      min: json['min'] ?? 0,
      max: json['max'],
      maxPerItem: json['maxPerItem'],
      supplementIds: (json['supplementIds'] as List?)?.map((e) => e.toString()).toList() ?? [],
      contextualPrices: ctxPrices,
      subGroupIds: (json['subGroupIds'] as List?)?.map((e) => e.toString()).toList() ?? [],
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'type': type,
    'obligatoire': obligatoire,
    'min': min,
    if (max != null) 'max': max,
    if (maxPerItem != null) 'maxPerItem': maxPerItem,
    'supplementIds': supplementIds,
    if (contextualPrices.isNotEmpty)
      'contextualPrices': contextualPrices.map((e) => e.toJson()).toList(),
    if (subGroupIds.isNotEmpty) 'subGroupIds': subGroupIds,
  };
}

class ContextualPrice {
  final String supplementId;
  final String groupId;
  final double price;

  ContextualPrice({
    required this.supplementId,
    required this.groupId,
    required this.price,
  });

  factory ContextualPrice.fromJson(Map<String, dynamic> json) {
    final p = json['price'] ?? json['prix'] ?? 0;
    return ContextualPrice(
      supplementId: (json['supplementId'] ?? '').toString(),
      groupId: (json['groupId'] ?? '').toString(),
      price: p is num ? p.toDouble() : double.tryParse(p.toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'supplementId': supplementId,
    'groupId': groupId,
    'price': price,
  };
}
