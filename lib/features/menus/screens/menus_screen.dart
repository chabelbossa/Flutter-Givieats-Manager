import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../core/responsive.dart';
import '../../../providers/menu_provider.dart';
import '../../../widgets/app_cached_image.dart';
import '../../../widgets/app_feedback.dart';
import '../../../config/translations.dart';
import '../../../providers/session_filters_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../providers/promotion_provider.dart';

List<String> get kDays => ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'].map((k) => AppTranslations.get(k)).toList();
List<String> get kDaysShort => ['mon_short', 'tue_short', 'wed_short', 'thu_short', 'fri_short', 'sat_short', 'sun_short'].map((k) => AppTranslations.get(k)).toList();
List<String> get kAllergens => [
  'allergen_gluten', 'allergen_crustaceans', 'allergen_eggs', 'allergen_fish', 'allergen_peanuts',
  'allergen_soy', 'allergen_dairy', 'allergen_nuts', 'allergen_celery', 'allergen_mustard',
  'allergen_sesame', 'allergen_sulfites', 'allergen_lupin', 'allergen_molluscs',
].map((k) => AppTranslations.get(k)).toList();
List<String> get kSummerMonths => ['may', 'june', 'july', 'august', 'september'].map((k) => AppTranslations.get(k)).toList();
List<String> get kDietOptions => ['diet_halal', 'diet_vegan', 'diet_vegetarian', 'diet_gluten_free', 'diet_kosher'].map((k) => AppTranslations.get(k)).toList();
List<String> get kItemTypes => ['type_starter', 'type_main', 'type_dessert', 'type_drink'].map((k) => AppTranslations.get(k)).toList();
const Map<String, String> kDietEmojis = {
  'Halal': '🔴',
  'Vegan': '🌱',
  'Végétarien': '🥬',
  'Sans gluten': '🌾',
  'Kasher': '⭐',
};

List<String> get kTimeOptions {
  final opts = <String>[];
  for (int h = 0; h < 24; h++) {
    for (int m = 0; m < 60; m += 30) {
      opts.add('${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}');
    }
  }
  return opts;
}

class _CommaDecimalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final newText = newValue.text.replaceAll('.', ',');
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

String _id(Map<String, dynamic> item) =>
    item['id']?.toString() ?? item['@id']?.toString() ?? '';

bool _isDefaultMenu(Map<String, dynamic> menu) {
  return menu['parDefaut'] == true || menu['isDefault'] == true || menu['default'] == true;
}

List<String> _menuTypes(Map<String, dynamic> menu) {
  final existing = menu['types'];
  if (existing is List && existing.isNotEmpty) return existing.cast<String>();
  final types = <String>[];
  final forOnSite = menu['forOnSite'] ?? menu['forOnsite'];
  final forDelivery = menu['forDeliveryOrTakeAway'] ?? menu['forDeliveryOrTakeaway'];
  if (forOnSite == true) types.add('sur_place');
  if (forDelivery == true) types.add('livraison_emporter');
  if (types.isEmpty) {
    final mode = (menu['mode'] ?? menu['canal'] ?? '').toString();
    if (mode.contains('sur_place') && mode.contains('livraison')) return ['sur_place', 'livraison_emporter'];
    if (mode.contains('sur_place')) return ['sur_place'];
    if (mode.contains('livraison') || mode.contains('emporter')) return ['livraison_emporter'];
    return ['sur_place', 'livraison_emporter'];
  }
  return types;
}

String _itemNom(Map<String, dynamic> item) =>
    (item['nom'] ?? item['name'] ?? 'Sans nom').toString();

double _itemPrix(Map<String, dynamic> item) {
  final p = item['prix'] ?? item['price'] ?? 0;
  return p is num ? p.toDouble() : double.tryParse(p.toString()) ?? 0;
}

bool _actif(Map<String, dynamic> item) {
  final a = item['actif'] ?? item['active'] ?? item['visible'] ?? true;
  return a is bool ? a : true;
}

List<Map<String, dynamic>> _getActivePromosForCategory(List<Map<String, dynamic>> promotions, String? categoryKey) {
  return promotions.where((p) {
    if (p['active'] != true) return false;
    final cats = (p['categories'] as List<dynamic>?) ?? [];
    if (cats.isEmpty) return true;
    return cats.contains(categoryKey);
  }).toList();
}

Widget _promoBadge(Map<String, dynamic> promo) {
  final type = (promo['type'] as String?) ?? 'pourcentage';
  final value = promo['value'] ?? 0;
  String label;
  if (type == 'pourcentage') {
    label = '-$value%';
  } else if (type == 'montant') {
    label = '-${value}€';
  } else {
    label = 'BOGO';
  }

  final targets = (promo['targetAudience'] as List<dynamic>?) ?? ['tous'];
  String targetLabel = '';
  if (targets.contains('tous')) {
    targetLabel = 'Tous';
  } else if (targets.contains('nouveau')) {
    targetLabel = 'Nouveaux';
  } else if (targets.contains('fidele')) {
    targetLabel = 'Fidèles';
  }

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.accent,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.local_offer, size: 10, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        if (targetLabel.isNotEmpty && !targets.contains('tous')) ...[
          const SizedBox(width: 3),
          Text(
            targetLabel,
            style: GoogleFonts.nunito(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ],
    ),
  );
}

String _categoryKeyFromCat(Map<String, dynamic> cat) {
  final key = cat['key']?.toString() ?? cat['slug']?.toString() ?? '';
  if (key.isNotEmpty) return key;
  final nom = (cat['nom'] ?? cat['name'] ?? '').toString().toLowerCase().trim();
  if (nom.contains('entr')) return 'entrees';
  if (nom.contains('plat') || nom.contains('main')) return 'plats';
  if (nom.contains('dessert')) return 'desserts';
  if (nom.contains('boisson') || nom.contains('drink')) return 'boissons';
  return _id(cat);
}

class MenusScreen extends ConsumerStatefulWidget {
  const MenusScreen({super.key});

  @override
  ConsumerState<MenusScreen> createState() => _MenusScreenState();
}

class _MenusScreenState extends ConsumerState<MenusScreen> {
  int _currentStep = 0;
  List<String> get _steps => [
    AppTranslations.get('view_overview'),
    AppTranslations.get('menus'),
    AppTranslations.get('category'),
    AppTranslations.get('dishes_supplements'),
    AppTranslations.get('extras_supplements'),
  ];

