import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';
import '../config/theme.dart';
import '../config/translations.dart';
import '../core/responsive.dart';
import '../models/order.dart';
import '../providers/connectivity_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/restaurant_provider.dart';
import '../services/auth_provider.dart';
import '../services/connectivity_service.dart';
import '../services/demo_mode_service.dart';
import '../services/dashboard_service.dart';
import '../services/mercure_service.dart';
import '../services/notification_service.dart';
import '../providers/permission_provider.dart';
import '../providers/personnel_provider.dart';
import 'bottom_left_toasts.dart';
import 'legal_acceptance_modal.dart';
import 'new_order_overlay.dart';
import '../shared/widgets/giveats_logo.dart';
import '../providers/legal_provider.dart';

class _NavItem {
  final IconData icon;
  final String labelKey;
  final String path;
  final bool hasBadge;
  final String? badgeKey;

  const _NavItem({
    required this.icon,
    required this.labelKey,
    required this.path,
    this.hasBadge = false,
    this.badgeKey,
  });

  String get label => AppTranslations.get(labelKey);
}

class _LanguageOption {
  final String code;
  final String label;
  final String flag;

  const _LanguageOption({
    required this.code,
    required this.label,
    required this.flag,
  });
}

const _languages = [
  _LanguageOption(code: 'FR', label: 'Français', flag: '🇫🇷'),
  _LanguageOption(code: 'EN', label: 'English', flag: '🇬🇧'),
  _LanguageOption(code: 'ES', label: 'Español', flag: '🇪🇸'),
  _LanguageOption(code: 'ZH', label: '中文', flag: '🇨🇳'),
  _LanguageOption(code: 'AR', label: 'العربية', flag: '🇸🇦'),
  _LanguageOption(code: 'PT', label: 'Português', flag: '🇧🇷'),
  _LanguageOption(code: 'DE', label: 'Deutsch', flag: '🇩🇪'),
  _LanguageOption(code: 'IT', label: 'Italiano', flag: '🇮🇹'),
];

