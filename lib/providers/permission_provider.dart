import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AccessLevel { full, readOnly, none }

class PermissionState {
  final String currentRole;
  final Map<String, AccessLevel> permissions;
  final bool isLoaded;

  const PermissionState({
    this.currentRole = 'directeur',
    this.permissions = const {},
    this.isLoaded = false,
  });

  PermissionState copyWith({
    String? currentRole,
    Map<String, AccessLevel>? permissions,
    bool? isLoaded,
  }) {
    return PermissionState(
      currentRole: currentRole ?? this.currentRole,
      permissions: permissions ?? this.permissions,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

const _permissionRouteMap = <String, String>{
  'home': '/dashboard',
  'commandes': '/commandes',
  'restaurant': '/restaurant',
  'menus': '/menus',
  'plan_table': '/plan-de-table',
  'aide_alimentaire': '/aide-alimentaire',
  'offres': '/promotions',
  'cagnotte': '/cagnotte',
  'mission': '/mission',
  'comptes': '/comptes',
  'donnees_clients': '/clients',
  'aide_support': '/aide',
};

const _routePermissionMap = <String, String>{
  '/dashboard': 'home',
  '/commandes': 'commandes',
  '/restaurant': 'restaurant',
  '/menus': 'menus',
  '/plan-de-table': 'plan_table',
  '/aide-alimentaire': 'aide_alimentaire',
  '/promotions': 'offres',
  '/cagnotte': 'cagnotte',
  '/mission': 'mission',
  '/comptes': 'comptes',
  '/clients': 'donnees_clients',
  '/aide': 'aide_support',
};

AccessLevel _parseAccessLevel(String? value) {
  if (value == null) return AccessLevel.full;
  final lower = value.toLowerCase().trim();
  if (lower.contains('aucun') || lower == 'none') return AccessLevel.none;
  if (lower.contains('lecture') || lower == 'readonly' || lower == 'read') return AccessLevel.readOnly;
  return AccessLevel.full;
}

String accessLevelToString(AccessLevel level) {
  switch (level) {
    case AccessLevel.full:
      return 'Accès complet';
    case AccessLevel.readOnly:
      return 'Lecture seule';
    case AccessLevel.none:
      return 'Aucun accès';
  }
}

Map<String, AccessLevel> _allFull() {
  return {for (final key in _permissionRouteMap.keys) key: AccessLevel.full};
}

final _defaultPermissions = <String, Map<String, AccessLevel>>{
  'directeur': _allFull(),
  'gerant': {
    'home': AccessLevel.full,
    'commandes': AccessLevel.full,
    'restaurant': AccessLevel.full,
    'menus': AccessLevel.full,
    'plan_table': AccessLevel.full,
    'aide_alimentaire': AccessLevel.readOnly,
    'offres': AccessLevel.full,
    'cagnotte': AccessLevel.readOnly,
    'mission': AccessLevel.readOnly,
    'comptes': AccessLevel.readOnly,
    'donnees_clients': AccessLevel.full,
    'aide_support': AccessLevel.full,
  },
  'manager': {
    'home': AccessLevel.full,
    'commandes': AccessLevel.full,
    'restaurant': AccessLevel.readOnly,
    'menus': AccessLevel.readOnly,
    'plan_table': AccessLevel.full,
    'aide_alimentaire': AccessLevel.readOnly,
    'offres': AccessLevel.readOnly,
    'cagnotte': AccessLevel.readOnly,
    'mission': AccessLevel.readOnly,
    'comptes': AccessLevel.readOnly,
    'donnees_clients': AccessLevel.full,
    'aide_support': AccessLevel.full,
  },
  'serveur': {
    'home': AccessLevel.readOnly,
    'commandes': AccessLevel.full,
    'restaurant': AccessLevel.none,
    'menus': AccessLevel.readOnly,
    'plan_table': AccessLevel.full,
    'aide_alimentaire': AccessLevel.none,
    'offres': AccessLevel.none,
    'cagnotte': AccessLevel.none,
    'mission': AccessLevel.none,
    'comptes': AccessLevel.none,
    'donnees_clients': AccessLevel.none,
    'aide_support': AccessLevel.full,
  },
  'cuisinier': {
    'home': AccessLevel.readOnly,
    'commandes': AccessLevel.full,
    'restaurant': AccessLevel.none,
    'menus': AccessLevel.readOnly,
    'plan_table': AccessLevel.none,
    'aide_alimentaire': AccessLevel.none,
    'offres': AccessLevel.none,
    'cagnotte': AccessLevel.none,
    'mission': AccessLevel.none,
    'comptes': AccessLevel.none,
    'donnees_clients': AccessLevel.none,
    'aide_support': AccessLevel.full,
  },
};

class PermissionNotifier extends StateNotifier<PermissionState> {
  PermissionNotifier() : super(const PermissionState());

  void loadFromRole(String role, List<Map<String, dynamic>> apiRoles) {
    final normalizedRole = role.toLowerCase().trim();

    Map<String, AccessLevel> perms = _allFull();

    final matchingApiRole = apiRoles.where((r) {
      final roleName = (r['nom'] ?? r['name'] ?? '').toString().toLowerCase().trim();
      return roleName == normalizedRole;
    }).toList();

    if (matchingApiRole.isNotEmpty) {
      final apiPerms = matchingApiRole.first['permissions'];
      if (apiPerms is List && apiPerms.isNotEmpty) {
        perms = _allFull();
        for (final perm in apiPerms) {
          final permStr = perm.toString();
          if (permStr.contains(':')) {
            final parts = permStr.split(':');
            final key = parts[0].trim();
            final level = parts.length > 1 ? parts[1].trim() : 'full';
            if (_permissionRouteMap.containsKey(key)) {
              perms[key] = _parseAccessLevel(level);
            }
          }
        }
      } else if (apiPerms is Map) {
        perms = _allFull();
        for (final entry in apiPerms.entries) {
          final key = entry.key.toString().trim();
          if (_permissionRouteMap.containsKey(key)) {
            perms[key] = _parseAccessLevel(entry.value?.toString());
          }
        }
      }
    }

    if (matchingApiRole.isEmpty || _isAllDefault(perms)) {
      final defaults = _defaultPermissions[normalizedRole];
      if (defaults != null) {
        perms = Map.from(defaults);
      }
    }

    state = PermissionState(
      currentRole: normalizedRole,
      permissions: perms,
      isLoaded: true,
    );
  }

  bool _isAllDefault(Map<String, AccessLevel> perms) {
    return perms.values.every((v) => v == AccessLevel.full);
  }

  void updatePermissionsForRole(String role, Map<String, AccessLevel> perms) {
    if (role.toLowerCase() == state.currentRole) {
      state = state.copyWith(permissions: Map.from(perms));
    }
  }

  bool canAccess(String pageKey) {
    if (!state.isLoaded) return true;
    final level = state.permissions[pageKey];
    if (level == null) return true;
    return level != AccessLevel.none;
  }

  bool canAccessRoute(String route) {
    if (!state.isLoaded) return true;
    final basePath = route.split('?').first;
    String? pageKey = _routePermissionMap[basePath];
    if (pageKey == null) {
      for (final entry in _routePermissionMap.entries) {
        if (basePath.startsWith(entry.key)) {
          pageKey = entry.value;
          break;
        }
      }
    }
    if (pageKey == null) return true;
    return canAccess(pageKey);
  }

  bool isReadOnly(String pageKey) {
    if (!state.isLoaded) return false;
    final level = state.permissions[pageKey];
    if (level == null) return false;
    return level == AccessLevel.readOnly;
  }

  bool isReadOnlyRoute(String route) {
    if (!state.isLoaded) return false;
    final basePath = route.split('?').first;
    String? pageKey = _routePermissionMap[basePath];
    if (pageKey == null) {
      for (final entry in _routePermissionMap.entries) {
        if (basePath.startsWith(entry.key)) {
          pageKey = entry.value;
          break;
        }
      }
    }
    if (pageKey == null) return false;
    return isReadOnly(pageKey);
  }

  AccessLevel getAccessLevel(String pageKey) {
    return state.permissions[pageKey] ?? AccessLevel.full;
  }

  String? getFirstAllowedRoute() {
    for (final entry in _permissionRouteMap.entries) {
      if (canAccess(entry.key)) return entry.value;
    }
    return '/dashboard';
  }

  List<String> get permissionKeys => _permissionRouteMap.keys.toList();
  Map<String, String> get permissionRouteMap => _permissionRouteMap;
  Map<String, String> get routePermissionMap => _routePermissionMap;

  static List<String> encodePermissions(Map<String, AccessLevel> perms) {
    return perms.entries.map((e) {
      final levelStr = e.value == AccessLevel.full
          ? 'full'
          : e.value == AccessLevel.readOnly
              ? 'read'
              : 'none';
      return '${e.key}:$levelStr';
    }).toList();
  }

  static Map<String, AccessLevel> decodePermissions(List<dynamic> perms) {
    final result = <String, AccessLevel>{};
    for (final perm in perms) {
      final permStr = perm.toString();
      if (permStr.contains(':')) {
        final parts = permStr.split(':');
        result[parts[0].trim()] = _parseAccessLevel(parts.length > 1 ? parts[1].trim() : null);
      }
    }
    return result;
  }

  static Map<String, AccessLevel> getDefaultsForRole(String role) {
    return _defaultPermissions[role.toLowerCase()] ?? _allFull();
  }
}

final permissionProvider = StateNotifierProvider<PermissionNotifier, PermissionState>((ref) {
  return PermissionNotifier();
});
