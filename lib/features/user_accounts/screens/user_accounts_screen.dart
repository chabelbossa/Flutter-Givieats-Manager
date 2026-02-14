import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/theme.dart';
import '../../../providers/personnel_provider.dart';
import '../../../providers/permission_provider.dart';
import '../../../services/api_client.dart';
import '../../../services/user_service.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_cached_image.dart';
import '../../../config/translations.dart';

class _RoleInfo {
  final String key;
  final String label;
  final Color color;
  final Color bg;
  _RoleInfo({required this.key, required this.label, required this.color, required this.bg});
}

class _RoleDef {
  final String key;
  final String label;
  final Color color;
  final String description;
  final int members;
  _RoleDef({required this.key, required this.label, required this.color, required this.description, required this.members});
}

class _PermPage {
  final String key;
  final String label;
  final bool expandable;
  final List<_PermChild>? children;
  _PermPage({required this.key, required this.label, this.expandable = false, this.children});
}

class _PermChild {
  final String key;
  final String label;
  _PermChild({required this.key, required this.label});
}

class _Member {
  int id;
  String prenom;
  String nom;
  String identifiant;
  String role;
  String email;
  String telephone;
  bool online;
  String lastActive;
  String? photo;
  String password;
  bool visibleEquipe;
  bool isCurrentUser;

  _Member({
    required this.id,
    required this.prenom,
    required this.nom,
    required this.identifiant,
    required this.role,
    required this.email,
    required this.telephone,
    required this.online,
    required this.lastActive,
    this.photo,
    required this.password,
    this.visibleEquipe = true,
    this.isCurrentUser = false,
  });

  String get initials => '${prenom.isNotEmpty ? prenom[0].toUpperCase() : ''}${nom.isNotEmpty ? nom[0].toUpperCase() : ''}';
  String get fullName => '$prenom $nom';

  _Member copyWith({
    int? id, String? prenom, String? nom, String? identifiant, String? role,
    String? email, String? telephone, bool? online, String? lastActive,
    String? photo, String? password, bool? visibleEquipe, bool? isCurrentUser,
  }) {
    return _Member(
      id: id ?? this.id,
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      identifiant: identifiant ?? this.identifiant,
      role: role ?? this.role,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      online: online ?? this.online,
      lastActive: lastActive ?? this.lastActive,
      photo: photo ?? this.photo,
      password: password ?? this.password,
      visibleEquipe: visibleEquipe ?? this.visibleEquipe,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}

final List<_RoleInfo> _roles = [
  _RoleInfo(key: 'directeur', label: AppTranslations.get('director'), color: const Color(0xFFE53935), bg: const Color(0xFFFBE9E7)),
  _RoleInfo(key: 'gerant', label: AppTranslations.get('manager_role'), color: const Color(0xFFFF9800), bg: const Color(0xFFFFF3E0)),
  _RoleInfo(key: 'serveur', label: AppTranslations.get('waiter'), color: const Color(0xFF2196F3), bg: const Color(0xFFE3F2FD)),
  _RoleInfo(key: 'cuisinier', label: AppTranslations.get('cook'), color: const Color(0xFF4CAF50), bg: const Color(0xFFE8F5E9)),
  _RoleInfo(key: 'manager', label: AppTranslations.get('manager'), color: const Color(0xFF9C27B0), bg: const Color(0xFFF3E5F5)),
];

final List<_RoleDef> _roleDefinitions = [
  _RoleDef(key: 'directeur', label: AppTranslations.get('director'), color: const Color(0xFFE53935), description: AppTranslations.get('role_desc_director'), members: 1),
  _RoleDef(key: 'gerant', label: AppTranslations.get('manager_role'), color: const Color(0xFFFF9800), description: AppTranslations.get('role_desc_manager_role'), members: 1),
  _RoleDef(key: 'serveur', label: AppTranslations.get('waiter'), color: const Color(0xFF2196F3), description: AppTranslations.get('role_desc_waiter'), members: 1),
  _RoleDef(key: 'cuisinier', label: AppTranslations.get('cook'), color: const Color(0xFF4CAF50), description: AppTranslations.get('role_desc_cook'), members: 1),
  _RoleDef(key: 'manager', label: AppTranslations.get('manager'), color: const Color(0xFF9C27B0), description: AppTranslations.get('role_desc_manager'), members: 0),
];

final List<_PermPage> _permPages = [
  _PermPage(key: 'home', label: AppTranslations.get('home_dashboard')),
  _PermPage(key: 'commandes', label: AppTranslations.get('orders'), expandable: true, children: [
    _PermChild(key: 'reservations', label: AppTranslations.get('reservation_table')),
    _PermChild(key: 'click_collect', label: AppTranslations.get('click_collect')),
    _PermChild(key: 'livraison', label: AppTranslations.get('delivery')),
  ]),
  _PermPage(key: 'restaurant', label: AppTranslations.get('restaurant')),
  _PermPage(key: 'menus', label: AppTranslations.get('menus')),
  _PermPage(key: 'plan_table', label: AppTranslations.get('floor_plan')),
  _PermPage(key: 'aide_alimentaire', label: AppTranslations.get('food_program')),
  _PermPage(key: 'offres', label: AppTranslations.get('promotions')),
  _PermPage(key: 'cagnotte', label: AppTranslations.get('cagnotte')),
  _PermPage(key: 'mission', label: AppTranslations.get('mission')),
  _PermPage(key: 'comptes', label: AppTranslations.get('accounts')),
  _PermPage(key: 'donnees_clients', label: AppTranslations.get('clients')),
  _PermPage(key: 'aide_support', label: AppTranslations.get('help')),
];

List<String> get _accessLevels => [AppTranslations.get('full_access'), AppTranslations.get('read_only'), AppTranslations.get('no_access')];


_RoleInfo _getRoleInfo(String roleKey) {
  return _roles.firstWhere((r) => r.key == roleKey, orElse: () => _roles[0]);
}

String _generateId() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final rng = Random();
  return 'Resto-${List.generate(5, (_) => chars[rng.nextInt(chars.length)]).join()}';
}

int _passwordStrength(String pwd) {
  int score = 0;
  if (pwd.length >= 8) score++;
  if (pwd.contains(RegExp(r'[A-Z]'))) score++;
  if (pwd.contains(RegExp(r'[a-z]'))) score++;
  if (pwd.contains(RegExp(r'[0-9]'))) score++;
  if (pwd.contains(RegExp(r'[!@#\$%\^&\*\(\)_\+\-=\[\]\{\};:,.<>?/\\|`~]'))) score++;
  return score;
}

Color _strengthColor(int score) {
  switch (score) {
    case 0: return const Color(0xFFE0E0E0);
    case 1: return const Color(0xFFE53935);
    case 2: return const Color(0xFFFF9800);
    case 3: return const Color(0xFFFFC107);
    case 4: return const Color(0xFF4CAF50);
    case 5: return const Color(0xFF2E7D32);
    default: return const Color(0xFFE0E0E0);
  }
}

class UserAccountsScreen extends ConsumerStatefulWidget {
  const UserAccountsScreen({super.key});