class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _selectedIndex = 0;
  bool _sidebarOpen = false;
  bool _sidebarCollapsed = false;
  int _bottomNavIndex = 0;

  List<Order> _pendingNewOrders = [];
  List<ToastData> _bottomToasts = [];
  bool _isStandbyMode = false;
  Timer? _idleTimer;
  Timer? _feedbackTimer;
  StreamSubscription<MercureEvent>? _mercureSub;
  final NotificationService _notificationService = NotificationService();
  final DashboardService _dashboardService = DashboardService();
  int _toastIdCounter = 0;
  int _pendingFeedbackCount = 0;
  bool _notificationsInitialized = false;
  // ignore: unused_field
  final bool _legalChecked = false;
  bool _legalModalShowing = false;

  static const _navItems = [
    _NavItem(icon: Icons.bar_chart_rounded, labelKey: 'dashboard', path: '/dashboard'),
    _NavItem(icon: Icons.receipt_long_rounded, labelKey: 'orders', path: '/commandes', hasBadge: true, badgeKey: 'commandes'),
    _NavItem(icon: Icons.store_rounded, labelKey: 'restaurant', path: '/restaurant', badgeKey: 'restaurant'),
    _NavItem(icon: Icons.restaurant_menu_rounded, labelKey: 'menus', path: '/menus'),
    _NavItem(icon: Icons.grid_view_rounded, labelKey: 'floor_plan', path: '/plan-de-table'),
    _NavItem(icon: Icons.favorite_rounded, labelKey: 'food_program', path: '/aide-alimentaire'),
    _NavItem(icon: Icons.local_offer_rounded, labelKey: 'promotions', path: '/promotions'),
    _NavItem(icon: Icons.savings_rounded, labelKey: 'cagnotte', path: '/cagnotte'),
    _NavItem(icon: Icons.info_rounded, labelKey: 'mission', path: '/mission'),
    _NavItem(icon: Icons.people_rounded, labelKey: 'accounts', path: '/comptes'),
    _NavItem(icon: Icons.storage_rounded, labelKey: 'clients', path: '/clients'),
    _NavItem(icon: Icons.help_rounded, labelKey: 'help', path: '/aide'),
  ];

  StreamSubscription<NetworkStatus>? _connectivitySub;

  @override
  void initState() {
    super.initState();
    _initNotifications();
    _startMercureListening();
    _startFeedbackPolling();
    _resetIdleTimer();
    _loadPermissions();
    _setupConnectivity();
    _checkLegalAcceptance();
    _loadInitialFeedbackCount();
  }

  Future<void> _checkLegalAcceptance() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    await ref.read(legalProvider.notifier).checkLegalAcceptance();
  }

  void _loadInitialFeedbackCount() {
    ref.listenManual(restaurantProvider, (previous, next) {
      if (next.commentaires.isNotEmpty && mounted) {
        final count = next.commentaires.where((r) {
          final resp = (r['reponse'] ?? r['response'] ?? '').toString();
          return resp.isEmpty;
        }).length;
        if (count != _pendingFeedbackCount) {
          setState(() => _pendingFeedbackCount = count);
        }
      }
    }, fireImmediately: true);
  }

  void _setupConnectivity() {
    final connNotifier = ref.read(connectivityProvider.notifier);
    ref.read(ordersProvider.notifier).setRetryCallback(({
      required String actionId,
      required String label,
      required Future<bool> Function() action,
    }) {
      connNotifier.enqueueRetry(actionId: actionId, label: label, action: action);
    });

    final connService = ConnectivityService();
    _connectivitySub = connService.statusStream.listen((status) {
      if (status == NetworkStatus.online && mounted) {
        ref.read(ordersProvider.notifier).refreshOrders();
        final mercure = MercureService();
        if (!mercure.isConnected) {
          mercure.connect();
        }
      }
    });
  }

  Future<void> _loadPermissions() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState.status == AuthStatus.authenticated && authState.user != null) {
      final personnelState = ref.read(personnelProvider);
      List<Map<String, dynamic>> roles = personnelState.roles;
      if (roles.isEmpty) {
        await ref.read(personnelProvider.notifier).loadAll(forceRefresh: true);
        roles = ref.read(personnelProvider).roles;
      }
      ref.read(permissionProvider.notifier).loadFromRole(
        authState.user!.role,
        roles,
      );
    }
  }

  Future<void> _initNotifications() async {
    if (_notificationsInitialized) {
      debugPrint('[MainShell] Notifications already initialized');
      return;
    }
    
    try {
      await _notificationService.init();
      _notificationsInitialized = true;
      debugPrint('[MainShell] Notifications initialized and permissions requested');
    } catch (e) {
      debugPrint('[MainShell] Error initializing notifications: $e');
    }
  }

  void _startMercureListening() {
    final mercure = MercureService();
    mercure.connect();
    _mercureSub = mercure.events.listen((event) {
      if (event.type == NotificationType.newOrder) {
        setState(() {
          _pendingNewOrders = [..._pendingNewOrders, event.order];
        });
      } else if (event.type == NotificationType.cancelledOrder) {
        _addBottomToast(ToastData(
          id: 'cancel_${_toastIdCounter++}',
          type: 'cancellation',
          title: AppTranslations.get('order_cancelled'),
          subtitle: '${event.order.client} • #${event.order.numeroCommande}',
          actionLabel: AppTranslations.get('see_order'),
          data: {'orderId': event.order.id},
        ));
      }
    });
  }

  void _startFeedbackPolling() {
    _fetchRandomFeedback();
    _feedbackTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _fetchRandomFeedback();
    });
  }

  Future<void> _fetchRandomFeedback() async {
    try {
      final data = await _dashboardService.fetchRandomComment();
      if (data != null && mounted) {
        final clientName = data['client'] ?? data['clientName'] ?? data['auteur'] ?? 'Client';
        final note = data['note'] ?? data['rating'] ?? data['stars'];
        final noteStr = note != null ? '⭐ $note/5' : '';
        final subtitle = noteStr.isNotEmpty ? '$clientName • $noteStr' : clientName.toString();
        _addBottomToast(ToastData(
          id: 'feedback_${_toastIdCounter++}',
          type: 'feedback',
          title: AppTranslations.get('new_comment'),
          subtitle: subtitle,
          actionLabel: AppTranslations.get('respond'),
          data: data,
        ));
        setState(() => _pendingFeedbackCount++);
      }
    } catch (_) {}
  }

  void _addBottomToast(ToastData toast) {
    if (!mounted) return;
    setState(() {
      _bottomToasts = [..._bottomToasts, toast];
    });
    Timer(const Duration(seconds: 10), () {
      _dismissBottomToast(toast.id);
    });
  }

  void _dismissBottomToast(String id) {
    if (!mounted) return;
    setState(() {
      _bottomToasts = _bottomToasts.where((t) => t.id != id).toList();
    });
  }

  void _handleToastAction(ToastData toast) {
    _dismissBottomToast(toast.id);
    if (toast.type == 'cancellation') {
      context.go('/commandes');
    } else if (toast.type == 'feedback') {
      context.go('/restaurant');
    }
  }

  void _pruneAcceptedOrders() {
    final ordersState = ref.read(ordersProvider);
    final acceptedIds = ordersState.orders
        .where((o) {
          final etat = o.etat.toLowerCase();
          return !etat.contains('nouvelle');
        })
        .map((o) => o.id)
        .toSet();
    if (_pendingNewOrders.any((o) => acceptedIds.contains(o.id))) {
      setState(() {
        _pendingNewOrders = _pendingNewOrders
            .where((o) => !acceptedIds.contains(o.id))
            .toList();
      });
    }
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    if (_isStandbyMode) {
      setState(() => _isStandbyMode = false);
    }
    _idleTimer = Timer(const Duration(minutes: 2), () {
      if (mounted) setState(() => _isStandbyMode = true);
    });
  }

  @override
  void dispose() {
    _mercureSub?.cancel();
    _idleTimer?.cancel();
    _feedbackTimer?.cancel();
    _connectivitySub?.cancel();
    super.dispose();
  }

  void _onNavItemTapped(int index) {
    final items = _filteredNavItems;
    if (index >= items.length) return;
    setState(() {
      _selectedIndex = index;
      _sidebarOpen = false;
    });
    final item = items[index];
    context.go(item.path);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final location = GoRouterState.of(context).matchedLocation;
    final items = _filteredNavItems;
    for (int i = 0; i < items.length; i++) {
      if (location.startsWith(items[i].path)) {
        if (_selectedIndex != i) setState(() => _selectedIndex = i);
        break;
      }
    }
  }

  List<_NavItem> get _filteredNavItems {
    final permNotifier = ref.read(permissionProvider.notifier);
    final permState = ref.read(permissionProvider);
    if (!permState.isLoaded) return _navItems;
    return _navItems.where((item) => permNotifier.canAccessRoute(item.path)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    ref.listen(ordersProvider, (_, __) => _pruneAcceptedOrders());
    ref.watch(permissionProvider);

    final legalState = ref.watch(legalProvider);
    if (legalState.needsAcceptance && !_legalModalShowing) {
      _legalModalShowing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black54,
          builder: (_) => const LegalAcceptanceModal(),
        ).then((_) {
          if (mounted) {
            _legalModalShowing = false;
          }
        });
      });
    }

    final overlay = _pendingNewOrders.isNotEmpty
        ? NewOrderOverlay(
            pendingOrders: _pendingNewOrders,
            isStandbyMode: _isStandbyMode,
            onDismissAll: () {
              setState(() => _pendingNewOrders = []);
            },
            onViewOrder: (order) {
              setState(() {
                _pendingNewOrders = [];
                _isStandbyMode = false;
              });
              _resetIdleTimer();
              context.go('/commandes');
            },
          )
        : null;

    final connectivityState = ref.watch(connectivityProvider);

    if (isTablet) {
      return Listener(
        onPointerDown: (_) => _resetIdleTimer(),
        onPointerMove: (_) => _resetIdleTimer(),
        child: Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  if (connectivityState.isOffline)
                    _OfflineBanner(retryCount: connectivityState.retryQueueCount),
                  Expanded(
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeInOut,
                          width: _sidebarCollapsed ? 70 : 260,
                          child: _Sidebar(
                            selectedIndex: _selectedIndex,
                            onItemTapped: _onNavItemTapped,
                            navItems: _filteredNavItems,
                            isCollapsed: _sidebarCollapsed,
                            onToggleCollapse: () => setState(() => _sidebarCollapsed = !_sidebarCollapsed),
                            purpleBadges: {'restaurant': _pendingFeedbackCount},
                          ),
                        ),
                        Expanded(child: widget.child),
                      ],
                    ),
                  ),
                ],
              ),
              if (_bottomToasts.isNotEmpty)
                BottomLeftToasts(
                  toasts: _bottomToasts,
                  onDismiss: _dismissBottomToast,
                  onAction: _handleToastAction,
                ),
              if (overlay != null) overlay,
            ],
          ),
        ),
      );
    }

    return Listener(
      onPointerDown: (_) => _resetIdleTimer(),
      onPointerMove: (_) => _resetIdleTimer(),
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                if (connectivityState.isOffline)
                  _OfflineBanner(retryCount: connectivityState.retryQueueCount),
                Expanded(child: widget.child),
              ],
            ),
            if (_sidebarOpen) ...[
              GestureDetector(
                onTap: () => setState(() => _sidebarOpen = false),
                child: Container(color: Colors.black54),
              ),
              _Sidebar(
                selectedIndex: _selectedIndex,
                onItemTapped: _onNavItemTapped,
                navItems: _filteredNavItems,
                isOverlay: true,
                onClose: () => setState(() => _sidebarOpen = false),
                purpleBadges: {'restaurant': _pendingFeedbackCount},
              ),
            ],
            if (!_sidebarOpen)
              Positioned(
                top: MediaQuery.of(context).padding.top + (connectivityState.isOffline ? 44 : 0) + 8,
                left: 12,
                child: Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _sidebarOpen = true),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(Icons.menu_rounded, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ),
            if (_bottomToasts.isNotEmpty)
              BottomLeftToasts(
                toasts: _bottomToasts,
                onDismiss: _dismissBottomToast,
                onAction: _handleToastAction,
              ),
            if (overlay != null) overlay,
          ],
        ),
        bottomNavigationBar: _PhoneBottomNav(
          selectedIndex: _bottomNavIndex,
          onItemTapped: (index) {
            setState(() => _bottomNavIndex = index);
          },
          onOpenMore: () => setState(() => _sidebarOpen = true),
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerStatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final List<_NavItem> navItems;
  final bool isOverlay;
  final VoidCallback? onClose;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;
  final Map<String, int> purpleBadges;

  const _Sidebar({
    required this.selectedIndex,
    required this.onItemTapped,
    required this.navItems,
    this.isOverlay = false,
    this.onClose,
    this.isCollapsed = false,
    this.onToggleCollapse,
    this.purpleBadges = const {},
  });

  @override
  ConsumerState<_Sidebar> createState() => _SidebarState();
}

