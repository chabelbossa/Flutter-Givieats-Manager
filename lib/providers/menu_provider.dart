import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/menu_service.dart';

class MenuState {
  final List<Map<String, dynamic>> menus;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> menuElements;
  final List<Map<String, dynamic>> extras;
  final List<Map<String, dynamic>> groupeExtras;
  final List<Map<String, dynamic>> allergenes;
  final List<Map<String, dynamic>> typePlats;
  final bool isLoading;
  final String? error;

  const MenuState({
    this.menus = const [],
    this.categories = const [],
    this.menuElements = const [],
    this.extras = const [],
    this.groupeExtras = const [],
    this.allergenes = const [],
    this.typePlats = const [],
    this.isLoading = false,
    this.error,
  });

  MenuState copyWith({
    List<Map<String, dynamic>>? menus,
    List<Map<String, dynamic>>? categories,
    List<Map<String, dynamic>>? menuElements,
    List<Map<String, dynamic>>? extras,
    List<Map<String, dynamic>>? groupeExtras,
    List<Map<String, dynamic>>? allergenes,
    List<Map<String, dynamic>>? typePlats,
    bool? isLoading,
    String? error,
  }) {
    return MenuState(
      menus: menus ?? this.menus,
      categories: categories ?? this.categories,
      menuElements: menuElements ?? this.menuElements,
      extras: extras ?? this.extras,
      groupeExtras: groupeExtras ?? this.groupeExtras,
      allergenes: allergenes ?? this.allergenes,
      typePlats: typePlats ?? this.typePlats,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final MenuService _service = MenuService();
  DateTime? _lastLoadTime;

  MenuNotifier() : super(const MenuState());

  Future<void> loadAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _lastLoadTime != null && state.menus.isNotEmpty &&
        DateTime.now().difference(_lastLoadTime!).inMinutes < 3) {
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _service.fetchMenus(),
        _service.fetchCategories(),
      ]);
      _lastLoadTime = DateTime.now();
      state = state.copyWith(
        menus: results[0],
        categories: results[1],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  bool _dishesLoading = false;

  Future<void> loadDishesAndExtras() async {
    if (_dishesLoading) return;
    _dishesLoading = true;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _service.fetchMenuElements(),
        _service.fetchExtras(),
        _service.fetchGroupeExtras(),
        _service.fetchAllergenes(),
        _service.fetchTypePlats(),
      ]);
      state = state.copyWith(
        menuElements: results[0],
        extras: results[1],
        groupeExtras: results[2],
        allergenes: results[3],
        typePlats: results[4],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    } finally {
      _dishesLoading = false;
    }
  }

  Future<void> loadMenus() async {
    try {
      final menus = await _service.fetchMenus();
      state = state.copyWith(menus: menus);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createMenu(Map<String, dynamic> data) async {
    final result = await _service.createMenu(data);
    if (result != null) {
      await loadMenus();
      return true;
    }
    return false;
  }

  Future<bool> updateMenu(String id, Map<String, dynamic> data) async {
    final success = await _service.updateMenu(id, data);
    if (success) await loadMenus();
    return success;
  }

  Future<bool> deleteMenu(String id) async {
    final success = await _service.deleteMenu(id);
    if (success) await loadMenus();
    return success;
  }

  Future<bool> toggleMenu(String id) async {
    final success = await _service.toggleMenuVisibility(id);
    if (success) await loadMenus();
    return success;
  }

  Future<void> loadCategories() async {
    try {
      final categories = await _service.fetchCategories();
      state = state.copyWith(categories: categories);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createCategory(Map<String, dynamic> data) async {
    final result = await _service.createCategory(data);
    if (result != null) {
      await loadCategories();
      return true;
    }
    return false;
  }

  Future<bool> updateCategory(String id, Map<String, dynamic> data) async {
    final success = await _service.updateCategory(id, data);
    if (success) await loadCategories();
    return success;
  }

  Future<bool> deleteCategory(String id) async {
    final success = await _service.deleteCategory(id);
    if (success) await loadCategories();
    return success;
  }

  Future<void> loadMenuElements() async {
    try {
      final elements = await _service.fetchMenuElements();
      state = state.copyWith(menuElements: elements);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createMenuElement(Map<String, dynamic> data) async {
    final result = await _service.createMenuElement(data);
    if (result != null) {
      await loadMenuElements();
      return true;
    }
    return false;
  }

  Future<bool> updateMenuElement(String id, Map<String, dynamic> data) async {
    final success = await _service.updateMenuElement(id, data);
    if (success) await loadMenuElements();
    return success;
  }

  Future<bool> toggleMenuElement(String id) async {
    final success = await _service.toggleMenuElement(id);
    if (success) await loadMenuElements();
    return success;
  }

  Future<void> loadExtras() async {
    try {
      final extras = await _service.fetchExtras();
      state = state.copyWith(extras: extras);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createExtra(Map<String, dynamic> data) async {
    final result = await _service.createExtra(data);
    if (result != null) {
      await loadExtras();
      return true;
    }
    return false;
  }

  Future<bool> updateExtra(String id, Map<String, dynamic> data) async {
    final success = await _service.updateExtra(id, data);
    if (success) await loadExtras();
    return success;
  }

  Future<bool> deleteExtra(String id) async {
    final success = await _service.deleteExtra(id);
    if (success) await loadExtras();
    return success;
  }

  Future<void> loadGroupeExtras() async {
    try {
      final groupes = await _service.fetchGroupeExtras();
      state = state.copyWith(groupeExtras: groupes);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<bool> createGroupeExtra(Map<String, dynamic> data) async {
    final result = await _service.createGroupeExtra(data);
    if (result != null) {
      await loadGroupeExtras();
      return true;
    }
    return false;
  }

  Future<bool> updateGroupeExtra(String id, Map<String, dynamic> data) async {
    final success = await _service.updateGroupeExtra(id, data);
    if (success) await loadGroupeExtras();
    return success;
  }

  Future<bool> deleteGroupeExtra(String id) async {
    final success = await _service.deleteGroupeExtra(id);
    if (success) await loadGroupeExtras();
    return success;
  }
}

final menuProvider = StateNotifierProvider<MenuNotifier, MenuState>((ref) {
  return MenuNotifier();
});
