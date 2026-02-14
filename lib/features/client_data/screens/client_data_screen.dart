import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../providers/client_provider.dart';
import '../../../config/translations.dart';
import '../../../models/client.dart';
import '../../../core/excel_export_helper.dart';
import '../../../widgets/app_feedback.dart';

const _tagStyles = {
  'VIP 1': {'color': Color(0xFFe65100), 'bg': Color(0xFFfff3e0)},
  'VIP 2': {'color': Color(0xFFe65100), 'bg': Color(0xFFfff3e0)},
  'Habitué': {'color': Color(0xFF616161), 'bg': Color(0xFFF5F5F5)},
  'Nouveau': {'color': Color(0xFF2e7d32), 'bg': Color(0xFFe8f5e9)},
  'Occasionnel': {'color': Color(0xFFf9a825), 'bg': Color(0xFFfffde7)},
  'Sans Gluten': {'color': Color(0xFFc62828), 'bg': Color(0xFFffebee)},
  'Végétarien': {'color': Color(0xFF2e7d32), 'bg': Color(0xFFe8f5e9)},
};

const _avatarColors = [
  Color(0xFF700CBF),
  Color(0xFFFF9239),
  Color(0xFF2196f3),
  Color(0xFF4caf50),
  Color(0xFFe53935),
  Color(0xFF00bcd4),
  Color(0xFF9c27b0),
];

const _statutStyles = {
  'En cours de préparation': {'color': Color(0xFFe65100), 'bg': Color(0xFFfff3e0)},
  'À venir': {'color': Color(0xFF700CBF), 'bg': Color(0xFFf3e5f5)},
  'Passée': {'color': Color(0xFF2e7d32), 'bg': Color(0xFFe8f5e9)},
};

const _exportPeriods = [
  'Ce mois-ci',
  "Aujourd'hui",
  'Cette semaine',
  'Cette année',
  'Tranche de date personnalisée',
];


class ClientDataScreen extends ConsumerStatefulWidget {
  const ClientDataScreen({super.key});

  @override
  ConsumerState<ClientDataScreen> createState() => _ClientDataScreenState();
}