  @override
  ConsumerState<UserAccountsScreen> createState() => _UserAccountsScreenState();
}

class _UserAccountsScreenState extends ConsumerState<UserAccountsScreen> {
  String _mainTab = 'comptes';
  String _subTab = 'equipe';
  String _view = 'list';
  String _searchQuery = '';
  String _roleFilter = '';
  bool _showRoleFilter = false;

  final List<_Member> _members = [];
  bool _isLoading = true;
  _Member? _editingMember;
  _RoleDef? _permConfigRole;
  String _permUserType = 'admin';
  final Map<String, bool> _expandedRows = {};
  late Map<String, String> _permissions;

  final _prenomCtrl = TextEditingController();
  final _nomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordConfirmCtrl = TextEditingController();
  String _newRole = '';
  bool _visibleEquipe = true;
  bool _showPassword = false;
  bool _showPasswordConfirm = false;

  bool _showEditCurrentPassword = false;
  final _editNewPasswordCtrl = TextEditingController();
  final _editNewPasswordConfirmCtrl = TextEditingController();
  bool _showEditNewPassword = false;
  bool _showEditNewPasswordConfirm = false;
  String _passwordChangeSuccess = '';
  String _passwordChangeError = '';

  _Member? _deletePopup;
  String _deleteWarning = '';

  String _autoId = _generateId();

  final ImagePicker _imagePicker = ImagePicker();
  String? _newUserPhotoPath;
  String? _editUserPhotoPath;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _permissions = {};
    for (final page in _permPages) {
      _permissions[page.key] = AppTranslations.get('full_access');
      if (page.children != null) {
        for (final child in page.children!) {
          _permissions[child.key] = AppTranslations.get('full_access');
        }
      }
    }
    Future.microtask(() => _loadMembers());
  }

  String? _currentUserId;

