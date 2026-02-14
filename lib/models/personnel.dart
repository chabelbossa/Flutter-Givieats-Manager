class Personnel {
  final String id;
  final String prenom;
  final String nom;
  final String email;
  final String telephone;
  final String role;
  final String roleId;
  final String photoUrl;
  final bool isActive;
  final bool isOnline;
  final String createdAt;
  final Map<String, dynamic> raw;

  Personnel({
    this.id = '',
    this.prenom = '',
    this.nom = '',
    this.email = '',
    this.telephone = '',
    this.role = 'employe',
    this.roleId = '',
    this.photoUrl = '',
    this.isActive = true,
    this.isOnline = false,
    this.createdAt = '',
    this.raw = const {},
  });

  String get fullName => '$prenom $nom'.trim();

  String get initials {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }

  factory Personnel.fromJson(Map<String, dynamic> json) {
    return Personnel(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      prenom: (json['prenom'] ?? json['firstName'] ?? '').toString(),
      nom: (json['nom'] ?? json['lastName'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      telephone: (json['telephone'] ?? json['phone'] ?? '').toString(),
      role: (json['role'] ?? json['roleName'] ?? json['roles']?.first ?? 'employe').toString(),
      roleId: (json['roleId'] ?? json['roleRestaurant'] ?? '').toString(),
      photoUrl: (json['photoUrl'] ?? json['photo'] ?? json['avatar'] ?? '').toString(),
      isActive: json['isActive'] ?? json['active'] ?? json['actif'] ?? true,
      isOnline: json['isOnline'] ?? json['online'] ?? false,
      createdAt: (json['createdAt'] ?? '').toString(),
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'prenom': prenom,
    'nom': nom,
    'email': email,
    'telephone': telephone,
    'role': role,
    if (roleId.isNotEmpty) 'roleId': roleId,
    'isActive': isActive,
  };
}

class RoleRestaurant {
  final String id;
  final String nom;
  final String description;
  final List<String> permissions;
  final Map<String, dynamic> raw;

  RoleRestaurant({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.permissions = const [],
    this.raw = const {},
  });

  factory RoleRestaurant.fromJson(Map<String, dynamic> json) {
    return RoleRestaurant(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      permissions: (json['permissions'] as List?)?.map((e) => e.toString()).toList() ?? [],
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'permissions': permissions,
  };
}