class _ClientDataScreenState extends ConsumerState<ClientDataScreen> {
  final _searchCtrl = TextEditingController();
  String _view = 'list';
  Map<String, dynamic>? _selectedClient;
  int _selectedClientIndex = 0;
  bool _showExport = false;
  bool _isExporting = false;
  final Map<String, bool> _exportFilters = {'abonnes': false, 'vip': false, 'tous': true};
  String _exportPeriod = 'Ce mois-ci';
  bool _showPeriodDropdown = false;
  bool _editingNotes = false;
  String _notesValue = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(clientProvider.notifier).loadClients());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _clients {
    final clientState = ref.read(clientProvider);
    return clientState.clients;
  }

  List<Map<String, dynamic>> get _filteredClients {
    final query = _searchCtrl.text.toLowerCase().trim();
    if (query.isEmpty) return _clients;
    return _clients.where((c) {
      final fullName = '${c['prenom'] ?? ''} ${c['nom'] ?? c['name'] ?? ''}'.toLowerCase();
      final email = (c['email'] ?? '').toString().toLowerCase();
      final tel = (c['telephone'] ?? c['phone'] ?? '').toString();
      final id = (c['id'] ?? '').toString().toLowerCase();
      return fullName.contains(query) || email.contains(query) || tel.contains(query) || id.contains(query);
    }).toList();
  }

  Color _getAvatarColor(int index) => _avatarColors[index % _avatarColors.length];

  String _getInitials(String prenom, String nom) {
    final p = prenom.isNotEmpty ? prenom[0] : '';
    final n = nom.isNotEmpty ? nom[0] : '';
    return '$p$n'.toUpperCase();
  }

  String _formatDepense(num value) {
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }

  void _handleViewClient(Map<String, dynamic> client, int index) {
    setState(() {
      _selectedClient = client;
      _selectedClientIndex = index;
      _notesValue = (client['notes'] ?? '').toString();
      _editingNotes = false;
      _view = 'profile';
    });
  }

  void _handleBackToList() {
    setState(() {
      _view = 'list';
      _selectedClient = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clientState = ref.watch(clientProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            if (clientState.isLoading && _clients.isEmpty)
              const Center(child: CircularProgressIndicator(color: AppColors.primary))
            else
              _view == 'list' ? _buildClientList() : _buildClientProfile(),
            if (_showExport) _buildExportModal(),
          ],
        ),
      ),
    );
  }

  Widget _buildClientList() {
    final clients = _filteredClients;

    if (clients.isEmpty && _searchCtrl.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 48, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(AppTranslations.get('no_client'), style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(AppTranslations.get('clients_appear_first_order'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTranslations.get('client_files'), style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text(AppTranslations.get('manage_client_db'), style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => _showExport = true),
                icon: const Icon(Icons.download, size: 16),
                label: Text(AppTranslations.get('export'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 16),
                label: Text(AppTranslations.get('new_client'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: AppTranslations.get('search_client'),
                      hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 14),
                      prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textTertiary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.keyboard_arrow_down, size: 14),
                label: Text(AppTranslations.get('advanced_filters'), style: GoogleFonts.nunito(fontSize: 13)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() {});
                },
                child: Text(AppTranslations.get('reset'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildTableHeader(),
                const Divider(height: 1, color: AppColors.border),
                if (clients.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(child: Text(AppTranslations.get('no_client_found'), style: GoogleFonts.nunito(color: AppColors.textTertiary, fontSize: 14))),
                  )
                else
                  ...clients.asMap().entries.map((entry) => _buildTableRow(entry.value, entry.key)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
      ),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text('#', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
          Expanded(flex: 3, child: Text('CLIENT', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
          Expanded(flex: 3, child: Text('CONTACT', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
          Expanded(flex: 2, child: Text('TAGS', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
          Expanded(flex: 2, child: Text('STATS', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
          const SizedBox(width: 80, child: Text('')),
        ],
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> client, int index) {
    final prenom = (client['prenom'] ?? client['firstName'] ?? '').toString();
    final nom = (client['nom'] ?? client['name'] ?? '').toString();
    final email = (client['email'] ?? '').toString();
    final telephone = (client['telephone'] ?? client['phone'] ?? '').toString();
    final tags = (client['tags'] as List?)?.cast<String>() ?? [];
    final depense = (client['depense'] ?? client['totalDepenses'] ?? client['totalSpent'] ?? 0).toDouble();
    final visites = client['visites'] ?? client['nbCommandes'] ?? client['ordersCount'] ?? 0;
    final clientId = (client['id'] ?? '').toString();

    return InkWell(
      onTap: () => _handleViewClient(client, index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '${index + 1}'.padLeft(2, '0'),
                style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
              ),
            ),
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: _getAvatarColor(index),
                    child: Text(
                      _getInitials(prenom, nom),
                      style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$prenom $nom', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                        Text('ID: $clientId', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(email, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                  Text(telephone, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: tags.map((tag) => _buildTag(tag)).toList(),
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('DÉPENSÉ ', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary, fontWeight: FontWeight.w600)),
                      Text('${_formatDepense(depense)}€', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text('VISITES ', style: GoogleFonts.nunito(fontSize: 10, color: AppColors.textTertiary, fontWeight: FontWeight.w600)),
                      Text('$visites', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 80,
              child: OutlinedButton.icon(
                onPressed: () => _handleViewClient(client, index),
                icon: const Icon(Icons.visibility, size: 14),
                label: Text(AppTranslations.get('see'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String tag) {
    final style = _tagStyles[tag];
    final color = style?['color'] ?? const Color(0xFF666666);
    final bg = style?['bg'] ?? const Color(0xFFF0F0F0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(tag, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildClientProfile() {
    if (_selectedClient == null) return const SizedBox.shrink();
    final client = _selectedClient!;
    final prenom = (client['prenom'] ?? client['firstName'] ?? '').toString();
    final nom = (client['nom'] ?? client['name'] ?? '').toString();
    final email = (client['email'] ?? '').toString();
    final telephone = (client['telephone'] ?? client['phone'] ?? '').toString();
    final dietTags = (client['dietTags'] as List?)?.cast<String>() ?? [];
    final depense = (client['depense'] ?? client['totalDepenses'] ?? 0).toDouble();
    final visites = client['visites'] ?? client['nbCommandes'] ?? 0;
    final panierMoyen = (client['panierMoyen'] ?? 0).toDouble();
    final noShow = client['noShow'] ?? 0;
    final clientDepuis = (client['clientDepuis'] ?? '').toString();
    final lastOnline = (client['lastOnline'] ?? '').toString();
    final favoris = (client['favoris'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final historique = (client['historique'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    InkWell(
                      onTap: _handleBackToList,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.arrow_back, size: 18, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppTranslations.get('client_file'), style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        Text(lastOnline, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
                      ],
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: Text(AppTranslations.get('message'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.calendar_month, size: 16),
                label: Text(AppTranslations.get('reserve_table'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 700) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildProfileIdentityCard(prenom, nom, clientDepuis, dietTags, telephone, email)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildProfileStatsCard(depense, panierMoyen, visites, noShow)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildNotesCard()),
                  ],
                );
              }
              return Column(
                children: [
                  _buildProfileIdentityCard(prenom, nom, clientDepuis, dietTags, telephone, email),
                  const SizedBox(height: 16),
                  _buildProfileStatsCard(depense, panierMoyen, visites, noShow),
                  const SizedBox(height: 16),
                  _buildNotesCard(),
                ],
              );
            },
          ),
          if (favoris.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(AppTranslations.get('favorites'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: favoris.asMap().entries.map((entry) {
                final fav = entry.value;
                return Container(
                  width: 180,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(child: Text('🍽️', style: TextStyle(fontSize: 24))),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (fav['nom'] ?? '').toString(),
                        style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Commandé ${fav['commandes'] ?? 0} fois',
                        style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 24),
          Text(AppTranslations.get('order_history'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Container(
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
                    color: Color(0xFFFAFAFA),
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: Text('ID', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
                      Expanded(flex: 2, child: Text('TYPE', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
                      Expanded(flex: 2, child: Text('DATE', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
                      Expanded(flex: 3, child: Text('STATUT', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
                      Expanded(flex: 2, child: Text('MONTANT', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textTertiary))),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                ...historique.map((cmd) => _buildHistoriqueRow(cmd)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileIdentityCard(String prenom, String nom, String clientDepuis, List<String> dietTags, String telephone, String email) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: _getAvatarColor(_selectedClientIndex),
            child: Text(
              _getInitials(prenom, nom),
              style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ),
          const SizedBox(height: 12),
          Text('$prenom $nom', style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('${AppTranslations.get('client_since')} $clientDepuis', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
          if (dietTags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: dietTags.map((tag) => _buildTag(tag)).toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(telephone, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.mail_outline, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(email, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStatsCard(double depense, double panierMoyen, dynamic visites, dynamic noShow) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildStatBox('TOTAL DÉPENSÉ', '${_formatDepense(depense)}€'),
          const SizedBox(height: 12),
          _buildStatBox('PANIER MOYEN', '${_formatDepense(panierMoyen)}€'),
          const SizedBox(height: 12),
          _buildStatBox('VISITES', '$visites'),
          const SizedBox(height: 12),
          _buildStatBox('NO-SHOW', '$noShow%'),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textTertiary, letterSpacing: 0.5)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTranslations.get('service_notes'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              InkWell(
                onTap: () => setState(() => _editingNotes = !_editingNotes),
                child: const Icon(Icons.edit, size: 16, color: AppColors.textTertiary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_editingNotes)
            TextField(
              controller: TextEditingController(text: _notesValue),
              onChanged: (val) => _notesValue = val,
              maxLines: 5,
              style: GoogleFonts.nunito(fontSize: 13),
              decoration: InputDecoration(
                hintText: AppTranslations.get('add_note'),
                hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.primary)),
                contentPadding: const EdgeInsets.all(12),
              ),
            )
          else
            Text(
              _notesValue.isNotEmpty ? _notesValue : 'Aucune note',
              style: GoogleFonts.nunito(fontSize: 13, color: _notesValue.isNotEmpty ? AppColors.textSecondary : AppColors.textTertiary, height: 1.5),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoriqueRow(Map<String, dynamic> cmd) {
    final cmdId = (cmd['id'] ?? '').toString();
    final type = (cmd['type'] ?? '').toString();
    final date = (cmd['date'] ?? '').toString();
    final statut = (cmd['statut'] ?? '').toString();
    final montant = (cmd['montant'] ?? '').toString();
    final statutStyle = _statutStyles[statut];
    final statutColor = statutStyle?['color'] ?? const Color(0xFF666666);
    final statutBg = statutStyle?['bg'] ?? const Color(0xFFF0F0F0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(cmdId, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary))),
          Expanded(flex: 2, child: Text(type, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text(date, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary))),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statutBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(statut, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: statutColor)),
              ),
            ),
          ),
          Expanded(flex: 2, child: Text(montant, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
        ],
      ),
    );
  }

  Future<void> _doExportClientExcel() async {
    setState(() => _isExporting = true);

    try {
      final clientsRaw = _clients;
      final allClients = clientsRaw.map((c) => Client.fromJson(c)).toList();

      List<Client> filtered;
      final wantVip = _exportFilters['vip'] == true;
      final wantAbonnes = _exportFilters['abonnes'] == true;
      final wantTous = _exportFilters['tous'] == true;

      if (wantTous) {
        filtered = allClients;
      } else {
        filtered = allClients.where((c) {
          if (wantVip && c.tags.any((t) => t.toLowerCase().contains('vip'))) return true;
          if (wantAbonnes && c.tags.any((t) => t.toLowerCase().contains('abonn'))) return true;
          return false;
        }).toList();
      }

      if (filtered.isEmpty) {
        if (mounted) AppFeedback.warning(context, 'Aucun client à exporter');
        setState(() => _isExporting = false);
        return;
      }

      final headers = [
        'Prénom',
        'Nom',
        'E-mail',
        'Téléphone',
        'Tags',
        'Dépense totale (€)',
        'Nombre de visites',
        'Panier moyen (€)',
        'No-shows',
        'Client depuis',
        'Dernière connexion',
        'Préférences alimentaires',
        'Plats favoris',
        'Notes',
      ];

      final rows = filtered.map((c) {
        return <dynamic>[
          c.prenom,
          c.nom,
          c.email,
          c.telephone,
          c.tags.join(', '),
          c.depense,
          c.visites,
          c.panierMoyen,
          c.noShow,
          c.clientDepuis,
          c.lastOnline,
          c.dietTags.join(', '),
          c.favoris.map((f) => '${f.nom} (${f.commandes}x)').join(', '),
          c.notes,
        ];
      }).toList();

      final columnWidths = [
        14.0, 14.0, 28.0, 16.0, 22.0, 18.0, 16.0, 16.0,
        10.0, 16.0, 16.0, 24.0, 30.0, 30.0,
      ];

      final bytes = ExcelExportHelper.buildExcel(
        sheetName: 'Clients',
        headers: headers,
        rows: rows,
        columnWidths: columnWidths,
        currencyColumns: [5, 7],
      );

      final exportDateLabel = DateFormat('yyyy-MM-dd').format(DateTime.now());
      ExcelExportHelper.downloadExcelFile(bytes, 'clients_export_$exportDateLabel.xlsx');

      if (mounted) {
        AppFeedback.success(
          context,
          '${filtered.length} client${filtered.length > 1 ? 's' : ''} exporté${filtered.length > 1 ? 's' : ''} avec succès',
        );
        setState(() => _showExport = false);
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, 'Erreur lors de l\'export : ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Widget _buildExportModal() {
    return GestureDetector(
      onTap: () => setState(() {
        _showExport = false;
        _showPeriodDropdown = false;
      }),
      child: Container(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 460,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppTranslations.get('export_client_data'), style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      InkWell(
                        onTap: () => setState(() => _showExport = false),
                        child: const Icon(Icons.close, size: 20, color: AppColors.textTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildExportCheckbox('Abonnés', 'abonnes'),
                  const SizedBox(height: 10),
                  _buildExportCheckbox('VIP', 'vip'),
                  const SizedBox(height: 10),
                  _buildExportCheckbox('Tous les clients', 'tous'),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => setState(() => _showPeriodDropdown = !_showPeriodDropdown),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_exportPeriod, style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary)),
                                Icon(_showPeriodDropdown ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 18, color: AppColors.textTertiary),
                              ],
                            ),
                          ),
                        ),
                        if (_showPeriodDropdown) ...[
                          const Divider(height: 1, color: AppColors.border),
                          ..._exportPeriods.map((p) => InkWell(
                            onTap: () => setState(() {
                              _exportPeriod = p;
                              _showPeriodDropdown = false;
                            }),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              color: _exportPeriod == p ? const Color(0xFFF3E5F5) : null,
                              child: Text(p, style: GoogleFonts.nunito(fontSize: 13, color: _exportPeriod == p ? AppColors.primary : AppColors.textSecondary, fontWeight: _exportPeriod == p ? FontWeight.w600 : FontWeight.w400)),
                            ),
                          )),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isExporting ? null : _doExportClientExcel,
                      icon: _isExporting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.download, size: 16),
                      label: Text(
                        _isExporting ? 'Export en cours...' : 'Exporter au format Excel',
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                        disabledForegroundColor: Colors.white70,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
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

  Widget _buildExportCheckbox(String label, String key) {
    return InkWell(
      onTap: () => setState(() => _exportFilters[key] = !(_exportFilters[key] ?? false)),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _exportFilters[key] == true ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: _exportFilters[key] == true ? AppColors.primary : AppColors.border, width: 1.5),
            ),
            child: _exportFilters[key] == true
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Text(label, style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