  Future<void> _loadMembers() async {
    var currentUser = ApiClient().currentUser;
    if (currentUser == null) {
      final fetched = await UserService().fetchCurrentUser();
      if (fetched != null) currentUser = fetched;
    }
    _currentUserId = currentUser?.id;

    await ref.read(personnelProvider.notifier).loadAll();
    final state = ref.read(personnelProvider);
    if (mounted) {
      setState(() {
        _members.clear();
        final currentEmail = currentUser?.email.toLowerCase() ?? '';
        for (final p in state.personnels) {
          final memberId = int.tryParse((p['id'] ?? p['@id'] ?? '0').toString().replaceAll(RegExp(r'.*/'), '')) ?? DateTime.now().millisecondsSinceEpoch;
          final memberEmail = (p['email'] ?? '').toString();
          final isCurrent = currentUser != null && (
            (currentUser.id != null && currentUser.id == memberId.toString()) ||
            (currentEmail.isNotEmpty && currentEmail == memberEmail.toLowerCase())
          );
          _members.add(_Member(
            id: memberId,
            prenom: (p['prenom'] ?? p['firstName'] ?? '').toString(),
            nom: (p['nom'] ?? p['lastName'] ?? '').toString(),
            identifiant: (p['identifiant'] ?? p['code'] ?? _generateId()).toString(),
            role: (p['role'] ?? p['poste'] ?? 'serveur').toString().toLowerCase(),
            email: memberEmail,
            telephone: (p['telephone'] ?? p['phone'] ?? '').toString(),
            online: p['online'] == true || p['actif'] == true || p['isActive'] == true,
            lastActive: (p['dernierAcces'] ?? p['lastActive'] ?? 'Inconnu').toString(),
            password: '',
            visibleEquipe: p['visibleEquipe'] != false,
            photo: p['photo']?.toString(),
            isCurrentUser: isCurrent,
          ));
        }
        if (currentUser != null && !_members.any((m) => m.isCurrentUser)) {
          final userId = int.tryParse(currentUser.id ?? '') ?? 0;
          _members.insert(0, _Member(
            id: userId,
            prenom: currentUser.prenom,
            nom: currentUser.nom,
            identifiant: _generateId(),
            role: currentUser.role.toLowerCase(),
            email: currentUser.email,
            telephone: currentUser.telephone ?? '',
            online: true,
            lastActive: AppTranslations.get('online'),
            password: '',
            visibleEquipe: true,
            photo: currentUser.photoUrl,
            isCurrentUser: true,
          ));
        }
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _prenomCtrl.dispose();
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _telephoneCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordConfirmCtrl.dispose();
    _editNewPasswordCtrl.dispose();
    _editNewPasswordConfirmCtrl.dispose();
    super.dispose();
  }

  List<_Member> get _filteredMembers {
    final q = _searchQuery.toLowerCase();
    final filtered = _members.where((m) {
      final matchSearch = q.isEmpty ||
          '${m.prenom} ${m.nom}'.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.identifiant.toLowerCase().contains(q);
      final matchRole = _roleFilter.isEmpty || m.role == _roleFilter;
      return matchSearch && matchRole;
    }).toList();
    filtered.sort((a, b) {
      if (a.isCurrentUser && !b.isCurrentUser) return -1;
      if (!a.isCurrentUser && b.isCurrentUser) return 1;
      return 0;
    });
    return filtered;
  }

  int get _activeCount => _members.where((m) => m.online).length;

  Future<void> _pickProfilePhoto({required bool isEdit}) async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      if (isEdit) {
        _editUserPhotoPath = picked.path;
      } else {
        _newUserPhotoPath = picked.path;
      }
    });
    if (isEdit && _editingMember != null) {
      setState(() => _isUploadingPhoto = true);
      final id = _editingMember!.id.toString();
      final url = await ref.read(personnelProvider.notifier).uploadPersonnelPhoto(id, picked.path);
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
          if (url != null && url.isNotEmpty) {
            _editingMember = _editingMember!.copyWith(photo: url);
            final idx = _members.indexWhere((m) => m.id == _editingMember!.id);
            if (idx != -1) _members[idx] = _members[idx].copyWith(photo: url);
            _editUserPhotoPath = null;
            AppFeedback.success(context, AppTranslations.get('photo_updated'));
          } else {
            AppFeedback.error(context, AppTranslations.get('photo_upload_error'));
          }
        });
      }
    }
  }

  Widget _buildPhotoAvatar({required bool isEdit, _Member? member}) {
    final localPath = isEdit ? _editUserPhotoPath : _newUserPhotoPath;
    final networkPhoto = member?.photo;
    final role = member != null ? _getRoleInfo(member.role) : null;
    final initials = member?.initials ?? '';

    Widget avatarContent;
    if (_isUploadingPhoto && isEdit) {
      avatarContent = const CircularProgressIndicator(strokeWidth: 2, color: Colors.white);
    } else if (localPath != null) {
      avatarContent = ClipOval(child: Image.file(File(localPath), width: 72, height: 72, fit: BoxFit.cover));
    } else if (networkPhoto != null && networkPhoto.isNotEmpty) {
      avatarContent = ClipOval(child: AppCachedImage(imageUrl: networkPhoto, width: 72, height: 72, borderRadius: 36));
    } else if (isEdit && role != null) {
      avatarContent = Text(initials, style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w700, color: role.color));
    } else {
      avatarContent = const Icon(Icons.person, size: 28, color: AppColors.primary);
    }

    return GestureDetector(
      onTap: () => _pickProfilePhoto(isEdit: isEdit),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: role?.bg ?? AppColors.primary.withValues(alpha: 0.1),
                child: avatarContent,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isEdit ? AppTranslations.get('edit_photo') : AppTranslations.get('add_photo'),
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  void _handleCreateUser() async {
    if (_prenomCtrl.text.isEmpty || _nomCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _telephoneCtrl.text.isEmpty || _passwordCtrl.text.isEmpty || _newRole.isEmpty) return;
    final data = {
      'prenom': _prenomCtrl.text,
      'nom': _nomCtrl.text,
      'email': _emailCtrl.text,
      'telephone': _telephoneCtrl.text,
      'password': _passwordCtrl.text,
      'role': _newRole,
      'identifiant': _autoId,
      'visibleEquipe': _visibleEquipe,
    };
    final success = await ref.read(personnelProvider.notifier).createPersonnel(data);
    if (success) {
      if (_newUserPhotoPath != null) {
        final state = ref.read(personnelProvider);
        final created = state.personnels.lastWhere(
          (p) => (p['email'] ?? '').toString() == _emailCtrl.text,
          orElse: () => <String, dynamic>{},
        );
        final createdId = (created['id'] ?? created['@id'] ?? '').toString().replaceAll(RegExp(r'.*/'), '');
        if (createdId.isNotEmpty) {
          await ref.read(personnelProvider.notifier).uploadPersonnelPhoto(createdId, _newUserPhotoPath!);
        }
      }
      await _loadMembers();
    } else {
      final member = _Member(
        id: DateTime.now().millisecondsSinceEpoch,
        prenom: _prenomCtrl.text,
        nom: _nomCtrl.text,
        identifiant: _autoId,
        role: _newRole,
        email: _emailCtrl.text,
        telephone: _telephoneCtrl.text,
        online: false,
        lastActive: AppTranslations.get('never_connected'),
        password: _passwordCtrl.text,
        visibleEquipe: _visibleEquipe,
      );
      _members.add(member);
    }
    setState(() {
      _prenomCtrl.clear();
      _nomCtrl.clear();
      _emailCtrl.clear();
      _telephoneCtrl.clear();
      _passwordCtrl.clear();
      _passwordConfirmCtrl.clear();
      _newRole = '';
      _visibleEquipe = true;
      _newUserPhotoPath = null;
      _autoId = _generateId();
      _view = 'list';
    });
  }

  void _handleRequestDelete(_Member member) {
    if (member.isCurrentUser) {
      AppFeedback.warning(context, AppTranslations.get('cannot_delete_self'));
      return;
    }
    final directeurCount = _members.where((m) => m.role == 'directeur').length;
    if (member.role == 'directeur' && directeurCount <= 1) {
      setState(() => _deleteWarning = AppTranslations.get('cannot_delete_last_director'));
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _deleteWarning = '');
      });
      return;
    }
    setState(() => _deletePopup = member);
  }

  void _handleConfirmDelete() async {
    if (_deletePopup != null) {
      final id = _deletePopup!.id.toString();
      await ref.read(personnelProvider.notifier).deletePersonnel(id);
      setState(() {
        _members.removeWhere((m) => m.id == _deletePopup!.id);
        if (_editingMember != null && _editingMember!.id == _deletePopup!.id) {
          _editingMember = null;
          _view = 'list';
        }
        _deletePopup = null;
      });
    }
  }

  void _handlePasswordChange() async {
    setState(() {
      _passwordChangeError = '';
      _passwordChangeSuccess = '';
    });
    if (_editNewPasswordCtrl.text.isEmpty) {
      setState(() => _passwordChangeError = AppTranslations.get('enter_new_password'));
      return;
    }
    if (_editNewPasswordCtrl.text != _editNewPasswordConfirmCtrl.text) {
      setState(() => _passwordChangeError = AppTranslations.get('passwords_dont_match'));
      return;
    }
    if (_editNewPasswordCtrl.text.length < 6) {
      setState(() => _passwordChangeError = AppTranslations.get('password_min_chars'));
      return;
    }
    final newPassword = _editNewPasswordCtrl.text;
    final memberId = _editingMember!.id.toString();
    bool success = false;
    if (_editingMember!.isCurrentUser) {
      final userService = UserService();
      final currentUser = ApiClient().currentUser;
      if (currentUser?.id != null) {
        success = await userService.changePassword(currentUser!.id!, newPassword);
      }
    } else {
      success = await ref.read(personnelProvider.notifier).updatePersonnel(memberId, {'password': newPassword});
    }
    if (mounted) {
      setState(() {
        if (success) {
          final idx = _members.indexWhere((m) => m.id == _editingMember!.id);
          if (idx != -1) {
            _members[idx] = _members[idx].copyWith(password: newPassword);
          }
          _editingMember = _editingMember!.copyWith(password: newPassword);
          _editNewPasswordCtrl.clear();
          _editNewPasswordConfirmCtrl.clear();
          _passwordChangeSuccess = AppTranslations.get('password_changed_success');
        } else {
          _passwordChangeError = AppTranslations.get('password_change_error');
        }
      });
      if (success) {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _passwordChangeSuccess = '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildMainTabs(),
                if (_mainTab == 'comptes' && _view == 'list') _buildSubNav(),
                Expanded(
                  child: _mainTab == 'comptes' ? _buildContent() : _buildSettingsPlaceholder(),
                ),
              ],
            ),
          ),
          if (_deletePopup != null) _buildDeletePopup(),
          if (_deleteWarning.isNotEmpty && _view == 'list') _buildDeleteWarningToast(),
        ],
      ),
    );
  }

  Widget _buildMainTabs() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _mainTabBtn('comptes', AppTranslations.get('user_accounts_title')),
            const SizedBox(width: 8),
            _mainTabBtn('parametres', AppTranslations.get('settings')),
          ],
        ),
      ),
    );
  }

  Widget _mainTabBtn(String key, String label) {
    final active = _mainTab == key;
    return GestureDetector(
      onTap: () => setState(() => _mainTab = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSubNav() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _subNavBtn('equipe', Icons.people_outline, AppTranslations.get('team')),
          const SizedBox(width: 12),
          _subNavBtn('permissions', Icons.shield_outlined, 'Permissions'),
        ],
      ),
    );
  }

  Widget _subNavBtn(String key, IconData icon, String label) {
    final active = _subTab == key;
    return GestureDetector(
      onTap: () => setState(() {
        _subTab = key;
        _permConfigRole = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: active ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? AppColors.primary : AppColors.textSecondary,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_view == 'create') return _buildCreateUser();
    if (_view == 'edit') return _buildEditUser();
    if (_subTab == 'equipe') return _buildTeamView();
    if (_subTab == 'permissions') {
      if (_permConfigRole != null) return _buildPermissionsConfig();
      return _buildRolesView();
    }
    return const SizedBox.shrink();
  }

  Widget _buildSettingsPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.settings, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('settings'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(AppTranslations.get('general_settings'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildTeamView() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_members.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 48, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(AppTranslations.get('no_member_in'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(AppTranslations.get('add_first_member'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => setState(() => _view = 'create'),
              icon: const Icon(Icons.add, size: 16),
              label: Text(AppTranslations.get('add_member'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              ),
            ),
          ],
        ),
      );
    }
    final filtered = _filteredMembers;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTranslations.get('team'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('${_members.length} ${AppTranslations.get('members_count')} • $_activeCount ${AppTranslations.get('active_count')}', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
              const SizedBox.shrink(),
            ],
          ),
          const SizedBox(height: 16),
          _buildFiltersRow(),
          const SizedBox(height: 16),
          _buildMembersGrid(filtered),
          const SizedBox(height: 20),
          _buildCtaRow(),
        ],
      ),
    );
  }

  Widget _buildFiltersRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.search, size: 18, color: AppColors.textTertiary),
                ),
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: AppTranslations.get('search_member'),
                      hintStyle: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _buildRoleFilterDropdown(),
      ],
    );
  }

  Widget _buildRoleFilterDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: () => setState(() => _showRoleFilter = !_showRoleFilter),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _roleFilter.isEmpty ? AppTranslations.get('all_roles') : _getRoleInfo(_roleFilter).label,
                  style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
        if (_showRoleFilter)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dropdownItem('', AppTranslations.get('all_roles'), null),
                ..._roles.map((r) => _dropdownItem(r.key, r.label, r.color)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dropdownItem(String key, String label, Color? dotColor) {
    return GestureDetector(
      onTap: () => setState(() {
        _roleFilter = key;
        _showRoleFilter = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
              const SizedBox(width: 8),
            ],
            Text(label, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersGrid(List<_Member> filtered) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 800 ? 3 : constraints.maxWidth > 500 ? 2 : 1;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: filtered.map((m) => SizedBox(
            width: (constraints.maxWidth - (crossAxisCount - 1) * 14) / crossAxisCount,
            child: _buildMemberCard(m),
          )).toList(),
        );
      },
    );
  }

  Widget _buildMemberCard(_Member member) {
    final role = _getRoleInfo(member.role);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: member.online ? const Color(0xFF4CAF50) : AppColors.textTertiary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [BoxShadow(color: (member.online ? const Color(0xFF4CAF50) : Colors.grey).withValues(alpha: 0.3), blurRadius: 4)],
              ),
            ),
          ),
          CircleAvatar(
            radius: 32,
            backgroundColor: role.bg,
            child: member.photo != null
                ? ClipOval(child: AppCachedImage(imageUrl: member.photo!, width: 64, height: 64, borderRadius: 32))
                : Text(member.initials, style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: role.color)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(member.fullName, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
              if (member.isCurrentUser) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(AppTranslations.get('you'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(member.identifiant, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: role.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(role.label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: role.color)),
          ),
          const SizedBox(height: 12),
          _infoRow(Icons.mail_outline, member.email),
          const SizedBox(height: 6),
          _infoRow(Icons.phone_outlined, member.telephone),
          const SizedBox(height: 6),
          _infoRow(Icons.access_time, member.lastActive),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _outlineBtn(Icons.edit_outlined, AppTranslations.get('edit_action'), AppColors.primary, () {
                  setState(() {
                    _editingMember = member.copyWith();
                    _view = 'edit';
                    _editUserPhotoPath = null;
                    _showEditCurrentPassword = false;
                    _editNewPasswordCtrl.clear();
                    _editNewPasswordConfirmCtrl.clear();
                    _passwordChangeSuccess = '';
                    _passwordChangeError = '';
                  });
                }),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _outlineBtn(Icons.mail_outline, 'Email', AppColors.accent, () {}),
              ),
              if (!member.isCurrentUser) ...[
                const SizedBox(width: 6),
                SizedBox(
                  width: 36,
                  height: 36,
                  child: GestureDetector(
                    onTap: () => _handleRequestDelete(member),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                      ),
                      child: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _outlineBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildCtaRow() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => setState(() {
              _view = 'create';
              _autoId = _generateId();
              _prenomCtrl.clear();
              _nomCtrl.clear();
              _emailCtrl.clear();
              _telephoneCtrl.clear();
              _passwordCtrl.clear();
              _passwordConfirmCtrl.clear();
              _newRole = '';
              _visibleEquipe = true;
              _showPassword = false;
              _showPasswordConfirm = false;
            }),
            icon: const Icon(Icons.add, size: 18),
            label: Text(AppTranslations.get('add_member'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => setState(() => _subTab = 'permissions'),
            icon: const Icon(Icons.shield_outlined, size: 18),
            label: Text(AppTranslations.get('manage_roles'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRolesView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('roles_statuses'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(AppTranslations.get('roles_description'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 700 ? 3 : constraints.maxWidth > 400 ? 2 : 1;
              final items = <Widget>[
                ..._roleDefinitions.map((role) => _buildRoleCard(_RoleDef(
                  key: role.key,
                  label: role.label,
                  color: role.color,
                  description: role.description,
                  members: _members.where((m) => m.role == role.key).length,
                ))),
                _buildAddRoleCard(),
              ];
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: items.map((item) => SizedBox(
                  width: (constraints.maxWidth - (crossAxisCount - 1) * 14) / crossAxisCount,
                  child: item,
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(_RoleDef role) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: role.color, shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Text(role.label, style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 10),
          Text(role.description, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.people_outline, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text('${role.members} ${AppTranslations.get('members_count')}', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openPermConfig(role),
              icon: const Icon(Icons.settings, size: 14),
              label: Text(AppTranslations.get('configure_permissions'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: role.color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddRoleCard() {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, size: 28, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 12),
            Text(AppTranslations.get('new_role'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Text(AppTranslations.get('create_custom_role'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsConfig() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _permConfigRole = null),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.chevron_left, size: 18, color: AppColors.primary),
                Text(AppTranslations.get('back_to_roles'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('${AppTranslations.get('permissions')} ${_permConfigRole!.label}', style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('${AppTranslations.get('configure_access_rights')} ${_permConfigRole!.label}.', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          _buildPermToggleRow(),
          const SizedBox(height: 16),
          _buildPermTable(),
          const SizedBox(height: 20),
          _buildPermImpact(),
          const SizedBox(height: 20),
          _buildPermActions(),
        ],
      ),
    );
  }

  Widget _buildPermToggleRow() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(child: _permToggleBtn('admin', AppTranslations.get('main_admin'))),
          const SizedBox(width: 4),
          Expanded(child: _permToggleBtn('users', 'Utilisateurs')),
        ],
      ),
    );
  }

  Widget _permToggleBtn(String key, String label) {
    final active = _permUserType == key;
    return GestureDetector(
      onTap: () => setState(() => _permUserType = key),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: active ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4)] : null,
        ),
        child: Center(
          child: Text(label, style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.textPrimary : AppColors.textSecondary,
          )),
        ),
      ),
    );
  }

  Widget _buildPermTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(child: Text(AppTranslations.get('menu_page'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
                Text(AppTranslations.get('access_level'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              ],
            ),
          ),
          ..._permPages.expand((page) {
            final rows = <Widget>[_buildPermRow(page.key, page.label, page.expandable)];
            if (page.expandable && _expandedRows[page.key] == true && page.children != null) {
              for (final child in page.children!) {
                rows.add(_buildPermChildRow(child.key, child.label));
              }
            }
            return rows;
          }),
        ],
      ),
    );
  }

  Widget _buildPermRow(String key, String label, bool expandable) {
    final level = _permissions[key] ?? AppTranslations.get('full_access');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (expandable)
            GestureDetector(
              onTap: () => setState(() => _expandedRows[key] = !(_expandedRows[key] ?? false)),
              child: Icon(
                _expandedRows[key] == true ? Icons.keyboard_arrow_down : Icons.chevron_right,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          if (expandable) const SizedBox(width: 4),
          Expanded(child: Text(label, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
          _buildAccessDropdown(key, level),
        ],
      ),
    );
  }

  Widget _buildPermChildRow(String key, String label) {
    final level = _permissions[key] ?? AppTranslations.get('full_access');
    return Container(
      padding: const EdgeInsets.only(left: 44, right: 16, top: 10, bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.5),
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary))),
          _buildAccessDropdown(key, level),
        ],
      ),
    );
  }

  Widget _buildAccessDropdown(String key, String level) {
    Color bgColor;
    Color textColor;
    if (level == AppTranslations.get('full_access')) {
      bgColor = const Color(0xFFE8F5E9);
      textColor = const Color(0xFF4CAF50);
    } else if (level == AppTranslations.get('read_only')) {
      bgColor = const Color(0xFFFFF3E0);
      textColor = const Color(0xFFFF9800);
    } else {
      bgColor = const Color(0xFFFFEBEE);
      textColor = const Color(0xFFE53935);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: level,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down, size: 16, color: textColor),
          style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
          dropdownColor: Colors.white,
          items: _accessLevels.map((l) => DropdownMenuItem(value: l, child: Text(l))).toList(),
          onChanged: (v) {
            if (v != null) setState(() => _permissions[key] = v);
          },
        ),
      ),
    );
  }

  Widget _buildPermImpact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('impact_preview'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
              children: [
                TextSpan(text: '${AppTranslations.get('menu_preview_for_role')} '),
                TextSpan(text: _permConfigRole!.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                const TextSpan(text: ' :'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...(_permPages.where((p) => p.children == null).toList() + _permPages.where((p) => p.children != null).toList()).map((page) {
            final level = _permissions[page.key] ?? AppTranslations.get('full_access');
            final isNone = level == AppTranslations.get('no_access');
            final isReadOnly = level == AppTranslations.get('read_only');
            IconData icon;
            Color iconColor;
            Color badgeBg;
            Color badgeText;
            if (isNone) {
              icon = Icons.close;
              iconColor = const Color(0xFFE53935);
              badgeBg = const Color(0xFFFFEBEE);
              badgeText = const Color(0xFFE53935);
            } else if (isReadOnly) {
              icon = Icons.lock_outline;
              iconColor = const Color(0xFFFF9800);
              badgeBg = const Color(0xFFFFF3E0);
              badgeText = const Color(0xFFFF9800);
            } else {
              icon = Icons.check;
              iconColor = const Color(0xFF4CAF50);
              badgeBg = const Color(0xFFE8F5E9);
              badgeText = const Color(0xFF4CAF50);
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: iconColor),
                  const SizedBox(width: 10),
                  Expanded(child: Text(page.label, style: GoogleFonts.nunito(fontSize: 13, color: isNone ? AppColors.textTertiary : AppColors.textPrimary, decoration: isNone ? TextDecoration.lineThrough : null))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                    child: Text(level, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: badgeText)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openPermConfig(_RoleDef role) {
    final personnelState = ref.read(personnelProvider);
    final matchingRole = personnelState.roles.where((r) {
      final roleName = (r['nom'] ?? r['name'] ?? '').toString().toLowerCase();
      return roleName == role.key.toLowerCase();
    }).toList();

    _permissions = {};
    for (final page in _permPages) {
      _permissions[page.key] = AppTranslations.get('full_access');
      if (page.children != null) {
        for (final child in page.children!) {
          _permissions[child.key] = AppTranslations.get('full_access');
        }
      }
    }

    if (matchingRole.isNotEmpty) {
      final apiPerms = matchingRole.first['permissions'];
      if (apiPerms is List) {
        final decoded = PermissionNotifier.decodePermissions(apiPerms);
        for (final entry in decoded.entries) {
          _permissions[entry.key] = accessLevelToString(entry.value);
        }
      }
    } else {
      final defaults = PermissionNotifier.getDefaultsForRole(role.key);
      for (final entry in defaults.entries) {
        _permissions[entry.key] = accessLevelToString(entry.value);
      }
    }

    setState(() => _permConfigRole = role);
  }

  bool _isSavingPermissions = false;

  Future<void> _handleSavePermissions() async {
    if (_permConfigRole == null) return;
    setState(() => _isSavingPermissions = true);

    final permMap = <String, AccessLevel>{};
    for (final entry in _permissions.entries) {
      permMap[entry.key] = _parseLocalAccessLevel(entry.value);
    }

    final encodedPerms = PermissionNotifier.encodePermissions(permMap);

    final personnelState = ref.read(personnelProvider);
    final matchingRole = personnelState.roles.where((r) {
      final roleName = (r['nom'] ?? r['name'] ?? '').toString().toLowerCase();
      return roleName == _permConfigRole!.key.toLowerCase();
    }).toList();

    bool success = false;
    if (matchingRole.isNotEmpty) {
      final roleId = (matchingRole.first['id'] ?? matchingRole.first['@id'] ?? '').toString().replaceAll(RegExp(r'.*/'), '');
      if (roleId.isNotEmpty) {
        success = await ref.read(personnelProvider.notifier).updateRole(roleId, {'permissions': encodedPerms});
      }
    }

    if (!success) {
      success = await ref.read(personnelProvider.notifier).createRole({
        'nom': _permConfigRole!.key,
        'description': _permConfigRole!.description,
        'permissions': encodedPerms,
      }).then((v) => v);
    }

    final currentUser = ApiClient().currentUser;
    if (currentUser != null && currentUser.role.toLowerCase() == _permConfigRole!.key.toLowerCase()) {
      ref.read(permissionProvider.notifier).updatePermissionsForRole(
        _permConfigRole!.key,
        permMap,
      );
    }

    if (mounted) {
      setState(() => _isSavingPermissions = false);
      if (success) {
        AppFeedback.success(context, 'Permissions enregistrées avec succès');
      } else {
        AppFeedback.success(context, 'Permissions mises à jour localement');
      }
      setState(() => _permConfigRole = null);
    }
  }

  AccessLevel _parseLocalAccessLevel(String value) {
    if (value.contains('Aucun')) return AccessLevel.none;
    if (value.contains('Lecture')) return AccessLevel.readOnly;
    return AccessLevel.full;
  }

  Widget _buildPermActions() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isSavingPermissions ? null : _handleSavePermissions,
            icon: _isSavingPermissions
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check, size: 16),
            label: Text(
              _isSavingPermissions ? AppTranslations.get('saving') : AppTranslations.get('save_permissions'),
              style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: () => setState(() => _permConfigRole = null),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildCreateUser() {
    final pwdStrength = _passwordStrength(_passwordCtrl.text);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _view = 'list'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.chevron_left, size: 18, color: AppColors.primary),
                Text(AppTranslations.get('back'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(AppTranslations.get('new_user'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(AppTranslations.get('create_new_user_subtitle'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          Center(child: _buildPhotoAvatar(isEdit: false)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _formField('Prénom', _prenomCtrl, required: true, placeholder: 'Prénom')),
                    const SizedBox(width: 12),
                    Expanded(child: _formField('Nom', _nomCtrl, required: true, placeholder: 'Nom')),
                  ],
                ),
                const SizedBox(height: 16),
                _formField(AppTranslations.get('email_address'), _emailCtrl, required: true, placeholder: AppTranslations.get('email_placeholder'), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),
                _formField('Téléphone mobile', _telephoneCtrl, required: true, placeholder: AppTranslations.get('phone_placeholder'), keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _passwordField(AppTranslations.get('password'), _passwordCtrl, _showPassword, (v) => setState(() => _showPassword = v), required: true, placeholder: AppTranslations.get('password'))),
                    const SizedBox(width: 12),
                    Expanded(child: _passwordField(AppTranslations.get('confirmation'), _passwordConfirmCtrl, _showPasswordConfirm, (v) => setState(() => _showPasswordConfirm = v), required: true, placeholder: AppTranslations.get('confirm_password_label'))),
                  ],
                ),
                if (_passwordCtrl.text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (i) => Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                        decoration: BoxDecoration(
                          color: i < pwdStrength ? _strengthColor(pwdStrength) : const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    )),
                  ),
                ],
                const SizedBox(height: 16),
                _readonlyField(AppTranslations.get('identifier'), _autoId),
                const SizedBox(height: 16),
                _roleDropdown(_newRole, (v) => setState(() => _newRole = v ?? '')),
                const SizedBox(height: 16),
                _buildToggleField(),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _handleCreateUser,
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(AppTranslations.get('create_user'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => setState(() => _view = 'list'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleField() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => setState(() => _visibleEquipe = !_visibleEquipe),
          child: Container(
            width: 44,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _visibleEquipe ? AppColors.primary : AppColors.textTertiary,
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: _visibleEquipe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppTranslations.get('visible_team_page'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              Text(AppTranslations.get('visible_in_team'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditUser() {
    if (_editingMember == null) return const SizedBox.shrink();
    final member = _editingMember!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() { _view = 'list'; _editingMember = null; }),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.chevron_left, size: 18, color: AppColors.primary),
                Text(AppTranslations.get('back'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(member.isCurrentUser ? AppTranslations.get('my_profile') : AppTranslations.get('edit_user'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(child: Text('${member.prenom} ${member.nom} — ${member.identifiant}', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary))),
              if (member.isCurrentUser) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(AppTranslations.get('you'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Center(child: _buildPhotoAvatar(isEdit: true, member: member)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _editField('Prénom', member.prenom, (v) => setState(() => _editingMember = member.copyWith(prenom: v)), required: true)),
                    const SizedBox(width: 12),
                    Expanded(child: _editField('Nom', member.nom, (v) => setState(() => _editingMember = member.copyWith(nom: v)), required: true)),
                  ],
                ),
                const SizedBox(height: 16),
                _editField(AppTranslations.get('email_address'), member.email, (v) => setState(() => _editingMember = member.copyWith(email: v)), required: true),
                const SizedBox(height: 16),
                _editField('Téléphone mobile', member.telephone, (v) => setState(() => _editingMember = member.copyWith(telephone: v)), required: true),
                const SizedBox(height: 16),
                _readonlyField(AppTranslations.get('identifier'), member.identifiant),
                const SizedBox(height: 16),
                _editRoleDropdown(member.role, (v) => setState(() => _editingMember = member.copyWith(role: v ?? member.role))),
                const SizedBox(height: 24),
                Text(AppTranslations.get('password'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                _editPasswordField(AppTranslations.get('current_password'), member.password, _showEditCurrentPassword, (v) => setState(() => _showEditCurrentPassword = v), readOnly: true),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _passwordField(AppTranslations.get('new_password'), _editNewPasswordCtrl, _showEditNewPassword, (v) => setState(() => _showEditNewPassword = v), placeholder: AppTranslations.get('new_password'))),
                    const SizedBox(width: 12),
                    Expanded(child: _passwordField(AppTranslations.get('confirmation'), _editNewPasswordConfirmCtrl, _showEditNewPasswordConfirm, (v) => setState(() => _showEditNewPasswordConfirm = v), placeholder: AppTranslations.get('confirm_password_label'))),
                  ],
                ),
                if (_passwordChangeError.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_passwordChangeError, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.error)),
                ],
                if (_passwordChangeSuccess.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(_passwordChangeSuccess, style: GoogleFonts.nunito(fontSize: 13, color: const Color(0xFF4CAF50))),
                ],
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handlePasswordChange,
                  icon: const Icon(Icons.lock_outline, size: 16),
                  label: Text(AppTranslations.get('change_password'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final personnelId = member.id.toString();
                    final data = {
                      'prenom': member.prenom,
                      'nom': member.nom,
                      'email': member.email,
                      'telephone': member.telephone,
                    };
                    if (member.isCurrentUser && _currentUserId != null) {
                      final userData = {...data};
                      await UserService().updateUser(_currentUserId!, userData);
                    }
                    final personnelData = {...data, 'role': member.role, 'visibleEquipe': member.visibleEquipe};
                    await ref.read(personnelProvider.notifier).updatePersonnel(personnelId, personnelData);
                    if (mounted) {
                      AppFeedback.success(context, 'Profil mis à jour avec succès');
                      setState(() {
                        final idx = _members.indexWhere((m) => m.id == member.id);
                        if (idx != -1) _members[idx] = member;
                        _editingMember = null;
                        _view = 'list';
                      });
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(AppTranslations.get('save'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              if (!member.isCurrentUser) ...[
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => _handleRequestDelete(member),
                  icon: const Icon(Icons.delete_outline, size: 14),
                  label: Text(AppTranslations.get('delete'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => setState(() { _view = 'list'; _editingMember = null; }),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (_deleteWarning.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_deleteWarning, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.error)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _formField(String label, TextEditingController ctrl, {bool required = false, String? placeholder, TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            children: [
              TextSpan(text: label),
              if (required) const TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.nunito(fontSize: 14),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _editField(String label, String value, ValueChanged<String> onChanged, {bool required = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            children: [
              TextSpan(text: label),
              if (required) const TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: value,
          onChanged: onChanged,
          style: GoogleFonts.nunito(fontSize: 14),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _readonlyField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(value, style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary)),
        ),
      ],
    );
  }

  Widget _passwordField(String label, TextEditingController ctrl, bool show, ValueChanged<bool> onToggle, {bool required = false, String? placeholder}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            children: [
              TextSpan(text: label),
              if (required) const TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: !show,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.nunito(fontSize: 14),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: IconButton(
              icon: Icon(show ? Icons.visibility_off : Icons.visibility, size: 18, color: AppColors.textTertiary),
              onPressed: () => onToggle(!show),
            ),
          ),
        ),
      ],
    );
  }

  Widget _editPasswordField(String label, String value, bool show, ValueChanged<bool> onToggle, {bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: TextEditingController(text: value),
          obscureText: !show,
          readOnly: readOnly,
          style: GoogleFonts.nunito(fontSize: 14),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            filled: true,
            fillColor: readOnly ? AppColors.background : Colors.white,
            suffixIcon: IconButton(
              icon: Icon(show ? Icons.visibility_off : Icons.visibility, size: 18, color: AppColors.textTertiary),
              onPressed: () => onToggle(!show),
            ),
          ),
        ),
      ],
    );
  }

  Widget _roleDropdown(String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            children: const [
              TextSpan(text: 'Rôle'),
              TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value.isEmpty ? null : value,
          hint: Text(AppTranslations.get('select_role'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary)),
          style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: _roles.map((r) => DropdownMenuItem(value: r.key, child: Text(r.label))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _editRoleDropdown(String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            children: const [
              TextSpan(text: 'Rôle'),
              TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: _roles.map((r) => DropdownMenuItem(value: r.key, child: Text(r.label))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDeletePopup() {
    return GestureDetector(
      onTap: () => setState(() => _deletePopup = null),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: AppColors.errorLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete_outline, size: 28, color: AppColors.error),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppTranslations.get('delete_account_confirm'),
                    style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_deletePopup!.prenom} ${_deletePopup!.nom} — ${_deletePopup!.identifiant}',
                    style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppTranslations.get('delete_account_warning'),
                    style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleConfirmDelete,
                      icon: const Icon(Icons.delete_outline, size: 14),
                      label: Text(AppTranslations.get('delete_permanently'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => setState(() => _deletePopup = null),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteWarningToast() {
    return Positioned(
      bottom: 24,
      left: 24,
      right: 24,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Text(_deleteWarning, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white), textAlign: TextAlign.center),
      ),
    );
  }
}