class _SidebarState extends ConsumerState<_Sidebar> {
  String _selectedLang = 'FR';
  bool _showLangPicker = false;
  final _langButtonKey = GlobalKey();

  _LanguageOption get _currentLang =>
      _languages.firstWhere((l) => l.code == _selectedLang);

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('selected_language');
    if (saved != null && mounted) {
      setState(() => _selectedLang = saved);
      AppTranslations.setLanguage(saved);
      ref.read(languageProvider.notifier).state = saved;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(height: 20),
              Text(
                AppTranslations.get('logout'),
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppTranslations.get('logout_confirm_message'),
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: Text(
                        AppTranslations.get('cancel'),
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ref.read(authProvider.notifier).logout();
                        context.go('/login');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        AppTranslations.get('logout'),
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleLangPicker() {
    setState(() => _showLangPicker = !_showLangPicker);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final ordersState = ref.watch(ordersProvider);
    final int pendingCount = ordersState.orders.where((o) {
      final etat = o.etat.toLowerCase();
      final ef = (o.etatFacture ?? '').toLowerCase();
      return etat.contains('nouvelle') && !ef.contains('annul');
    }).length;
    final collapsed = widget.isCollapsed;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (widget.isOverlay)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                    onPressed: widget.onClose,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(collapsed ? 6 : 14, widget.isOverlay ? 0 : 16, collapsed ? 6 : 14, 8),
              child: Row(
                children: [
                  if (!collapsed) ...[
                    const Expanded(
                      child: GiveatsLogo.sidebar(
                        variant: GiveatsLogoVariant.purpleBg,
                        iconSize: 32,
                      ),
                    ),
                  ] else ...[
                    const Expanded(
                      child: Center(
                        child: GiveatsLogo.iconOnly(
                          variant: GiveatsLogoVariant.purpleBg,
                          iconSize: 28,
                        ),
                      ),
                    ),
                  ],
                  if (widget.onToggleCollapse != null)
                    Material(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: widget.onToggleCollapse,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            collapsed ? Icons.menu_rounded : Icons.menu_open_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: collapsed ? 6 : 10, vertical: 8),
                itemCount: widget.navItems.length,
                itemBuilder: (context, index) {
                  final item = widget.navItems[index];
                  final isSelected = index == widget.selectedIndex;
                  final purpleCount = item.badgeKey != null ? (widget.purpleBadges[item.badgeKey] ?? 0) : 0;

                  if (collapsed) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Tooltip(
                        message: item.label,
                        preferBelow: false,
                        waitDuration: const Duration(milliseconds: 300),
                        child: Material(
                          color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => widget.onItemTapped(index),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      item.icon,
                                      color: isSelected ? Colors.white : Colors.white70,
                                      size: 22,
                                    ),
                                    if (item.hasBadge && pendingCount > 0)
                                      Positioned(
                                        right: -8,
                                        top: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: AppColors.accent,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '$pendingCount',
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    if (!item.hasBadge && purpleCount > 0)
                                      Positioned(
                                        right: -8,
                                        top: -6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: AppColors.error,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '$purpleCount',
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Material(
                      color: isSelected ? Colors.white.withValues(alpha: 0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => widget.onItemTapped(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              Icon(
                                item.icon,
                                color: isSelected ? Colors.white : Colors.white70,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.label,
                                        style: GoogleFonts.nunito(
                                          color: isSelected ? Colors.white : Colors.white70,
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (item.hasBadge && pendingCount > 0) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$pendingCount',
                                          style: GoogleFonts.nunito(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                    if (!item.hasBadge && purpleCount > 0) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.error,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$purpleCount',
                                          style: GoogleFonts.nunito(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            if (collapsed)
              _buildCollapsedFooter(context, user)
            else
              _buildFooter(context, user),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsedFooter(BuildContext context, dynamic user) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      child: Column(
        children: [
          if (user != null)
            Tooltip(
              message: user.fullName,
              child: Consumer(
                builder: (context, ref, _) {
                  final restState = ref.watch(restaurantProvider);
                  final logoUrl = restState.restaurant?.logoUrl ?? restState.restaurant?.photoUrl;
                  final restName = restState.restaurant?.nom ?? '';
                  final restInitials = restName.isNotEmpty
                      ? restName.trim().split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join()
                      : user.initials;
                  return CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary,
                    backgroundImage: logoUrl != null && logoUrl.isNotEmpty ? NetworkImage(logoUrl) : null,
                    child: (logoUrl == null || logoUrl.isEmpty)
                        ? Text(restInitials, style: GoogleFonts.nunito(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))
                        : null,
                  );
                },
              ),
            ),
          const SizedBox(height: 6),
          Tooltip(
            message: AppTranslations.get('logout'),
            child: InkWell(
              onTap: () => _showLogoutDialog(context),
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.logout_rounded, color: Colors.white60, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, dynamic user) {
    final String roleLabel = _formatRole(user?.role);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  InkWell(
                    key: _langButtonKey,
                    onTap: _toggleLangPicker,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.language_rounded, color: Colors.white60, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${_currentLang.flag} ${_currentLang.label}',
                            style: GoogleFonts.nunito(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('›', style: GoogleFonts.nunito(color: Colors.white38, fontSize: 14)),
                  ),
                  InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, color: Colors.white60, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            AppTranslations.get('localization'),
                            style: GoogleFonts.nunito(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_showLangPicker)
                Positioned(
                  bottom: 30,
                  left: 0,
                  child: GestureDetector(
                    onTap: () {},
                    behavior: HitTestBehavior.opaque,
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                      child: Container(
                        width: 200,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
                              child: Text(
                                AppTranslations.get('choose_language'),
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            ..._languages.map((lang) {
                              final isActive = _selectedLang == lang.code;
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedLang = lang.code;
                                    _showLangPicker = false;
                                  });
                                  AppTranslations.setLanguage(lang.code);
                                  ref.read(languageProvider.notifier).state = lang.code;
                                  SharedPreferences.getInstance().then((prefs) {
                                    prefs.setString('selected_language', lang.code);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  color: isActive ? AppColors.primary.withValues(alpha: 0.08) : null,
                                  child: Row(
                                    children: [
                                      Text(lang.flag, style: const TextStyle(fontSize: 16)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          lang.label,
                                          style: GoogleFonts.nunito(
                                            fontSize: 13,
                                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (isActive)
                                        const Icon(Icons.check_rounded, size: 16, color: AppColors.primary),
                                    ],
                                  ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 10),
          if (user != null) ...[
            Row(
              children: [
                Stack(
                  children: [
                    Consumer(
                      builder: (context, ref, _) {
                        final restState = ref.watch(restaurantProvider);
                        final logoUrl = restState.restaurant?.logoUrl ?? restState.restaurant?.photoUrl;
                        final restName = restState.restaurant?.nom ?? '';
                        final restInitials = restName.isNotEmpty
                            ? restName.trim().split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join()
                            : user.initials;
                        return CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary,
                          backgroundImage: logoUrl != null && logoUrl.isNotEmpty ? NetworkImage(logoUrl) : null,
                          child: (logoUrl == null || logoUrl.isEmpty)
                              ? Text(restInitials, style: GoogleFonts.nunito(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))
                              : null,
                        );
                      },
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.onlineGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryDark, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        roleLabel,
                        style: GoogleFonts.nunito(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                      Consumer(builder: (context, cRef, _) {
                        final connState = cRef.watch(connectivityProvider);
                        final isOnline = connState.isOnline;
                        return Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isOnline ? AppColors.onlineGreen : AppColors.error,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isOnline ? 'Online' : 'Offline',
                              style: GoogleFonts.nunito(
                                color: isOnline ? AppColors.onlineGreen : AppColors.error,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => _showLogoutDialog(context),
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.logout_rounded, color: Colors.white60, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          Consumer(builder: (context, dRef, _) {
            final isDemo = dRef.watch(demoModeProvider);
            if (!isDemo) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accent, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_circle_outline, size: 14, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text(
                      AppTranslations.get('demo_mode_badge'),
                      style: GoogleFonts.nunito(color: AppColors.accent, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            );
          }),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              GestureDetector(
                onTap: () => context.go('/mentions-legales'),
                child: Text(
                  AppTranslations.get('mentions_legales_link'),
                  style: GoogleFonts.nunito(color: Colors.white54, fontSize: 9, decoration: TextDecoration.underline, decorationColor: Colors.white54),
                ),
              ),
              Text('·', style: GoogleFonts.nunito(color: Colors.white38, fontSize: 9)),
              GestureDetector(
                onTap: () => context.go('/cgv'),
                child: Text(
                  AppTranslations.get('cgv_link'),
                  style: GoogleFonts.nunito(color: Colors.white54, fontSize: 9, decoration: TextDecoration.underline, decorationColor: Colors.white54),
                ),
              ),
              Text('·', style: GoogleFonts.nunito(color: Colors.white38, fontSize: 9)),
              GestureDetector(
                onTap: () => context.go('/privacy'),
                child: Text(
                  AppTranslations.get('privacy_link'),
                  style: GoogleFonts.nunito(color: Colors.white54, fontSize: 9, decoration: TextDecoration.underline, decorationColor: Colors.white54),
                ),
              ),
            ],
          ),
          Consumer(builder: (context, cRef, _) {
            final restState = cRef.watch(restaurantProvider);
            final rest = restState.restaurant;
            final locationParts = <String>[];
            if (rest?.ville != null && rest!.ville!.isNotEmpty) locationParts.add(rest.ville!);
            if (rest?.pays != null && rest!.pays!.isNotEmpty) locationParts.add(rest.pays!);
            if (locationParts.isEmpty && rest?.adresse != null && rest!.adresse!.isNotEmpty) {
              locationParts.add(rest.adresse!);
            }
            if (locationParts.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 10, color: Colors.white38),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        locationParts.join(', '),
                        style: GoogleFonts.nunito(color: Colors.white54, fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 2),
          Text(
            'Version ${Env.appVersion} • Powered by Giveats',
            style: GoogleFonts.nunito(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }

  String _formatRole(String? role) {
    if (role == null || role.isEmpty) return AppTranslations.get('client_name');
    final r = role.toLowerCase();
    if (r.contains('gerant') || r.contains('gérant') || r.contains('manager') || r.contains('admin') || r.contains('role_admin')) return AppTranslations.get('manager_role');
    if (r.contains('serveur') || r.contains('waiter')) return AppTranslations.get('waiter');
    if (r.contains('cuisinier') || r.contains('chef') || r.contains('cook')) return AppTranslations.get('cook');
    if (r.contains('caissier') || r.contains('cashier')) return 'Caissier';
    if (r.contains('livreur') || r.contains('driver')) return AppTranslations.get('driver_label');
    if (r.contains('employe') || r.contains('employé')) return 'Employé';
    final formatted = role.replaceAll('ROLE_', '').replaceAll('_', ' ').toLowerCase();
    return formatted[0].toUpperCase() + formatted.substring(1);
  }
}

class _PhoneBottomNav extends ConsumerWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;
  final VoidCallback onOpenMore;

  const _PhoneBottomNav({
    required this.selectedIndex,
    required this.onItemTapped,
    required this.onOpenMore,
  });

  static const _bottomItems = [
    _NavItem(icon: Icons.bar_chart_rounded, labelKey: 'dashboard', path: '/dashboard'),
    _NavItem(icon: Icons.receipt_long_rounded, labelKey: 'orders', path: '/commandes'),
    _NavItem(icon: Icons.restaurant_menu_rounded, labelKey: 'menus', path: '/menus'),
    _NavItem(icon: Icons.grid_view_rounded, labelKey: 'floor_plan', path: '/plan-de-table'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permNotifier = ref.read(permissionProvider.notifier);
    final permState = ref.watch(permissionProvider);
    final filtered = permState.isLoaded
        ? _bottomItems.where((item) => permNotifier.canAccessRoute(item.path)).toList()
        : _bottomItems.toList();

    final location = GoRouterState.of(context).matchedLocation;
    int activeIdx = -1;
    for (int i = 0; i < filtered.length; i++) {
      if (location.startsWith(filtered[i].path)) {
        activeIdx = i;
        break;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              ...List.generate(filtered.length, (index) {
                final item = filtered[index];
                final isActive = index == activeIdx;
                return Expanded(
                  child: InkWell(
                    onTap: () {
                      onItemTapped(index);
                      context.go(item.path);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 22,
                          color: isActive ? AppColors.primary : AppColors.textTertiary,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                            color: isActive ? AppColors.primary : AppColors.textTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 20,
                          height: 3,
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              Expanded(
                child: InkWell(
                  onTap: onOpenMore,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_rounded,
                        size: 22,
                        color: activeIdx == -1 ? AppColors.primary : AppColors.textTertiary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        AppTranslations.get('more'),
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: activeIdx == -1 ? FontWeight.w700 : FontWeight.w400,
                          color: activeIdx == -1 ? AppColors.primary : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 20,
                        height: 3,
                        decoration: BoxDecoration(
                          color: activeIdx == -1 ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends ConsumerWidget {
  final int retryCount;
  const _OfflineBanner({this.retryCount = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFE53935),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppTranslations.get('offline_banner'),
                      style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (retryCount > 0)
                      Text(
                        '$retryCount ${AppTranslations.get('retry_pending')}',
                        style: GoogleFonts.nunito(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              if (retryCount > 0)
                Material(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => ref.read(connectivityProvider.notifier).retryNow(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Text(
                        AppTranslations.get('retry_now'),
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