  Map<String, dynamic>? _editingMenu;
  Map<String, dynamic>? _editingCategory;
  Map<String, dynamic>? _editingDish;
  Map<String, dynamic>? _editingSupplement;
  Map<String, dynamic>? _editingGroup;
  Map<String, dynamic>? _selectedMenu;
  Map<String, dynamic>? _selectedCategory;
  Map<String, dynamic>? _dishExtrasView;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(menuProvider.notifier).loadAll();
      ref.read(promotionProvider.notifier).loadAll();
    });
  }

  void _showToast(String message, {bool isError = false}) {
    if (isError) {
      AppFeedback.error(context, message);
    } else {
      AppFeedback.success(context, message);
    }
  }

  void _resetViews() {
    setState(() {
      _editingMenu = null;
      _editingCategory = null;
      _editingDish = null;
      _editingSupplement = null;
      _editingGroup = null;
      _selectedMenu = null;
      _selectedCategory = null;
      _dishExtrasView = null;
    });
  }

  void _showDeleteDialog(String type, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.error, size: 28),
            const SizedBox(width: 8),
            Text(AppTranslations.get('delete_confirm'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
          ],
        ),
        content: Text(
          AppTranslations.get('irreversible_action'),
          style: GoogleFonts.nunito(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _performDelete(type, id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete(String type, String id) async {
    bool success = false;
    switch (type) {
      case 'menu':
        success = await ref.read(menuProvider.notifier).deleteMenu(id);
        break;
      case 'category':
        success = await ref.read(menuProvider.notifier).deleteCategory(id);
        break;
      case 'dish':
        success = await ref.read(menuProvider.notifier).toggleMenuElement(id);
        break;
      case 'supplement':
        success = await ref.read(menuProvider.notifier).deleteExtra(id);
        break;
      case 'groupeExtra':
        success = await ref.read(menuProvider.notifier).deleteGroupeExtra(id);
        break;
    }
    if (success) {
      _showToast(AppTranslations.get('element_deleted'));
    } else {
      _showToast(AppTranslations.get('error_deleting'), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuProvider);
    final restState = ref.watch(restaurantProvider);
    final promoState = ref.watch(promotionProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(AppTranslations.get('menus'), style: AppTextStyles.h2),
            ),
            const SizedBox(height: 16),
            _buildStepper(),
            const Divider(height: 1),
            if (menuState.isLoading)
              const Expanded(
                child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
              )
            else if (menuState.error != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text('${AppTranslations.get('error_prefix')}: ${menuState.error}', style: AppTextStyles.body, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.read(menuProvider.notifier).loadAll(),
                        child: Text(AppTranslations.get('retry')),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(child: _buildContent(menuState, restState: restState, promotions: promoState.promotions)),
          ],
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(_steps.length, (i) {
          final isActive = i == _currentStep;
          final isDone = i < _currentStep;
          return GestureDetector(
            onTap: () {
              _resetViews();
              setState(() => _currentStep = i);
              if ((i == 3 || i == 4) && ref.read(menuProvider).menuElements.isEmpty) {
                ref.read(menuProvider.notifier).loadDishesAndExtras();
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.accent : isDone ? AppColors.accent.withValues(alpha: 0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isActive ? AppColors.accent : AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isActive ? Colors.white : isDone ? AppColors.accent : AppColors.border,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isDone
                            ? Icon(Icons.check, size: 14, color: isActive ? AppColors.accent : Colors.white)
                            : Text(
                                '${i + 1}',
                                style: GoogleFonts.nunito(
                                  color: isActive ? AppColors.accent : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _steps[i],
                      style: GoogleFonts.nunito(
                        color: isActive ? Colors.white : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildContent(MenuState menuState, {RestaurantState? restState, List<Map<String, dynamic>> promotions = const []}) {
    if (_editingMenu != null) return _buildMenuForm(menuState, restState: restState);
    if (_editingCategory != null) return _buildCategoryForm(menuState);
    if (_editingDish != null) return _buildDishForm(menuState);
    if (_editingSupplement != null) return _buildSupplementForm(menuState);
    if (_editingGroup != null) return _buildGroupForm(menuState);
    if (_dishExtrasView != null) return _buildDishExtrasView(menuState);
    if (_selectedMenu != null) return _buildMenuDetailView(menuState);
    if (_selectedCategory != null) return _buildCategoryDishesView(menuState);

    switch (_currentStep) {
      case 0:
        return _OverviewStep(
          menuState: menuState,
          restState: restState,
          activePromotions: promotions,
          onAddMenu: () => setState(() => _editingMenu = _newMenuDefaults()),
          onEditMenu: (m) => setState(() => _editingMenu = m),
          onSelectMenu: (m) => setState(() => _selectedMenu = m),
          onDeleteMenu: (m) => _showDeleteDialog('menu', _id(m)),
          onSaveCategoryOrder: (id, data) => ref.read(menuProvider.notifier).updateCategory(id, data),
        );
      case 1:
        return _MenusListStep(
          menuState: menuState,
          restState: restState,
          onAdd: () => setState(() => _editingMenu = _newMenuDefaults()),
          onEdit: (m) => setState(() => _editingMenu = m),
          onSelect: (m) => setState(() => _selectedMenu = m),
          onDelete: (m) => _showDeleteDialog('menu', _id(m)),
          onToggle: (m) {
            final id = _id(m);
            if (id.isNotEmpty) {
              ref.read(menuProvider.notifier).toggleMenu(id);
              _showToast(_actif(m) ? AppTranslations.get('menu_offline') : AppTranslations.get('menu_online'));
            }
          },
        );
      case 2:
        return _CategoriesStep(
          menuState: menuState,
          restState: restState,
          onAdd: () => setState(() => _editingCategory = {'nom': '', 'description': '', 'actif': true}),
          onEdit: (c) => setState(() => _editingCategory = c),
          onDelete: (c) => _showDeleteDialog('category', _id(c)),
          onSelect: (c) {
            setState(() {
              _selectedCategory = c;
              _currentStep = 3;
            });
          },
        );
      case 3:
        return _DishesAndSupplementsStep(
          menuState: menuState,
          activePromotions: promotions,
          onAddDish: () => setState(() => _editingDish = _newDishDefaults()),
          onEditDish: (d) => setState(() => _editingDish = d),
          onDeleteDish: (d) => _showDeleteDialog('dish', _id(d)),
          onAddSupplement: () => setState(() => _editingSupplement = _newSupplementDefaults()),
          onEditSupplement: (s) => setState(() => _editingSupplement = s),
          onDeleteSupplement: (s) => _showDeleteDialog('supplement', _id(s)),
        );
      case 4:
        return _GroupsStep(
          menuState: menuState,
          onAddGroup: () => setState(() => _editingGroup = _newGroupDefaults()),
          onEditGroup: (g) => setState(() => _editingGroup = g),
          onDeleteGroup: (g) => _showDeleteDialog('groupeExtra', _id(g)),
          onAddSupplement: () => setState(() => _editingSupplement = _newSupplementDefaults()),
          onEditSupplement: (s) => setState(() => _editingSupplement = s),
          onDeleteSupplement: (s) => _showDeleteDialog('supplement', _id(s)),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Map<String, dynamic> _newMenuDefaults() => {
    'nom': '',
    'description': '',
    'actif': true,
    'jours': List<String>.from(kDays),
    'heureDebut': '12:00',
    'heureFin': '15:00',
    'types': ['livraison_emporter', 'sur_place'],
    'showSummerHours': false,
    'summerJours': List<String>.from(kDays),
    'summerHeureDebut': '12:00',
    'summerHeureFin': '19:00',
    'summerMonths': List<String>.from(kSummerMonths),
  };

  Map<String, dynamic> _newDishDefaults() => {
    'nom': '',
    'description': '',
    'prix': 0.0,
    'actif': true,
    'allergenes': <String>[],
    'diet': <String>[],
    'typeItem': 'Plat',
    'categorieIds': <String>[],
    'itemType': 'plat',
  };

  Map<String, dynamic> _newSupplementDefaults() => {
    'nom': '',
    'description': '',
    'prix': 0.0,
    'actif': true,
  };

  Map<String, dynamic> _newGroupDefaults() => {
    'nom': '',
    'description': '',
    'type': 'multiple',
    'obligatoire': false,
    'min': 0,
    'max': null,
    'actif': true,
    'supplementIds': <String>[],
  };

  Widget _buildMenuForm(MenuState menuState, {RestaurantState? restState}) {
    return _MenuFormView(
      menu: _editingMenu!,
      categories: menuState.categories,
      restState: restState,
      onSave: (data) async {
        final id = _id(data);
        bool success;
        if (id.isNotEmpty) {
          success = await ref.read(menuProvider.notifier).updateMenu(id, data);
        } else {
          success = await ref.read(menuProvider.notifier).createMenu(data);
        }
        if (success) {
          AppFeedback.saved(context);
        } else {
          AppFeedback.apiError(context, AppTranslations.get('error_saving_menu'));
        }
        setState(() => _editingMenu = null);
      },
      onCancel: () => setState(() => _editingMenu = null),
      onDelete: (data) {
        final id = _id(data);
        if (id.isNotEmpty) _showDeleteDialog('menu', id);
        setState(() => _editingMenu = null);
      },
    );
  }

  Widget _buildCategoryForm(MenuState menuState) {
    return _CategoryFormView(
      category: _editingCategory!,
      menus: menuState.menus,
      dishes: menuState.menuElements,
      onSave: (data) async {
        final id = _id(data);
        bool success;
        if (id.isNotEmpty) {
          success = await ref.read(menuProvider.notifier).updateCategory(id, data);
        } else {
          success = await ref.read(menuProvider.notifier).createCategory(data);
        }
        if (success) {
          AppFeedback.saved(context);
        } else {
          AppFeedback.apiError(context, AppTranslations.get('error_saving_category'));
        }
        setState(() => _editingCategory = null);
      },
      onCancel: () => setState(() => _editingCategory = null),
      onEditDish: (d) => setState(() => _editingDish = d),
    );
  }

  Widget _buildDishForm(MenuState menuState) {
    return _DishFormView(
      dish: _editingDish!,
      categories: menuState.categories,
      apiTypePlats: menuState.typePlats,
      apiAllergenes: menuState.allergenes,
      onSave: (data) async {
        final id = _id(data);
        bool success;
        if (id.isNotEmpty) {
          success = await ref.read(menuProvider.notifier).updateMenuElement(id, data);
        } else {
          success = await ref.read(menuProvider.notifier).createMenuElement(data);
        }
        if (success) {
          AppFeedback.saved(context);
        } else {
          AppFeedback.apiError(context, AppTranslations.get('error_saving_dish'));
        }
        setState(() => _editingDish = null);
      },
      onCancel: () => setState(() => _editingDish = null),
      onEditExtras: (d) => setState(() {
        _dishExtrasView = d;
        _editingDish = null;
      }),
    );
  }

  Widget _buildSupplementForm(MenuState menuState) {
    return _SupplementFormView(
      supplement: _editingSupplement!,
      groups: menuState.groupeExtras,
      apiAllergenes: menuState.allergenes,
      onSave: (data) async {
        final id = _id(data);
        bool success;
        if (id.isNotEmpty) {
          success = await ref.read(menuProvider.notifier).updateExtra(id, data);
        } else {
          success = await ref.read(menuProvider.notifier).createExtra(data);
        }
        if (success) {
          AppFeedback.saved(context);
        } else {
          AppFeedback.apiError(context, AppTranslations.get('error_saving_supplement'));
        }
        setState(() => _editingSupplement = null);
      },
      onCancel: () => setState(() => _editingSupplement = null),
    );
  }

  Widget _buildGroupForm(MenuState menuState) {
    return _GroupFormView(
      group: _editingGroup!,
      supplements: menuState.extras,
      onSave: (data) async {
        final id = _id(data);
        bool success;
        if (id.isNotEmpty) {
          success = await ref.read(menuProvider.notifier).updateGroupeExtra(id, data);
        } else {
          success = await ref.read(menuProvider.notifier).createGroupeExtra(data);
        }
        if (success) {
          AppFeedback.saved(context);
        } else {
          AppFeedback.apiError(context, AppTranslations.get('error_saving_group'));
        }
        setState(() => _editingGroup = null);
      },
      onCancel: () => setState(() => _editingGroup = null),
    );
  }

  Widget _buildDishExtrasView(MenuState menuState) {
    return _DishExtrasPageView(
      dish: _dishExtrasView!,
      groups: menuState.groupeExtras,
      supplements: menuState.extras,
      onBack: () => setState(() => _dishExtrasView = null),
      onAddGroup: () => setState(() => _editingGroup = _newGroupDefaults()),
      onEditGroup: (g) => setState(() => _editingGroup = g),
      onDeleteGroup: (id) async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(AppTranslations.get('delete_group_q'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
            content: Text(AppTranslations.get('irreversible_action'), style: GoogleFonts.nunito()),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito())),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(color: AppColors.error))),
            ],
          ),
        );
        if (confirm == true) {
          final success = await ref.read(menuProvider.notifier).deleteGroupeExtra(id);
          if (success) _showToast(AppTranslations.get('group_deleted'));
        }
      },
      onUpdateSupplement: (id, data) async {
        final success = await ref.read(menuProvider.notifier).updateExtra(id, data);
        if (success) _showToast(AppTranslations.get('supplement_updated'));
      },
      onReorderSupplements: (groupId, newSupplementIds) async {
        final success = await ref.read(menuProvider.notifier).updateGroupeExtra(groupId, {'supplementIds': newSupplementIds});
        if (success) _showToast(AppTranslations.get('order_updated'));
      },
    );
  }

  Widget _buildMenuDetailView(MenuState menuState) {
    final menu = _selectedMenu!;
    final menuId = _id(menu);
    final menuCats = menuState.categories.where((c) {
      final catMenuIds = c['menuIds'] ?? (c['menuId'] != null ? [c['menuId']] : []);
      return catMenuIds.any((mid) => mid.toString() == menuId);
    }).toList();

    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _backButton(AppTranslations.get('back'), () => setState(() => _selectedMenu = null)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(_itemNom(menu), style: AppTextStyles.h2)),
                        if (_isDefaultMenu(menu)) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9800),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text('par défaut',
                                style: GoogleFonts.nunito(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                    if (menu['description'] != null && menu['description'].toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(menu['description'].toString(), style: AppTextStyles.bodySmall),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        if (_menuTypes(menu).contains('sur_place'))
                          _typeBadge(AppTranslations.get('dine_in')),
                        if (_menuTypes(menu).contains('livraison_emporter'))
                          _typeBadge(AppTranslations.get('delivery_takeaway')),
                      ],
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _editingMenu = menu;
                  _selectedMenu = null;
                }),
                icon: const Icon(Icons.edit, size: 14),
                label: Text(AppTranslations.get('edit'), style: GoogleFonts.nunito()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTranslations.get('category'), style: AppTextStyles.h3),
                  Text('${menuCats.length} ${menuCats.length != 1 ? AppTranslations.get('categories_word') : AppTranslations.get('category_word')}',
                      style: AppTextStyles.bodySmall),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() {
                  _editingCategory = {'nom': '', 'description': '', 'actif': true, 'menuId': menuId};
                  _selectedMenu = null;
                }),
                icon: const Icon(Icons.add, size: 14),
                label: Text(AppTranslations.get('add'), style: GoogleFonts.nunito()),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (menuCats.isEmpty)
            _emptyState(
              icon: Icons.layers,
              title: AppTranslations.get('no_category_menu'),
              buttonLabel: AppTranslations.get('add_category'),
              onPressed: () => setState(() {
                _editingCategory = {'nom': '', 'description': '', 'actif': true, 'menuId': menuId};
                _selectedMenu = null;
              }),
            )
          else
            ...menuCats.map((cat) {
              final catDishes = menuState.menuElements.where((d) {
                final dCatId = d['categorieId']?.toString() ?? d['categorie']?.toString() ?? '';
                return dCatId == _id(cat) || dCatId == (cat['@id']?.toString() ?? '');
              }).toList();
              return _listItem(
                icon: Icons.layers,
                iconBg: AppColors.warningLight,
                iconColor: AppColors.accent,
                title: _itemNom(cat),
                subtitle: '${catDishes.length} ${catDishes.length != 1 ? AppTranslations.get('dishes_word') : AppTranslations.get('dish_word')}',
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _statusBadge(_actif(cat)),
                    const SizedBox(width: 8),
                    _iconButton(Icons.edit, () => setState(() {
                      _editingCategory = cat;
                      _selectedMenu = null;
                    })),
                    _iconButton(Icons.delete, () => _showDeleteDialog('category', _id(cat)),
                        color: AppColors.error),
                    const Icon(Icons.chevron_right, size: 16, color: AppColors.textTertiary),
                  ],
                ),
                onTap: () => setState(() {
                  _selectedCategory = cat;
                  _selectedMenu = null;
                  _currentStep = 3;
                }),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildCategoryDishesView(MenuState menuState) {
    final cat = _selectedCategory!;
    final catDishes = menuState.menuElements.where((d) {
      final dCatId = d['categorieId']?.toString() ?? d['categorie']?.toString() ?? '';
      return dCatId == _id(cat) || dCatId == (cat['@id']?.toString() ?? '');
    }).toList();

    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _backButton(AppTranslations.get('back'), () => setState(() {
            _selectedCategory = null;
            _currentStep = 2;
          })),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_itemNom(cat), style: AppTextStyles.h2),
                    if (cat['description'] != null && cat['description'].toString().isNotEmpty)
                      Text(cat['description'].toString(), style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() {
                  _editingDish = _newDishDefaults()..['categorieId'] = _id(cat);
                  _selectedCategory = null;
                }),
                icon: const Icon(Icons.add, size: 14),
                label: Text(AppTranslations.get('add_dish'), style: GoogleFonts.nunito()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (catDishes.isEmpty)
            _emptyState(
              icon: Icons.restaurant,
              title: AppTranslations.get('no_dish_category'),
              buttonLabel: AppTranslations.get('add_dish'),
              onPressed: () => setState(() {
                _editingDish = _newDishDefaults()..['categorieId'] = _id(cat);
                _selectedCategory = null;
              }),
            )
          else
            ...catDishes.map((dish) {
              final catKey = _categoryKeyFromCat(cat);
              final dishPromos = _getActivePromosForCategory(ref.read(promotionProvider).promotions, catKey);
              return _listItem(
                leading: AppCachedImage(
                  imageUrl: dish['image']?.toString() ?? dish['photo']?.toString(),
                  width: 44,
                  height: 44,
                  borderRadius: 8,
                ),
                title: _itemNom(dish),
                subtitle: dish['description']?.toString() ?? AppTranslations.get('no_description'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dishPromos.isNotEmpty) ...[
                      ...dishPromos.take(1).map((p) => _promoBadge(p)),
                      const SizedBox(width: 6),
                    ],
                    Text('${_itemPrix(dish).toStringAsFixed(2)} €',
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: AppColors.accent)),
                    const SizedBox(width: 8),
                    _statusBadge(_actif(dish), small: true),
                    _iconButton(Icons.edit, () => setState(() {
                      _editingDish = dish;
                      _selectedCategory = null;
                    })),
                    _iconButton(Icons.delete, () => _showDeleteDialog('dish', _id(dish)),
                        color: AppColors.error),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _backButton(String label, VoidCallback onPressed) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.chevron_left, size: 18),
      label: Text(label, style: GoogleFonts.nunito(fontSize: 13)),
      style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
    );
  }

  Widget _typeBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: GoogleFonts.nunito(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600)),
    );
  }

  Widget _statusBadge(bool active, {bool small = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 10, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: active ? AppColors.successLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        active ? AppTranslations.get('active') : AppTranslations.get('inactive'),
        style: GoogleFonts.nunito(
          fontSize: small ? 10 : 11,
          color: active ? AppColors.success : AppColors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onPressed, {Color? color}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: color ?? AppColors.textSecondary),
      ),
    );
  }

  Widget _listItem({
    IconData? icon,
    Color? iconBg,
    Color? iconColor,
    Widget? leading,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 12)],
              if (icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg ?? AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: iconColor ?? AppColors.textTertiary),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
                    if (subtitle != null)
                      Text(subtitle, style: AppTextStyles.caption),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    String? buttonLabel,
    VoidCallback? onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(icon, size: 32, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(title, style: GoogleFonts.nunito(color: AppColors.textSecondary)),
          if (buttonLabel != null && onPressed != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.add, size: 16),
              label: Text(buttonLabel, style: GoogleFonts.nunito()),
            ),
          ],
        ],
      ),
    );
  }
}

class _OverviewStep extends StatefulWidget {
  final MenuState menuState;
  final RestaurantState? restState;
  final List<Map<String, dynamic>> activePromotions;
  final VoidCallback onAddMenu;
  final Function(Map<String, dynamic>) onEditMenu;
  final Function(Map<String, dynamic>) onSelectMenu;
  final Function(Map<String, dynamic>) onDeleteMenu;
  final Future<bool> Function(String id, Map<String, dynamic> data) onSaveCategoryOrder;

  const _OverviewStep({
    required this.menuState,
    this.restState,
    this.activePromotions = const [],
    required this.onAddMenu,
    required this.onEditMenu,
    required this.onSelectMenu,
    required this.onDeleteMenu,
    required this.onSaveCategoryOrder,
  });

  @override
  State<_OverviewStep> createState() => _OverviewStepState();
}

class _OverviewStepState extends State<_OverviewStep> {
  bool _channelLivraison = true;
  bool _channelSurPlace = true;
  bool _onlineFilter = false;
  String _selectedMenuFilter = 'all';
  Map<String, bool> _expandedCats = {};
  bool _categoryOrderChanged = false;
  List<Map<String, dynamic>> _reorderedCategories = [];
  bool _savingOrder = false;

  void _expandAll() {
    final all = <String, bool>{};
    for (final cat in widget.menuState.categories) {
      all[_id(cat)] = true;
    }
    setState(() => _expandedCats = all);
  }

  void _collapseAll() => setState(() => _expandedCats = {});

  bool get _singleChannelSelected => _channelLivraison ^ _channelSurPlace;

  Future<void> _saveOrder() async {
    if (_savingOrder) return;
    setState(() => _savingOrder = true);
    try {
      for (int i = 0; i < _reorderedCategories.length; i++) {
        final cat = _reorderedCategories[i];
        final id = _id(cat);
        if (id.isNotEmpty) {
          await widget.onSaveCategoryOrder(id, {'position': i});
        }
      }
      setState(() {
        _categoryOrderChanged = false;
        _reorderedCategories = [];
      });
    } finally {
      setState(() => _savingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.menuState.categories;
    final dishes = widget.menuState.menuElements;
    final menus = widget.menuState.menus;

    var filteredCats = _categoryOrderChanged && _reorderedCategories.isNotEmpty
        ? List<Map<String, dynamic>>.from(_reorderedCategories)
        : List<Map<String, dynamic>>.from(categories);
    if (_selectedMenuFilter != 'all') {
      filteredCats = filteredCats.where((c) {
        final catMenuIds = c['menuIds'] ?? (c['menuId'] != null ? [c['menuId']] : []);
        if (catMenuIds is List) {
          return catMenuIds.any((mid) => mid.toString() == _selectedMenuFilter);
        }
        return true;
      }).toList();
    }
    if (_onlineFilter) {
      filteredCats = filteredCats.where((c) => _actif(c)).toList();
    }

    final reorderEnabled = _singleChannelSelected;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: Responsive.screenPadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppTranslations.get('view_overview'), style: AppTextStyles.h2),
                    ElevatedButton.icon(
                      onPressed: widget.onAddMenu,
                      icon: const Icon(Icons.add, size: 16),
                      label: Text(AppTranslations.get('add_menu'), style: GoogleFonts.nunito()),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildMenuDropdown(menus),
                    if (widget.restState?.isDeliveryOrTakeawayEnabled ?? true)
                      _buildChannelCheckbox(AppTranslations.get('delivery_takeaway'), _channelLivraison,
                          (v) => setState(() => _channelLivraison = v ?? true)),
                    if (widget.restState?.isSurPlaceEnabled ?? true)
                      _buildChannelCheckbox(AppTranslations.get('dine_in'), _channelSurPlace,
                          (v) => setState(() => _channelSurPlace = v ?? true)),
                    _buildOnlineToggle(),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _actionLink(AppTranslations.get('expand_all'), _expandAll),
                    Text(' | ', style: GoogleFonts.nunito(color: AppColors.border)),
                    _actionLink(AppTranslations.get('collapse_all'), _collapseAll),
                    if (_channelLivraison && _channelSurPlace)
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text(
                          AppTranslations.get('select_single_channel'),
                          style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (filteredCats.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          const Icon(Icons.restaurant_menu, size: 32, color: AppColors.primary),
                          const SizedBox(height: 12),
                          Text(AppTranslations.get('no_category'), style: GoogleFonts.nunito(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  )
                else
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: filteredCats.length,
                    proxyDecorator: (child, index, animation) {
                      return Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        child: child,
                      );
                    },
                    onReorder: reorderEnabled ? (oldIndex, newIndex) {
                      setState(() {
                        if (_reorderedCategories.isEmpty) {
                          _reorderedCategories = List<Map<String, dynamic>>.from(categories);
                        }
                        if (newIndex > oldIndex) newIndex--;
                        final item = _reorderedCategories.removeAt(oldIndex);
                        _reorderedCategories.insert(newIndex, item);
                        _categoryOrderChanged = true;
                      });
                    } : (_, __) {},
                    itemBuilder: (context, index) {
                      final cat = filteredCats[index];
                      final catId = _id(cat);
                      final isExpanded = _expandedCats[catId] == true;
                      final catDishes = dishes.where((d) {
                        final dCatId = d['categorieId']?.toString() ?? d['categorie']?.toString() ?? '';
                        return dCatId.contains(catId) || dCatId == catId;
                      }).toList();

                      return Container(
                        key: ValueKey(catId),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            InkWell(
                              onTap: () => setState(() => _expandedCats[catId] = !isExpanded),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    if (reorderEnabled)
                                      ReorderableDragStartListener(
                                        index: index,
                                        child: const Icon(Icons.drag_handle, size: 16, color: AppColors.textTertiary),
                                      )
                                    else
                                      const Icon(Icons.drag_handle, size: 16, color: AppColors.textTertiary),
                                    const SizedBox(width: 8),
                                    Icon(
                                      isExpanded ? Icons.expand_more : Icons.chevron_right,
                                      size: 16,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _itemNom(cat),
                                        style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14),
                                      ),
                                    ),
                                    Text(
                                      '${catDishes.length} ${catDishes.length != 1 ? AppTranslations.get('dishes_word') : AppTranslations.get('dish_word')}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (isExpanded)
                              Container(
                                decoration: const BoxDecoration(
                                  border: Border(top: BorderSide(color: AppColors.border)),
                                ),
                                child: catDishes.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Text(AppTranslations.get('no_dish_category'),
                                            style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 13)),
                                      )
                                    : Column(
                                        children: catDishes.map((dish) {
                                          final catKey = _categoryKeyFromCat(cat);
                                          final dishPromos = _getActivePromosForCategory(widget.activePromotions, catKey);
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.drag_handle, size: 14, color: AppColors.textTertiary),
                                                const SizedBox(width: 8),
                                                Container(
                                                  width: 32,
                                                  height: 32,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.surfaceVariant,
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: dish['image'] != null
                                                      ? ClipRRect(
                                                          borderRadius: BorderRadius.circular(6),
                                                          child: AppCachedImage(
                                                            imageUrl: dish['image'].toString(),
                                                            width: 32,
                                                            height: 32,
                                                          ),
                                                        )
                                                      : const Icon(Icons.restaurant, size: 14, color: AppColors.textTertiary),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(_itemNom(dish),
                                                      style: GoogleFonts.nunito(fontSize: 13)),
                                                ),
                                                if (dishPromos.isNotEmpty) ...[
                                                  ...dishPromos.take(1).map((p) => _promoBadge(p)),
                                                  const SizedBox(width: 6),
                                                ],
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.accent.withValues(alpha: 0.1),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    '${_itemPrix(dish).toStringAsFixed(2)} €',
                                                    style: GoogleFonts.nunito(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                      color: AppColors.accent,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                if (menus.isEmpty) ...[
                  const SizedBox(height: 24),
                  Center(
                    child: Column(
                      children: [
                        const Icon(Icons.restaurant_menu, size: 32, color: AppColors.primary),
                        const SizedBox(height: 8),
                        Text(AppTranslations.get('no_menu_created'), style: AppTextStyles.h3),
                        const SizedBox(height: 4),
                        Text(AppTranslations.get('start_create_first_menu'),
                            style: GoogleFonts.nunito(color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: widget.onAddMenu,
                          icon: const Icon(Icons.add, size: 16),
                          label: Text(AppTranslations.get('create_menu'), style: GoogleFonts.nunito()),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_categoryOrderChanged)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, -2))],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _savingOrder ? null : _saveOrder,
                  icon: _savingOrder
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save, size: 16),
                  label: Text("Enregistrer l'ordre", style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMenuDropdown(List<Map<String, dynamic>> menus) {
    final items = [
      DropdownMenuItem(value: 'all', child: Text(AppTranslations.get('all_menus'))),
      ...menus.map((m) => DropdownMenuItem(
            value: _id(m),
            child: Text(_itemNom(m), overflow: TextOverflow.ellipsis),
          )),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedMenuFilter,
          items: items,
          onChanged: (v) => setState(() => _selectedMenuFilter = v ?? 'all'),
          style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildChannelCheckbox(String label, bool value, Function(bool?) onChanged) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accent,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.nunito(fontSize: 12)),
      ],
    );
  }

  Widget _buildOnlineToggle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: _onlineFilter,
            onChanged: (v) => setState(() => _onlineFilter = v ?? false),
            activeColor: AppColors.accent,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 4),
        Text(AppTranslations.get('online_menus'), style: GoogleFonts.nunito(fontSize: 12)),
      ],
    );
  }

  Widget _actionLink(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Text(label,
          style: GoogleFonts.nunito(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
    );
  }
}

class _MenusListStep extends ConsumerStatefulWidget {
  final MenuState menuState;
  final RestaurantState? restState;
  final VoidCallback onAdd;
  final Function(Map<String, dynamic>) onEdit;
  final Function(Map<String, dynamic>) onSelect;
  final Function(Map<String, dynamic>) onDelete;
  final Function(Map<String, dynamic>) onToggle;

  const _MenusListStep({
    required this.menuState,
    this.restState,
    required this.onAdd,
    required this.onEdit,
    required this.onSelect,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  ConsumerState<_MenusListStep> createState() => _MenusListStepState();
}

class _MenusListStepState extends ConsumerState<_MenusListStep> {
  late String _searchTerm;
  late String _modeFilter;
  late String _activeFilter;

  @override
  void initState() {
    super.initState();
    final sf = ref.read(sessionFiltersProvider);
    _searchTerm = sf.menuSearchTerm;
    _modeFilter = sf.menuModeFilter;
    _activeFilter = sf.menuActiveFilter;
  }

  @override
  Widget build(BuildContext context) {
    final menus = widget.menuState.menus;
    final categories = widget.menuState.categories;

    var filtered = menus.where((m) {
      if (_searchTerm.trim().isNotEmpty) {
        if (!_itemNom(m).toLowerCase().contains(_searchTerm.toLowerCase())) return false;
      }
      if (_activeFilter == 'actif' && !_actif(m)) return false;
      if (_activeFilter == 'inactif' && _actif(m)) return false;
      if (_modeFilter == 'all') return true;
      final types = _menuTypes(m);
      if (_modeFilter == 'sur_place') return types.contains('sur_place') && !types.contains('livraison_emporter');
      if (_modeFilter == 'livraison_emporter') return types.contains('livraison_emporter') && !types.contains('sur_place');
      if (_modeFilter == 'both') return types.contains('sur_place') && types.contains('livraison_emporter');
      return true;
    }).toList();

    return Padding(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTranslations.get('menus'), style: AppTextStyles.h2),
                  Text('${menus.length} menu${menus.length != 1 ? 's' : ''} créé${menus.length != 1 ? 's' : ''}',
                      style: AppTextStyles.bodySmall),
                ],
              ),
              ElevatedButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 16),
                label: Text(AppTranslations.get('add_menu'), style: GoogleFonts.nunito()),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSearchField(),
          const SizedBox(height: 8),
          Builder(builder: (context) {
            final rs = widget.restState;
            final surPlaceOn = rs?.isSurPlaceEnabled ?? true;
            final deliveryOn = rs?.isDeliveryOrTakeawayEnabled ?? true;
            final labels = <String>[AppTranslations.get('all')];
            final values = <String>['all'];
            if (surPlaceOn) { labels.add(AppTranslations.get('dine_in')); values.add('sur_place'); }
            if (deliveryOn) { labels.add(AppTranslations.get('takeaway')); values.add('livraison_emporter'); }
            if (surPlaceOn && deliveryOn) { labels.add(AppTranslations.get('both')); values.add('both'); }
            final effectiveFilter = values.contains(_modeFilter) ? _modeFilter : 'all';
            if (effectiveFilter != _modeFilter) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() => _modeFilter = 'all');
                ref.read(sessionFiltersProvider.notifier).setMenuModeFilter('all');
              });
            }
            return _buildFilterRow(labels, values, effectiveFilter,
                (v) { setState(() => _modeFilter = v); ref.read(sessionFiltersProvider.notifier).setMenuModeFilter(v); });
          }),
          const SizedBox(height: 6),
          _buildFilterRow([AppTranslations.get('all'), AppTranslations.get('active'), AppTranslations.get('inactive')], ['all', 'actif', 'inactif'], _activeFilter,
              (v) { setState(() => _activeFilter = v); ref.read(sessionFiltersProvider.notifier).setMenuActiveFilter(v); }),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.restaurant_menu, size: 32, color: AppColors.primary),
                        const SizedBox(height: 8),
                        Text(AppTranslations.get('no_menu'), style: AppTextStyles.h3),
                        Text(
                          menus.isNotEmpty
                              ? AppTranslations.get('no_menu_filter')
                              : AppTranslations.get('create_first_menu'),
                          style: GoogleFonts.nunito(color: AppColors.textSecondary),
                        ),
                        if (menus.isEmpty) ...[
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: widget.onAdd,
                            icon: const Icon(Icons.add, size: 16),
                            label: Text(AppTranslations.get('create_menu'), style: GoogleFonts.nunito()),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final menu = filtered[i];
                      final types = _menuTypes(menu);
                      final menuCats = categories.where((c) {
                        final catMenuIds = c['menuIds'] ?? (c['menuId'] != null ? [c['menuId']] : []);
                        if (catMenuIds is List) {
                          return catMenuIds.any((mid) =>
                              mid.toString() == _id(menu));
                        }
                        return false;
                      }).toList();

                      return GestureDetector(
                        onTap: () => widget.onSelect(menu),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.restaurant_menu, size: 18, color: AppColors.primary),
                                  ),
                                  const Spacer(),
                                  _buildStatusBadge(_actif(menu)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(_itemNom(menu),
                                        style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15),
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                  if (_isDefaultMenu(menu)) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF9800),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text('par défaut',
                                          style: GoogleFonts.nunito(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ],
                              ),
                              Text(menu['description']?.toString() ?? AppTranslations.get('no_description'),
                                  style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _metaChip(Icons.layers, '${menuCats.length} ${menuCats.length != 1 ? AppTranslations.get('categories_word') : AppTranslations.get('category_word')}'),
                                  if (types.contains('sur_place')) _tagChip(AppTranslations.get('dine_in')),
                                  if (types.contains('livraison_emporter')) _tagChip(AppTranslations.get('delivery')),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  SizedBox(
                                    height: 24,
                                    child: Switch(
                                      value: _actif(menu),
                                      onChanged: (_) => widget.onToggle(menu),
                                      activeColor: AppColors.success,
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _actif(menu) ? AppTranslations.get('online') : AppTranslations.get('offline_label'),
                                    style: GoogleFonts.nunito(
                                      fontSize: 11,
                                      color: _actif(menu) ? AppColors.success : AppColors.textTertiary,
                                    ),
                                  ),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () => widget.onEdit(menu),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.edit, size: 16, color: AppColors.textSecondary),
                                    ),
                                  ),
                                  if (!_isDefaultMenu(menu)) ...[
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => widget.onDelete(menu),
                                      child: const Padding(
                                        padding: EdgeInsets.all(4),
                                        child: Icon(Icons.delete, size: 16, color: AppColors.error),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      onChanged: (v) { setState(() => _searchTerm = v); ref.read(sessionFiltersProvider.notifier).setMenuSearchTerm(v); },
      style: GoogleFonts.nunito(fontSize: 13),
      decoration: InputDecoration(
        hintText: AppTranslations.get('search_menu'),
        prefixIcon: const Icon(Icons.search, size: 18),
        suffixIcon: _searchTerm.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, size: 16),
                onPressed: () { setState(() => _searchTerm = ''); ref.read(sessionFiltersProvider.notifier).setMenuSearchTerm(''); },
              )
            : null,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildFilterRow(List<String> labels, List<String> values, String selected, Function(String) onSelect) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(labels.length, (i) {
          final isActive = selected == values[i];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => onSelect(values[i]),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.accent : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isActive ? AppColors.accent : AppColors.border),
                ),
                child: Text(
                  labels[i],
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatusBadge(bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.successLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        active ? AppTranslations.get('active') : AppTranslations.get('inactive'),
        style: GoogleFonts.nunito(
          fontSize: 11,
          color: active ? AppColors.success : AppColors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: GoogleFonts.nunito(fontSize: 10, color: AppColors.accent, fontWeight: FontWeight.w600)),
    );
  }
}

class _CategoriesStep extends StatefulWidget {
  final MenuState menuState;
  final RestaurantState? restState;
  final VoidCallback onAdd;
  final Function(Map<String, dynamic>) onEdit;
  final Function(Map<String, dynamic>) onDelete;
  final Function(Map<String, dynamic>) onSelect;

  const _CategoriesStep({
    required this.menuState,
    this.restState,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onSelect,
  });

  @override
  State<_CategoriesStep> createState() => _CategoriesStepState();
}

class _CategoriesStepState extends State<_CategoriesStep> {
  String _searchSurPlace = '';
  String _searchLivraison = '';

  @override
  Widget build(BuildContext context) {
    final categories = widget.menuState.categories;
    final surPlaceCats = categories.where((c) {
      final ch = (c['channel'] ?? c['canal'] ?? 'sur_place').toString();
      return ch == 'sur_place' || ch.isEmpty;
    }).toList();
    final livraisonCats = categories.where((c) {
      final ch = (c['channel'] ?? c['canal'] ?? '').toString();
      return ch == 'livraison_emporter' || ch.contains('livraison');
    }).toList();

    final filteredSP = _filterCats(surPlaceCats, _searchSurPlace);
    final filteredLiv = _filterCats(livraisonCats, _searchLivraison);

    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTranslations.get('category'), style: AppTextStyles.h2),
                  Text('${categories.length} ${categories.length != 1 ? AppTranslations.get('categories_word') : AppTranslations.get('category_word')}',
                      style: AppTextStyles.bodySmall),
                ],
              ),
              ElevatedButton.icon(
                onPressed: widget.onAdd,
                icon: const Icon(Icons.add, size: 16),
                label: Text(AppTranslations.get('add_category'), style: GoogleFonts.nunito()),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.restState?.isSurPlaceEnabled ?? true)
                Expanded(child: _buildColumn(AppTranslations.get('category_dine_in'), filteredSP, _searchSurPlace,
                    (v) => setState(() => _searchSurPlace = v))),
              if ((widget.restState?.isSurPlaceEnabled ?? true) && (widget.restState?.isDeliveryOrTakeawayEnabled ?? true))
                const SizedBox(width: 16),
              if (widget.restState?.isDeliveryOrTakeawayEnabled ?? true)
                Expanded(child: _buildColumn(AppTranslations.get('category_delivery'), filteredLiv, _searchLivraison,
                    (v) => setState(() => _searchLivraison = v))),
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _filterCats(List<Map<String, dynamic>> cats, String search) {
    if (search.trim().isEmpty) return cats;
    return cats.where((c) => _itemNom(c).toLowerCase().contains(search.toLowerCase())).toList();
  }

  Widget _buildColumn(String title, List<Map<String, dynamic>> cats, String search, Function(String) onSearch) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          onChanged: onSearch,
          style: GoogleFonts.nunito(fontSize: 12),
          decoration: InputDecoration(
            hintText: AppTranslations.get('search'),
            prefixIcon: const Icon(Icons.search, size: 16),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        const SizedBox(height: 8),
        if (cats.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(AppTranslations.get('no_category_found'),
                style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12)),
          )
        else
          ...cats.map((cat) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 20,
                      child: Switch(
                        value: _actif(cat),
                        onChanged: (_) {},
                        activeColor: AppColors.success,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _actif(cat) ? AppColors.success : AppColors.textTertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => widget.onEdit(cat),
                        child: Text(_itemNom(cat), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                    ),
                    const Icon(Icons.drag_handle, size: 14, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => widget.onEdit(cat),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.edit, size: 14, color: AppColors.textSecondary),
                      ),
                    ),
                    InkWell(
                      onTap: () => widget.onDelete(cat),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete, size: 14, color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}

class _DishesAndSupplementsStep extends StatefulWidget {
  final MenuState menuState;
  final List<Map<String, dynamic>> activePromotions;
  final VoidCallback onAddDish;
  final Function(Map<String, dynamic>) onEditDish;
  final Function(Map<String, dynamic>) onDeleteDish;
  final VoidCallback onAddSupplement;
  final Function(Map<String, dynamic>) onEditSupplement;
  final Function(Map<String, dynamic>) onDeleteSupplement;

  const _DishesAndSupplementsStep({
    required this.menuState,
    this.activePromotions = const [],
    required this.onAddDish,
    required this.onEditDish,
    required this.onDeleteDish,
    required this.onAddSupplement,
    required this.onEditSupplement,
    required this.onDeleteSupplement,
  });

  @override
  State<_DishesAndSupplementsStep> createState() => _DishesAndSupplementsStepState();
}

class _DishesAndSupplementsStepState extends State<_DishesAndSupplementsStep> {
  String _searchDish = '';
  String _searchSupp = '';
  String _catFilter = 'all';
  String _sortField = 'nom';
  bool _sortAsc = true;

  @override
  Widget build(BuildContext context) {
    final dishes = widget.menuState.menuElements;
    final supplements = widget.menuState.extras;
    final categories = widget.menuState.categories;

    var filteredDishes = dishes.where((d) {
      if (_searchDish.trim().isNotEmpty) {
        if (!_itemNom(d).toLowerCase().contains(_searchDish.toLowerCase())) return false;
      }
      if (_catFilter != 'all') {
        final dCatId = d['categorieId']?.toString() ?? d['categorie']?.toString() ?? '';
        if (!dCatId.contains(_catFilter) && dCatId != _catFilter) return false;
      }
      return true;
    }).toList();

    filteredDishes.sort((a, b) {
      int cmp;
      if (_sortField == 'prix') {
        cmp = _itemPrix(a).compareTo(_itemPrix(b));
      } else {
        cmp = _itemNom(a).toLowerCase().compareTo(_itemNom(b).toLowerCase());
      }
      return _sortAsc ? cmp : -cmp;
    });

    var filteredSupps = supplements.where((s) {
      if (_searchSupp.trim().isNotEmpty) {
        if (!_itemNom(s).toLowerCase().contains(_searchSupp.toLowerCase())) return false;
      }
      return true;
    }).toList();

    return Padding(
      padding: Responsive.screenPadding(context),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTranslations.get('dishes_supplements'), style: AppTextStyles.h2),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: widget.onAddDish,
                    icon: const Icon(Icons.add, size: 14),
                    label: Text(AppTranslations.get('add_dish'), style: GoogleFonts.nunito(fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: widget.onAddSupplement,
                    icon: const Icon(Icons.add, size: 14),
                    label: Text(AppTranslations.get('add_supplement'), style: GoogleFonts.nunito(fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.accent),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchDish = v),
                  style: GoogleFonts.nunito(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: AppTranslations.get('search_dish'),
                    prefixIcon: const Icon(Icons.search, size: 16),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _catFilter,
                    isDense: true,
                    style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textPrimary),
                    items: [
                      DropdownMenuItem(value: 'all', child: Text(AppTranslations.get('all_categories'))),
                      ...categories.map((c) => DropdownMenuItem(
                            value: _id(c),
                            child: Text(_itemNom(c), overflow: TextOverflow.ellipsis),
                          )),
                    ],
                    onChanged: (v) => setState(() => _catFilter = v ?? 'all'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              const SizedBox(width: 30),
                              SizedBox(width: 50, child: Text(AppTranslations.get('photo'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                              Expanded(
                                flex: 3,
                                child: InkWell(
                                  onTap: () => setState(() {
                                    if (_sortField == 'nom') _sortAsc = !_sortAsc;
                                    else { _sortField = 'nom'; _sortAsc = true; }
                                  }),
                                  child: Row(
                                    children: [
                                      Text(AppTranslations.get('name'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600)),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.swap_vert, size: 12, color: AppColors.textTertiary),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 70,
                                child: InkWell(
                                  onTap: () => setState(() {
                                    if (_sortField == 'prix') _sortAsc = !_sortAsc;
                                    else { _sortField = 'prix'; _sortAsc = true; }
                                  }),
                                  child: Row(
                                    children: [
                                      Text(AppTranslations.get('price_eur'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600)),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.swap_vert, size: 12, color: AppColors.textTertiary),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 80, child: Text(AppTranslations.get('actions'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center)),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        if (filteredDishes.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(child: Text(AppTranslations.get('no_element'), style: GoogleFonts.nunito(color: AppColors.textTertiary))),
                          )
                        else
                          ...filteredDishes.map((dish) {
                            final dCatId = dish['categorieId']?.toString() ?? dish['categorie']?.toString() ?? '';
                            final matchedCat = categories.where((c) => _id(c) == dCatId || (c['@id']?.toString() ?? '') == dCatId).toList();
                            final catKey = matchedCat.isNotEmpty ? _categoryKeyFromCat(matchedCat.first) : dCatId;
                            final dishPromos = _getActivePromosForCategory(widget.activePromotions, catKey);
                            return InkWell(
                                onTap: () => widget.onEditDish(dish),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Row(
                                    children: [
                                      const SizedBox(
                                        width: 30,
                                        child: Icon(Icons.drag_handle, size: 14, color: AppColors.textTertiary),
                                      ),
                                      SizedBox(
                                        width: 50,
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceVariant,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: dish['image'] != null
                                              ? ClipRRect(
                                                  borderRadius: BorderRadius.circular(6),
                                                  child: AppCachedImage(imageUrl: dish['image'].toString(), width: 36, height: 36),
                                                )
                                              : const Icon(Icons.restaurant, size: 14, color: AppColors.textTertiary),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Row(
                                          children: [
                                            Flexible(child: Text(_itemNom(dish), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500))),
                                            if (dishPromos.isNotEmpty) ...[
                                              const SizedBox(width: 6),
                                              ...dishPromos.take(1).map((p) => _promoBadge(p)),
                                            ],
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: 70,
                                        child: Text(_itemPrix(dish).toStringAsFixed(2).replaceAll('.', ','),
                                            style: GoogleFonts.nunito(fontSize: 13)),
                                      ),
                                      SizedBox(
                                        width: 80,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            InkWell(
                                              onTap: () {},
                                              child: Icon(Icons.visibility,
                                                  size: 14, color: _actif(dish) ? AppColors.success : AppColors.textTertiary),
                                            ),
                                            const SizedBox(width: 8),
                                            InkWell(
                                              onTap: () => widget.onDeleteDish(dish),
                                              child: const Icon(Icons.delete, size: 14, color: AppColors.error),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(AppTranslations.get('supplements'), style: AppTextStyles.h3),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => setState(() => _searchSupp = v),
                    style: GoogleFonts.nunito(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: AppTranslations.get('search_supplement'),
                      prefixIcon: const Icon(Icons.search, size: 16),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (filteredSupps.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text(AppTranslations.get('no_supplement'), style: GoogleFonts.nunito(color: AppColors.textTertiary))),
                    )
                  else
                    ...filteredSupps.map((supp) => Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: InkWell(
                            onTap: () => widget.onEditSupplement(supp),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.infoLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.sell, size: 16, color: AppColors.info),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(_itemNom(supp), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500)),
                                ),
                                Text(
                                  _itemPrix(supp) > 0 ? '+${_itemPrix(supp).toStringAsFixed(2)} €' : AppTranslations.get('free'),
                                  style: GoogleFonts.nunito(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => widget.onEditSupplement(supp),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.edit, size: 14, color: AppColors.textSecondary),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => widget.onDeleteSupplement(supp),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.delete, size: 14, color: AppColors.error),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupsStep extends StatefulWidget {
  final MenuState menuState;
  final VoidCallback onAddGroup;
  final Function(Map<String, dynamic>) onEditGroup;
  final Function(Map<String, dynamic>) onDeleteGroup;
  final VoidCallback onAddSupplement;
  final Function(Map<String, dynamic>) onEditSupplement;
  final Function(Map<String, dynamic>) onDeleteSupplement;

  const _GroupsStep({
    required this.menuState,
    required this.onAddGroup,
    required this.onEditGroup,
    required this.onDeleteGroup,
    required this.onAddSupplement,
    required this.onEditSupplement,
    required this.onDeleteSupplement,
  });

  @override
  State<_GroupsStep> createState() => _GroupsStepState();
}

class _GroupsStepState extends State<_GroupsStep> {
  String _searchSupp = '';
  String _searchGroup = '';

  @override
  Widget build(BuildContext context) {
    final supplements = widget.menuState.extras;
    final groups = widget.menuState.groupeExtras;

    final filteredSupps = supplements.where((s) {
      if (_searchSupp.trim().isNotEmpty) {
        return _itemNom(s).toLowerCase().contains(_searchSupp.toLowerCase());
      }
      return true;
    }).toList();

    final filteredGroups = groups.where((g) {
      if (_searchGroup.trim().isNotEmpty) {
        return _itemNom(g).toLowerCase().contains(_searchGroup.toLowerCase());
      }
      return true;
    }).toList();

    return Padding(
      padding: Responsive.screenPadding(context),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchSupp = v),
                  style: GoogleFonts.nunito(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: '${AppTranslations.get('search')} ${AppTranslations.get('supplement_list').toLowerCase()}',
                    prefixIcon: const Icon(Icons.search, size: 14),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchGroup = v),
                  style: GoogleFonts.nunito(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: '${AppTranslations.get('search')} ${AppTranslations.get('groups').toLowerCase()}',
                    prefixIcon: const Icon(Icons.search, size: 14),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(AppTranslations.get('extras_supplements'), style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildSupplementsColumn(filteredSupps, supplements, groups),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildGroupsColumn(filteredGroups, supplements),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onAddSupplement,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(AppTranslations.get('add_supplement')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onAddGroup,
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(AppTranslations.get('create_group')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplementsColumn(List<Map<String, dynamic>> supps, List<Map<String, dynamic>> allSupps, List<Map<String, dynamic>> groups) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTranslations.get('supplement_list'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 6),
        Expanded(
          child: supps.isEmpty
              ? Center(child: Text(AppTranslations.get('no_supplement_yet'),
                  style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12)))
              : ListView.builder(
                  itemCount: supps.length,
                  itemBuilder: (_, i) {
                    final supp = supps[i];
                    final group = groups.where((g) {
                      final gId = g['@id']?.toString() ?? _id(g);
                      return supp['groupeId']?.toString() == gId || supp['groupeId']?.toString() == _id(g);
                    }).toList();
                    final groupName = group.isNotEmpty ? _itemNom(group.first) : '';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: InkWell(
                        onTap: () => widget.onEditSupplement(supp),
                        child: Row(
                          children: [
                            Expanded(child: Text(_itemNom(supp), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w500))),
                            if (groupName.isNotEmpty)
                              Text(groupName, style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary)),
                            const SizedBox(width: 6),
                            Text(
                              _itemPrix(supp) > 0 ? '+${_itemPrix(supp).toStringAsFixed(2)} €' : AppTranslations.get('free'),
                              style: GoogleFonts.nunito(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => widget.onEditSupplement(supp),
                              child: const Padding(padding: EdgeInsets.all(2), child: Icon(Icons.edit, size: 13, color: AppColors.textSecondary)),
                            ),
                            InkWell(
                              onTap: () => widget.onDeleteSupplement(supp),
                              child: const Padding(padding: EdgeInsets.all(2), child: Icon(Icons.delete, size: 13, color: AppColors.error)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildGroupsColumn(List<Map<String, dynamic>> groups, List<Map<String, dynamic>> supplements) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTranslations.get('extras_list'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 6),
        Expanded(
          child: groups.isEmpty
              ? Center(child: Text(AppTranslations.get('no_group_yet'),
                  style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12)))
              : ListView.builder(
                  itemCount: groups.length,
                  itemBuilder: (_, i) {
                    final group = groups[i];
                    final suppIds = group['supplementIds'] is List ? (group['supplementIds'] as List) : [];
                    final groupSupps = supplements.where((s) {
                      return suppIds.any((sid) => sid.toString() == _id(s) || sid.toString() == (s['@id']?.toString() ?? ''));
                    }).toList();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(_itemNom(group), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14))),
                              InkWell(
                                onTap: () => widget.onEditGroup(group),
                                child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.edit, size: 14, color: AppColors.textSecondary)),
                              ),
                              InkWell(
                                onTap: () => widget.onDeleteGroup(group),
                                child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.delete, size: 14, color: AppColors.error)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              _groupTag(group['obligatoire'] == true ? AppTranslations.get('mandatory') : AppTranslations.get('optional'),
                                  group['obligatoire'] == true),
                              _groupTag(group['type'] == 'unique' ? AppTranslations.get('single_choice') : AppTranslations.get('multiple_choice'), false),
                              if ((group['min'] ?? 0) > 0) _groupTag('Min: ${group['min']}', false),
                              if (group['max'] != null) _groupTag('Max: ${group['max']}', false),
                            ],
                          ),
                          if (group['description'] != null && group['description'].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(group['description'].toString(),
                                  style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
                            ),
                          const SizedBox(height: 8),
                          if (groupSupps.isEmpty)
                            Text(AppTranslations.get('no_supplement_assigned'),
                                style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary))
                          else
                            ...groupSupps.map((s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(_itemNom(s), style: GoogleFonts.nunito(fontSize: 12))),
                                      Text(
                                        _itemPrix(s) > 0 ? '+${_itemPrix(s).toStringAsFixed(2)} €' : AppTranslations.get('free'),
                                        style: GoogleFonts.nunito(fontSize: 11, color: AppColors.accent),
                                      ),
                                    ],
                                  ),
                                )),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _groupTag(String label, bool highlighted) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.error.withValues(alpha: 0.1) : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w600,
          color: highlighted ? AppColors.error : AppColors.textSecondary)),
    );
  }
}

class _MenuFormView extends StatefulWidget {
  final Map<String, dynamic> menu;
  final List<Map<String, dynamic>> categories;
  final RestaurantState? restState;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;
  final Function(Map<String, dynamic>) onDelete;

  const _MenuFormView({
    required this.menu,
    required this.categories,
    this.restState,
    required this.onSave,
    required this.onCancel,
    required this.onDelete,
  });

  @override
  State<_MenuFormView> createState() => _MenuFormViewState();
}

class _MenuFormViewState extends State<_MenuFormView> {
  late String _nom;
  late String _description;
  late bool _actifVal;
  late List<String> _types;
  late List<String> _jours;
  late String _heureDebut;
  late String _heureFin;
  late bool _showSummerHours;
  late List<String> _summerJours;
  late String _summerHeureDebut;
  late String _summerHeureFin;
  late List<String> _summerMonths;

  @override
  void initState() {
    super.initState();
    _nom = (widget.menu['nom'] ?? '').toString();
    _description = (widget.menu['description'] ?? '').toString();
    _actifVal = widget.menu['actif'] ?? true;
    _types = widget.menu['types'] is List
        ? List<String>.from(widget.menu['types'])
        : ['livraison_emporter', 'sur_place'];
    _jours = widget.menu['jours'] is List
        ? List<String>.from(widget.menu['jours'])
        : List<String>.from(kDays);
    _heureDebut = (widget.menu['heureDebut'] ?? '12:00').toString();
    _heureFin = (widget.menu['heureFin'] ?? '15:00').toString();
    _showSummerHours = widget.menu['showSummerHours'] ?? false;
    _summerJours = widget.menu['summerJours'] is List
        ? List<String>.from(widget.menu['summerJours'])
        : List<String>.from(kDays);
    _summerHeureDebut = (widget.menu['summerHeureDebut'] ?? '12:00').toString();
    _summerHeureFin = (widget.menu['summerHeureFin'] ?? '19:00').toString();
    _summerMonths = widget.menu['summerMonths'] is List
        ? List<String>.from(widget.menu['summerMonths'])
        : List<String>.from(kSummerMonths);
  }

  bool get _isEdit => _id(widget.menu).isNotEmpty;

  Map<String, dynamic> _buildData() => {
    ...widget.menu,
    'nom': _nom,
    'description': _description,
    'actif': _actifVal,
    'types': _types,
    'jours': _jours,
    'heureDebut': _heureDebut,
    'heureFin': _heureFin,
    'showSummerHours': _showSummerHours,
    'summerJours': _summerJours,
    'summerHeureDebut': _summerHeureDebut,
    'summerHeureFin': _summerHeureFin,
    'summerMonths': _summerMonths,
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text(AppTranslations.get('menus'), style: GoogleFonts.nunito(fontSize: 13)),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(_isEdit ? AppTranslations.get('edit_menu') : AppTranslations.get('new_menu'), style: AppTextStyles.h2),
          const SizedBox(height: 20),
          _formSection(AppTranslations.get('menu_name'), TextField(
            controller: TextEditingController(text: _nom),
            onChanged: (v) => setState(() => _nom = v),
            style: GoogleFonts.nunito(),
            decoration: InputDecoration(
              hintText: AppTranslations.get('menu_name_hint'),
              hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
            ),
          )),
          const SizedBox(height: 16),
          _formSection(AppTranslations.get('service_type'), Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.restState?.isDeliveryOrTakeawayEnabled ?? true)
                _orangeCheckbox(AppTranslations.get('delivery_takeaway'), _types.contains('livraison_emporter'),
                    (v) => setState(() {
                      if (v) _types.add('livraison_emporter');
                      else _types.remove('livraison_emporter');
                    })),
              if ((widget.restState?.isDeliveryOrTakeawayEnabled ?? true) && (widget.restState?.isSurPlaceEnabled ?? true))
                const SizedBox(height: 6),
              if (widget.restState?.isSurPlaceEnabled ?? true)
                _orangeCheckbox(AppTranslations.get('dine_in'), _types.contains('sur_place'),
                    (v) => setState(() {
                      if (v) _types.add('sur_place');
                      else _types.remove('sur_place');
                    })),
            ],
          )),
          const SizedBox(height: 16),
          _buildDaysAndHoursCard(),
          const SizedBox(height: 16),
          _buildSummerToggle(),
          if (_showSummerHours) ...[
            const SizedBox(height: 12),
            _buildSummerHoursCard(),
          ],
          const SizedBox(height: 16),
          _buildToggleRow(AppTranslations.get('menu_active'), AppTranslations.get('make_menu_visible'), _actifVal,
              (v) => setState(() => _actifVal = v)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _nom.trim().isEmpty ? null : () => widget.onSave(_buildData()),
                  child: Text(_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create'), style: GoogleFonts.nunito()),
                ),
              ),
              if (_isEdit) ...[
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => widget.onDelete(_buildData()),
                  icon: const Icon(Icons.delete, size: 16, color: AppColors.error),
                  label: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _formSection(String label, Widget child) {
    final hasAsterisk = label.endsWith(' *');
    final displayLabel = hasAsterisk ? label.substring(0, label.length - 2) : label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: displayLabel,
            style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary),
            children: hasAsterisk ? [
              TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error)),
            ] : null,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _orangeCheckbox(String label, bool value, Function(bool) onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? AppColors.accent : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: value ? AppColors.accent : AppColors.border),
            ),
            child: value ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.nunito(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildDaysAndHoursCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('days_hours'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 8),
          _orangeCheckbox(AppTranslations.get('select_all'), _jours.length == kDays.length,
              (v) => setState(() => _jours = v ? List<String>.from(kDays) : [])),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kDays.map((day) {
              final active = _jours.contains(day);
              return GestureDetector(
                onTap: () => setState(() {
                  if (active) _jours.remove(day);
                  else _jours.add(day);
                }),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(day, style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: active ? Colors.white : AppColors.textSecondary,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      )),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: 4,
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _timeDropdown(AppTranslations.get('start'), _heureDebut, (v) => setState(() => _heureDebut = v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('—', style: GoogleFonts.nunito(color: AppColors.textTertiary)),
              ),
              _timeDropdown(AppTranslations.get('end'), _heureFin, (v) => setState(() => _heureFin = v)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeDropdown(String label, String value, Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: kTimeOptions.contains(value) ? value : kTimeOptions.first,
              isDense: true,
              style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary),
              items: kTimeOptions.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => onChanged(v ?? value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummerToggle() {
    return Row(
      children: [
        _orangeCheckbox('', _showSummerHours,
            (v) => setState(() => _showSummerHours = v)),
        const Icon(Icons.wb_sunny, size: 16, color: AppColors.accent),
        const SizedBox(width: 6),
        Text(AppTranslations.get('summer_hours_period'), style: GoogleFonts.nunito(fontSize: 13)),
        if (_showSummerHours) ...[
          const Spacer(),
          InkWell(
            onTap: () => setState(() => _showSummerHours = false),
            child: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.error)),
          ),
        ],
      ],
    );
  }

  Widget _buildSummerHoursCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('summer_hours'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kSummerMonths.map((month) {
              final active = _summerMonths.contains(month);
              return GestureDetector(
                onTap: () => setState(() {
                  if (active) _summerMonths.remove(month);
                  else _summerMonths.add(month);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: active ? AppColors.accent : AppColors.border),
                  ),
                  child: Text(month, style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          _orangeCheckbox(AppTranslations.get('select_all'), _summerJours.length == kDays.length,
              (v) => setState(() => _summerJours = v ? List<String>.from(kDays) : [])),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: kDays.map((day) {
              final active = _summerJours.contains(day);
              return GestureDetector(
                onTap: () => setState(() {
                  if (active) _summerJours.remove(day);
                  else _summerJours.add(day);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppColors.accent : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(day, style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: active ? Colors.white : AppColors.textSecondary,
                  )),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _timeDropdown(AppTranslations.get('start'), _summerHeureDebut, (v) => setState(() => _summerHeureDebut = v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('—', style: GoogleFonts.nunito(color: AppColors.textTertiary)),
              ),
              _timeDropdown(AppTranslations.get('end'), _summerHeureFin, (v) => setState(() => _summerHeureFin = v)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow(String label, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: (v) => onChanged(v),
            activeColor: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _CategoryFormView extends StatefulWidget {
  final Map<String, dynamic> category;
  final List<Map<String, dynamic>> menus;
  final List<Map<String, dynamic>> dishes;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;
  final Function(Map<String, dynamic>) onEditDish;

  const _CategoryFormView({
    required this.category,
    required this.menus,
    required this.dishes,
    required this.onSave,
    required this.onCancel,
    required this.onEditDish,
  });

  @override
  State<_CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<_CategoryFormView> {
  late String _nom;
  late String _description;
  late List<String> _menuIds;

  @override
  void initState() {
    super.initState();
    _nom = (widget.category['nom'] ?? '').toString();
    _description = (widget.category['description'] ?? '').toString();
    final existing = widget.category['menuIds'];
    if (existing is List) {
      _menuIds = existing.map((e) => e.toString()).toList();
    } else if (widget.category['menuId'] != null) {
      _menuIds = [widget.category['menuId'].toString()];
    } else {
      _menuIds = [];
    }
  }

  bool get _isEdit => _id(widget.category).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final catId = _id(widget.category);
    final catDishes = _isEdit
        ? widget.dishes.where((d) {
            final dCatId = d['categorieId']?.toString() ?? d['categorie']?.toString() ?? '';
            return dCatId.contains(catId) || dCatId == catId;
          }).toList()
        : <Map<String, dynamic>>[];

    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text(AppTranslations.get('category'), style: GoogleFonts.nunito(fontSize: 13)),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(_isEdit ? AppTranslations.get('edit_category') : AppTranslations.get('new_category'), style: AppTextStyles.h2),
          const SizedBox(height: 20),
          RichText(text: TextSpan(
            text: AppTranslations.get('name'),
            style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary),
            children: [TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error))],
          )),
          const SizedBox(height: 6),
          TextField(
            controller: TextEditingController(text: _nom),
            onChanged: (v) => setState(() => _nom = v),
            style: GoogleFonts.nunito(),
            decoration: InputDecoration(hintText: AppTranslations.get('category_name'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('description'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: TextEditingController(text: _description),
            onChanged: (v) => _description = v,
            style: GoogleFonts.nunito(),
            maxLines: 3,
            decoration: InputDecoration(hintText: AppTranslations.get('description_optional'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('associated_menus'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          ...widget.menus.map((menu) {
            final menuId = _id(menu);
            final selected = _menuIds.contains(menuId);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                onTap: () => setState(() {
                  if (selected) _menuIds.remove(menuId);
                  else _menuIds.add(menuId);
                }),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.accent : Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                      ),
                      child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 8),
                    Text(_itemNom(menu), style: GoogleFonts.nunito(fontSize: 13)),
                  ],
                ),
              ),
            );
          }),
          if (_isEdit && catDishes.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(AppTranslations.get('dishes_in_category'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 8),
            ...catDishes.map((dish) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(_itemNom(dish), style: GoogleFonts.nunito(fontSize: 13))),
                      Text('${_itemPrix(dish).toStringAsFixed(2)} €',
                          style: GoogleFonts.nunito(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => widget.onEditDish(dish),
                        child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.edit, size: 14, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nom.trim().isEmpty ? null : () => widget.onSave({
                ...widget.category,
                'nom': _nom,
                'description': _description,
                'menuIds': _menuIds,
              }),
              child: Text(_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create'), style: GoogleFonts.nunito()),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _DishFormView extends StatefulWidget {
  final Map<String, dynamic> dish;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> apiTypePlats;
  final List<Map<String, dynamic>> apiAllergenes;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;
  final Function(Map<String, dynamic>) onEditExtras;

  const _DishFormView({
    required this.dish,
    required this.categories,
    this.apiTypePlats = const [],
    this.apiAllergenes = const [],
    required this.onSave,
    required this.onCancel,
    required this.onEditExtras,
  });

  @override
  State<_DishFormView> createState() => _DishFormViewState();
}

class _DishFormViewState extends State<_DishFormView> {
  late String _nom;
  late String _description;
  late double _prix;
  late bool _actifVal;
  late List<String> _allergenes;
  late List<String> _diet;
  late String _typeItem;
  late List<String> _categorieIds;
  late String _itemType;

  @override
  void initState() {
    super.initState();
    _nom = (widget.dish['nom'] ?? '').toString();
    _description = (widget.dish['description'] ?? '').toString();
    _prix = _prixVal(widget.dish);
    _actifVal = widget.dish['actif'] ?? true;
    _allergenes = widget.dish['allergenes'] is List ? List<String>.from(widget.dish['allergenes']) : [];
    _diet = widget.dish['diet'] is List ? List<String>.from(widget.dish['diet']) : [];
    _typeItem = (widget.dish['typeItem'] ?? 'Plat').toString();
    _categorieIds = widget.dish['categorieIds'] is List
        ? List<String>.from(widget.dish['categorieIds'])
        : (widget.dish['categorieId'] != null ? [widget.dish['categorieId'].toString()] : []);
    _itemType = (widget.dish['itemType'] ?? 'plat').toString();
  }

  double _prixVal(Map<String, dynamic> d) {
    final p = d['prix'] ?? d['price'] ?? 0;
    return p is num ? p.toDouble() : double.tryParse(p.toString()) ?? 0;
  }

  bool get _isEdit => _id(widget.dish).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text(
              '${AppTranslations.get('dishes_supplement_nav')} - ${_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create_new')} ${_itemType == 'supplement' ? AppTranslations.get('supplement_label') : AppTranslations.get('dish_label')}',
              style: GoogleFonts.nunito(fontSize: 13),
            ),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: TextEditingController(text: _nom),
            onChanged: (v) => setState(() => _nom = v),
            style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: AppTranslations.get('dish_name'),
              hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 20),
              border: InputBorder.none,
            ),
          ),
          Text(AppTranslations.get('mandatory_field'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildImageUpload()),
              const SizedBox(width: 16),
              Expanded(child: _buildTypeRadios()),
            ],
          ),
          const SizedBox(height: 16),
          _buildDescriptionCard(),
          const SizedBox(height: 16),
          _buildItemTypeAndAllergens(),
          const SizedBox(height: 16),
          if (_itemType == 'plat') _buildCategorySection(),
          const SizedBox(height: 16),
          _buildPriceSection(),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _nom.trim().isEmpty ? null : () => widget.onSave({
                    ...widget.dish,
                    'nom': _nom,
                    'description': _description,
                    'prix': _prix,
                    'actif': _actifVal,
                    'allergenes': _allergenes,
                    'diet': _diet,
                    'typeItem': _typeItem,
                    'categorieIds': _categorieIds,
                    'itemType': _itemType,
                  }),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  ),
                  child: Text(_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create'), style: GoogleFonts.nunito()),
                ),
              ),
              if (_isEdit) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onCancel,
                    icon: const Icon(Icons.delete, size: 16),
                    label: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildImageUpload() {
    final imageUrl = widget.dish['image']?.toString() ?? widget.dish['photo']?.toString();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AppCachedImage(imageUrl: imageUrl, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.upload, size: 24, color: AppColors.textTertiary),
                      const SizedBox(height: 6),
                      Text(AppTranslations.get('upload_image'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          Column(
            children: [
              Text('JPEG, PNG', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary)),
              Text('Max 12 MB · 440×550 px', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, size: 14),
            label: Text(AppTranslations.get('edit_add'), style: GoogleFonts.nunito(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeRadios() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _radioOption(AppTranslations.get('dish_label'), 'plat'),
          _radioOption(AppTranslations.get('supplement_label'), 'supplement'),
          const SizedBox(height: 12),
          if (_itemType == 'plat')
            InkWell(
              onTap: () => widget.onEditExtras(widget.dish),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.check, size: 12, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(AppTranslations.get('extras_supplements'), style: GoogleFonts.nunito(fontSize: 12)),
                  const Spacer(),
                  Text(AppTranslations.get('edit'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _radioOption(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => setState(() => _itemType = value),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _itemType == value ? AppColors.accent : AppColors.border, width: 2),
              ),
              child: _itemType == value
                  ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)))
                  : null,
            ),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.nunito(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(AppTranslations.get('description_optional'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: kDietOptions.map((d) {
              final selected = _diet.contains(d);
              return InkWell(
                onTap: () => setState(() {
                  if (selected) _diet.remove(d);
                  else _diet.add(d);
                }),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.accent : Colors.white,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                      ),
                      child: selected ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 4),
                    Text('${kDietEmojis[d] ?? ''} $d', style: GoogleFonts.nunito(fontSize: 11)),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: TextEditingController(text: _description),
            onChanged: (v) => _description = v,
            style: GoogleFonts.nunito(fontSize: 13),
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppTranslations.get('dish_desc_hint'),
              hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTypeAndAllergens() {
    final typeOptions = widget.apiTypePlats.isNotEmpty
        ? widget.apiTypePlats.map((tp) => (tp['nom'] ?? tp['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList()
        : kItemTypes;
    final allergenOptions = widget.apiAllergenes.isNotEmpty
        ? widget.apiAllergenes.map((a) => (a['nom'] ?? a['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList()
        : kAllergens;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTranslations.get('item_type'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                ...typeOptions.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: InkWell(
                        onTap: () => setState(() => _typeItem = t),
                        child: Row(
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: _typeItem == t ? AppColors.accent : AppColors.border, width: 2),
                              ),
                              child: _typeItem == t
                                  ? Center(child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)))
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(t, style: GoogleFonts.nunito(fontSize: 13)),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTranslations.get('allergen_list'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: allergenOptions.map((a) {
                    final selected = _allergenes.contains(a);
                    return InkWell(
                      onTap: () => setState(() {
                        if (selected) _allergenes.remove(a);
                        else _allergenes.add(a);
                      }),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.accent : Colors.white,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                            ),
                            child: selected ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
                          ),
                          const SizedBox(width: 4),
                          Text(a, style: GoogleFonts.nunito(fontSize: 11)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(text: TextSpan(
            text: AppTranslations.get('category'),
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14),
            children: [TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error))],
          )),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: widget.categories.map((cat) {
              final catId = _id(cat);
              final selected = _categorieIds.contains(catId);
              return InkWell(
                onTap: () => setState(() {
                  if (selected) _categorieIds.remove(catId);
                  else _categorieIds.add(catId);
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.accent : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_itemNom(cat), style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: selected ? Colors.white : AppColors.textSecondary,
                      )),
                      if (selected) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.check, size: 12, color: Colors.white),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(text: TextSpan(
            text: AppTranslations.get('price_ttc'),
            style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14),
            children: [TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error))],
          )),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
                ),
                child: Text('€', style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: TextField(
                  controller: TextEditingController(text: _prix > 0 ? _prix.toStringAsFixed(2).replaceAll('.', ',') : ''),
                  onChanged: (v) => _prix = double.tryParse(v.replaceAll(',', '.')) ?? 0,
                  inputFormatters: [_CommaDecimalFormatter()],
                  style: GoogleFonts.nunito(),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: '00,00',
                    hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupplementFormView extends StatefulWidget {
  final Map<String, dynamic> supplement;
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> apiAllergenes;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;

  const _SupplementFormView({
    required this.supplement,
    required this.groups,
    this.apiAllergenes = const [],
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<_SupplementFormView> createState() => _SupplementFormViewState();
}

class _SupplementFormViewState extends State<_SupplementFormView> {
  late String _nom;
  late String _description;
  late double _prix;
  late bool _actifVal;
  late String _groupeId;
  late List<String> _allergenes;
  late List<String> _diet;

  @override
  void initState() {
    super.initState();
    _nom = (widget.supplement['nom'] ?? '').toString();
    _description = (widget.supplement['description'] ?? '').toString();
    final p = widget.supplement['prix'] ?? widget.supplement['price'] ?? 0;
    _prix = p is num ? p.toDouble() : double.tryParse(p.toString()) ?? 0;
    _actifVal = widget.supplement['actif'] ?? true;
    _groupeId = (widget.supplement['groupeId'] ?? '').toString();
    _allergenes = widget.supplement['allergenes'] is List ? List<String>.from(widget.supplement['allergenes']) : [];
    _diet = widget.supplement['diet'] is List ? List<String>.from(widget.supplement['diet']) : [];
  }

  bool get _isEdit => _id(widget.supplement).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text(
              '${AppTranslations.get('dishes_supplement_nav')} - ${_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create_new')} ${AppTranslations.get('supplement_label')}',
              style: GoogleFonts.nunito(fontSize: 13),
            ),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: TextEditingController(text: _nom),
            onChanged: (v) => setState(() => _nom = v),
            style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: AppTranslations.get('supplement_name'),
              hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 20),
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTranslations.get('description_optional'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: kDietOptions.map((d) {
                    final selected = _diet.contains(d);
                    return InkWell(
                      onTap: () => setState(() {
                        if (selected) _diet.remove(d);
                        else _diet.add(d);
                      }),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.accent : Colors.white,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                            ),
                            child: selected ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
                          ),
                          const SizedBox(width: 4),
                          Text('${kDietEmojis[d] ?? ''} $d', style: GoogleFonts.nunito(fontSize: 11)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: TextEditingController(text: _description),
                  onChanged: (v) => _description = v,
                  style: GoogleFonts.nunito(fontSize: 13),
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: AppTranslations.get('supplement_desc'),
                    hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppTranslations.get('supplement_group'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _groupeId.isEmpty ? null : _groupeId,
                            hint: Text(AppTranslations.get('no_group'), style: GoogleFonts.nunito(fontSize: 13)),
                            isDense: true,
                            isExpanded: true,
                            style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary),
                            items: [
                              DropdownMenuItem(value: '', child: Text(AppTranslations.get('no_group'), style: GoogleFonts.nunito(fontSize: 13))),
                              ...widget.groups.map((g) => DropdownMenuItem(
                                    value: _id(g),
                                    child: Text(_itemNom(g), style: GoogleFonts.nunito(fontSize: 13)),
                                  )),
                            ],
                            onChanged: (v) => setState(() => _groupeId = v ?? ''),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(AppTranslations.get('supplement_active'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 13)),
                                Text(AppTranslations.get('make_supplement_available'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Switch(value: _actifVal, onChanged: (v) => setState(() => _actifVal = v), activeColor: AppColors.success),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppTranslations.get('allergen_list'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: (widget.apiAllergenes.isNotEmpty
                            ? widget.apiAllergenes.map((a) => (a['nom'] ?? a['name'] ?? '').toString()).where((n) => n.isNotEmpty).toList()
                            : kAllergens).map((a) {
                          final selected = _allergenes.contains(a);
                          return InkWell(
                            onTap: () => setState(() {
                              if (selected) _allergenes.remove(a);
                              else _allergenes.add(a);
                            }),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: selected ? AppColors.accent : Colors.white,
                                    borderRadius: BorderRadius.circular(3),
                                    border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                                  ),
                                  child: selected ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
                                ),
                                const SizedBox(width: 4),
                                Text(a, style: GoogleFonts.nunito(fontSize: 11)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(text: TextSpan(
                  text: AppTranslations.get('price_ttc'),
                  style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14),
                  children: [TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error))],
                )),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
                      ),
                      child: Text('€', style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                    Expanded(
                      child: TextField(
                        controller: TextEditingController(text: _prix > 0 ? _prix.toStringAsFixed(2).replaceAll('.', ',') : ''),
                        onChanged: (v) => _prix = double.tryParse(v.replaceAll(',', '.')) ?? 0,
                        inputFormatters: [_CommaDecimalFormatter()],
                        style: GoogleFonts.nunito(),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          hintText: '00,00',
                          hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
                          border: const OutlineInputBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(10))),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nom.trim().isEmpty ? null : () => widget.onSave({
                ...widget.supplement,
                'nom': _nom,
                'description': _description,
                'prix': _prix,
                'actif': _actifVal,
                'groupeId': _groupeId,
                'allergenes': _allergenes,
                'diet': _diet,
              }),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              ),
              child: Text(_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create'), style: GoogleFonts.nunito()),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _GroupFormView extends StatefulWidget {
  final Map<String, dynamic> group;
  final List<Map<String, dynamic>> supplements;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;

  const _GroupFormView({
    required this.group,
    required this.supplements,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<_GroupFormView> createState() => _GroupFormViewState();
}

class _GroupFormViewState extends State<_GroupFormView> {
  late String _nom;
  late String _description;
  late String _type;
  late bool _obligatoire;
  late int _min;
  late int? _max;
  late int? _maxPerItem;
  late List<String> _supplementIds;
  late Map<String, double> _contextualPrices;
  bool _showCheckboxes = false;
  String? _selectedSupplementToAdd;
  String? _editingCtxPriceId;
  late TextEditingController _ctxPriceController;

  @override
  void initState() {
    super.initState();
    _nom = (widget.group['nom'] ?? '').toString();
    _description = (widget.group['description'] ?? '').toString();
    _type = (widget.group['type'] ?? 'multiple').toString();
    _obligatoire = widget.group['obligatoire'] ?? false;
    _min = widget.group['min'] ?? 0;
    _max = widget.group['max'];
    _maxPerItem = widget.group['maxPerItem'];
    _supplementIds = widget.group['supplementIds'] is List
        ? List<String>.from(widget.group['supplementIds'])
        : [];
    _contextualPrices = {};
    if (widget.group['contextualPrices'] is List) {
      for (final cp in widget.group['contextualPrices']) {
        final sid = (cp['supplementId'] ?? '').toString();
        final price = (cp['price'] ?? cp['prix'] ?? 0);
        if (sid.isNotEmpty) {
          _contextualPrices[sid] = price is num ? price.toDouble() : double.tryParse(price.toString()) ?? 0;
        }
      }
    }
    _ctxPriceController = TextEditingController();
  }

  @override
  void dispose() {
    _ctxPriceController.dispose();
    super.dispose();
  }

  bool get _isEdit => _id(widget.group).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onCancel,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text(AppTranslations.get('extras_groups'), style: GoogleFonts.nunito(fontSize: 13)),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(_isEdit ? AppTranslations.get('edit_group') : AppTranslations.get('new_group'), style: AppTextStyles.h2),
          const SizedBox(height: 20),
          RichText(text: TextSpan(
            text: AppTranslations.get('name'),
            style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            children: [TextSpan(text: ' *', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.error))],
          )),
          const SizedBox(height: 6),
          TextField(
            controller: TextEditingController(text: _nom),
            onChanged: (v) => setState(() => _nom = v),
            style: GoogleFonts.nunito(),
            decoration: InputDecoration(hintText: AppTranslations.get('group_name'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('description'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: TextEditingController(text: _description),
            onChanged: (v) => _description = v,
            style: GoogleFonts.nunito(),
            maxLines: 2,
            decoration: InputDecoration(hintText: AppTranslations.get('description_optional'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('selection_type'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              _typeRadio(AppTranslations.get('multiple_choice'), 'multiple'),
              const SizedBox(width: 16),
              _typeRadio(AppTranslations.get('single_choice'), 'unique'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTranslations.get('mandatory'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Switch(value: _obligatoire, onChanged: (v) => setState(() => _obligatoire = v), activeColor: AppColors.accent),
                  ],
                ),
              ),
              if (_type == 'multiple') ...[
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppTranslations.get('min'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: TextEditingController(text: _min.toString()),
                        onChanged: (v) => _min = int.tryParse(v) ?? 0,
                        style: GoogleFonts.nunito(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(isDense: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppTranslations.get('max'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: TextEditingController(text: _max?.toString() ?? ''),
                        onChanged: (v) => _max = int.tryParse(v),
                        style: GoogleFonts.nunito(),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(isDense: true, hintText: AppTranslations.get('unlimited'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppTranslations.get('max_per_item'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: TextEditingController(text: _maxPerItem?.toString() ?? ''),
                        onChanged: (v) => _maxPerItem = int.tryParse(v),
                        style: GoogleFonts.nunito(),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(isDense: true, hintText: AppTranslations.get('unlimited'), hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(AppTranslations.get('group_supplements'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
              if (!_showCheckboxes && _supplementIds.isNotEmpty)
                TextButton.icon(
                  onPressed: () => setState(() => _showCheckboxes = true),
                  icon: const Icon(Icons.edit, size: 14),
                  label: Text(AppTranslations.get('edit'), style: GoogleFonts.nunito(fontSize: 12)),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_showCheckboxes) ...[
            ...widget.supplements.map((supp) {
              final suppId = _id(supp);
              final selected = _supplementIds.contains(suppId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: InkWell(
                  onTap: () => setState(() {
                    if (selected) _supplementIds.remove(suppId);
                    else _supplementIds.add(suppId);
                  }),
                  child: Row(
                    children: [
                      Container(
                        width: 20, height: 20,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.accent : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: selected ? AppColors.accent : AppColors.border),
                        ),
                        child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_itemNom(supp), style: GoogleFonts.nunito(fontSize: 13))),
                      Text(
                        _itemPrix(supp) > 0 ? '+${_itemPrix(supp).toStringAsFixed(2)} €' : AppTranslations.get('free'),
                        style: GoogleFonts.nunito(fontSize: 11, color: AppColors.accent),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => setState(() => _showCheckboxes = false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                ),
                child: Text(AppTranslations.get('finish_selection'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSupplementToAdd,
                    hint: Text(AppTranslations.get('select_supplement'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
                    items: widget.supplements
                        .where((s) => !_supplementIds.contains(_id(s)))
                        .map((s) => DropdownMenuItem<String>(
                              value: _id(s),
                              child: Text(_itemNom(s), style: GoogleFonts.nunito(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedSupplementToAdd = v),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _selectedSupplementToAdd != null ? () {
                    setState(() {
                      _supplementIds.add(_selectedSupplementToAdd!);
                      _selectedSupplementToAdd = null;
                    });
                  } : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(AppTranslations.get('add'), style: GoogleFonts.nunito(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_supplementIds.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(AppTranslations.get('no_supplement_added'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
              )
            else
              ..._supplementIds.map((sid) {
                final supp = widget.supplements.where((s) => _id(s) == sid);
                if (supp.isEmpty) return const SizedBox.shrink();
                final s = supp.first;
                final hasCtxPrice = _contextualPrices.containsKey(sid);
                final displayPrice = hasCtxPrice ? _contextualPrices[sid]! : _itemPrix(s);
                final isEditingPrice = _editingCtxPriceId == sid;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: hasCtxPrice ? AppColors.primary.withValues(alpha: 0.3) : AppColors.accent.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(_itemNom(s), style: GoogleFonts.nunito(fontSize: 13))),
                          if (!isEditingPrice) ...[
                            InkWell(
                              onTap: () => setState(() {
                                _editingCtxPriceId = sid;
                                _ctxPriceController.text = displayPrice.toStringAsFixed(2).replaceAll('.', ',');
                              }),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    displayPrice > 0 ? '+${displayPrice.toStringAsFixed(2)} €' : AppTranslations.get('free'),
                                    style: GoogleFonts.nunito(fontSize: 11, color: hasCtxPrice ? AppColors.primary : AppColors.accent, fontWeight: FontWeight.w600),
                                  ),
                                  if (hasCtxPrice)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 2),
                                      child: Icon(Icons.edit, size: 10, color: AppColors.primary.withValues(alpha: 0.6)),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => setState(() {
                              _supplementIds.remove(sid);
                              _contextualPrices.remove(sid);
                            }),
                            child: const Icon(Icons.close, size: 16, color: AppColors.error),
                          ),
                        ],
                      ),
                      if (isEditingPrice)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Text(AppTranslations.get('group_price'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textSecondary)),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 80,
                                child: TextField(
                                  controller: _ctxPriceController,
                                  style: GoogleFonts.nunito(fontSize: 12),
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  inputFormatters: [_CommaDecimalFormatter()],
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    suffixText: '€',
                                    suffixStyle: GoogleFonts.nunito(fontSize: 11),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () {
                                  final newPrice = double.tryParse(_ctxPriceController.text.replaceAll(',', '.')) ?? displayPrice;
                                  setState(() {
                                    _contextualPrices[sid] = newPrice;
                                    _editingCtxPriceId = null;
                                  });
                                },
                                child: const Icon(Icons.check_circle, size: 18, color: AppColors.success),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: () => setState(() {
                                  _contextualPrices.remove(sid);
                                  _editingCtxPriceId = null;
                                }),
                                child: Icon(Icons.refresh, size: 16, color: AppColors.textTertiary.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nom.trim().isEmpty ? null : () {
                final ctxList = _contextualPrices.entries
                    .map((e) => {'supplementId': e.key, 'groupId': _id(widget.group), 'price': e.value})
                    .toList();
                widget.onSave({
                  ...widget.group,
                  'nom': _nom,
                  'description': _description,
                  'type': _type,
                  'obligatoire': _obligatoire,
                  'min': _min,
                  'max': _max,
                  'maxPerItem': _maxPerItem,
                  'supplementIds': _supplementIds,
                  'contextualPrices': ctxList,
                });
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              ),
              child: Text(_isEdit ? AppTranslations.get('edit') : AppTranslations.get('create'), style: GoogleFonts.nunito()),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _typeRadio(String label, String value) {
    return InkWell(
      onTap: () => setState(() => _type = value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _type == value ? AppColors.accent : AppColors.border, width: 2),
            ),
            child: _type == value
                ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)))
                : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.nunito(fontSize: 13)),
        ],
      ),
    );
  }
}

class _DishExtrasPageView extends StatefulWidget {
  final Map<String, dynamic> dish;
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> supplements;
  final VoidCallback onBack;
  final VoidCallback onAddGroup;
  final Function(Map<String, dynamic>) onEditGroup;
  final Function(String) onDeleteGroup;
  final Function(String id, Map<String, dynamic> data) onUpdateSupplement;
  final Function(String groupId, List<String> newSupplementIds) onReorderSupplements;

  const _DishExtrasPageView({
    required this.dish,
    required this.groups,
    required this.supplements,
    required this.onBack,
    required this.onAddGroup,
    required this.onEditGroup,
    required this.onDeleteGroup,
    required this.onUpdateSupplement,
    required this.onReorderSupplements,
  });

  @override
  State<_DishExtrasPageView> createState() => _DishExtrasPageViewState();
}

class _DishExtrasPageViewState extends State<_DishExtrasPageView> {
  String _searchGroup = '';
  Map<String, bool> _expandedGroups = {};
  String? _editingPriceSupId;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController();
    for (final g in widget.groups) {
      _expandedGroups[_id(g)] = true;
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _expandAll() {
    final all = <String, bool>{};
    for (final g in widget.groups) {
      all[_id(g)] = true;
    }
    setState(() => _expandedGroups = all);
  }

  void _collapseAll() => setState(() => _expandedGroups = {});

  void _startEditPrice(Map<String, dynamic> supp) {
    setState(() {
      _editingPriceSupId = _id(supp);
      _priceController.text = _itemPrix(supp).toStringAsFixed(2).replaceAll('.', ',');
    });
  }

  void _savePrice(Map<String, dynamic> supp) {
    final newPrice = double.tryParse(_priceController.text.replaceAll(',', '.')) ?? _itemPrix(supp);
    widget.onUpdateSupplement(_id(supp), {'prix': newPrice});
    setState(() => _editingPriceSupId = null);
  }

  List<Map<String, dynamic>> _getGroupSupplements(Map<String, dynamic> group) {
    final suppIds = group['supplementIds'] is List ? (group['supplementIds'] as List) : [];
    final ordered = <Map<String, dynamic>>[];
    for (final sid in suppIds) {
      final match = widget.supplements.where((s) =>
        sid.toString() == _id(s) || sid.toString() == (s['@id']?.toString() ?? '')
      );
      if (match.isNotEmpty) ordered.add(match.first);
    }
    return ordered;
  }

  @override
  Widget build(BuildContext context) {
    final dishName = _itemNom(widget.dish);
    final filteredGroups = widget.groups.where((g) {
      if (_searchGroup.trim().isNotEmpty) {
        return _itemNom(g).toLowerCase().contains(_searchGroup.toLowerCase());
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: Responsive.screenPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: widget.onBack,
            icon: const Icon(Icons.chevron_left, size: 18),
            label: Text('$dishName - ${AppTranslations.get('extras_supplements')}', style: GoogleFonts.nunito(fontSize: 13)),
            style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchGroup = v),
                  style: GoogleFonts.nunito(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: AppTranslations.get('search_extras'),
                    prefixIcon: const Icon(Icons.search, size: 16),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: widget.onAddGroup,
                child: Text(AppTranslations.get('add'), style: GoogleFonts.nunito()),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              InkWell(
                onTap: _expandAll,
                child: Text(AppTranslations.get('expand_all'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
              Text(' | ', style: GoogleFonts.nunito(color: AppColors.border)),
              InkWell(
                onTap: _collapseAll,
                child: Text(AppTranslations.get('collapse_all'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...filteredGroups.map((group) {
            final gId = _id(group);
            final isExpanded = _expandedGroups[gId] == true;
            final groupSupps = _getGroupSupplements(group);
            final typeLabel = group['type'] == 'unique' ? AppTranslations.get('type_supplement_label') : AppTranslations.get('type_extra_group_label');
            final obligStr = group['obligatoire'] == true ? AppTranslations.get('mandatory') : AppTranslations.get('optional');
            final minVal = group['min'] ?? 0;
            final maxVal = group['max'];
            final maxPerItemVal = group['maxPerItem'];
            final condLabel = '$obligStr | min: $minVal${maxVal != null ? ' | max: $maxVal' : ''}${maxPerItemVal != null ? ' | ${AppTranslations.get('max_per_item')}: $maxPerItemVal' : ''}';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => setState(() => _expandedGroups[gId] = !isExpanded),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(isExpanded ? Icons.expand_more : Icons.chevron_right, size: 16, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_itemNom(group), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14)),
                                const SizedBox(height: 2),
                                Text(condLabel, style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary)),
                              ],
                            ),
                          ),
                          Text(typeLabel, style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => widget.onEditGroup(group),
                            child: const Icon(Icons.edit, size: 14, color: AppColors.primary),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => widget.onDeleteGroup(gId),
                            child: const Icon(Icons.delete, size: 14, color: AppColors.error),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isExpanded)
                    Container(
                      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
                      child: groupSupps.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(AppTranslations.get('no_supplement_in_group'),
                                  style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 12)),
                            )
                          : ReorderableListView(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              buildDefaultDragHandles: false,
                              onReorder: (oldIndex, newIndex) {
                                if (newIndex > oldIndex) newIndex--;
                                final ids = groupSupps.map((s) {
                                  final atId = s['@id']?.toString();
                                  return atId != null && atId.isNotEmpty ? atId : _id(s);
                                }).toList();
                                final movedId = ids.removeAt(oldIndex);
                                ids.insert(newIndex, movedId);
                                widget.onReorderSupplements(gId, ids);
                              },
                              children: groupSupps.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final supp = entry.value;
                                final supId = _id(supp);
                                final isEditingPrice = _editingPriceSupId == supId;

                                return Padding(
                                  key: ValueKey(supId),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  child: Row(
                                    children: [
                                      ReorderableDragStartListener(
                                        index: idx,
                                        child: const Icon(Icons.drag_handle, size: 14, color: AppColors.textTertiary),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(_itemNom(supp), style: GoogleFonts.nunito(fontSize: 13))),
                                      if (isEditingPrice)
                                        SizedBox(
                                          width: 80,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 55,
                                                height: 28,
                                                child: TextField(
                                                  controller: _priceController,
                                                  autofocus: true,
                                                  inputFormatters: [_CommaDecimalFormatter()],
                                                  style: GoogleFonts.nunito(fontSize: 12),
                                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                  decoration: InputDecoration(
                                                    isDense: true,
                                                    hintText: '00,00',
                                                    contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                                  ),
                                                  onSubmitted: (_) => _savePrice(supp),
                                                ),
                                              ),
                                              const SizedBox(width: 2),
                                              InkWell(
                                                onTap: () => _savePrice(supp),
                                                child: const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                                              ),
                                            ],
                                          ),
                                        )
                                      else
                                        InkWell(
                                          onTap: () => _startEditPrice(supp),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.accent.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text('€', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w700)),
                                                const SizedBox(width: 4),
                                                Text(
                                                  _itemPrix(supp).toStringAsFixed(2),
                                                  style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600),
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(Icons.edit, size: 10, color: AppColors.accent),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onBack,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              ),
              child: Text(AppTranslations.get('back_to_dish'), style: GoogleFonts.nunito()),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
