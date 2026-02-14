import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';

class SallesOverview extends StatelessWidget {
  final List<FloorRoom> rooms;
  final Function(FloorRoom) onEditRoom;
  final Function(String roomId) onDeleteRoom;
  final Function(String roomId) onOpenEditor;
  final VoidCallback onAddRoom;
  final Map<String, int> tableColors;
  final Map<String, int> pinColors;

  const SallesOverview({
    super.key,
    required this.rooms,
    required this.onEditRoom,
    required this.onDeleteRoom,
    required this.onOpenEditor,
    required this.onAddRoom,
    this.tableColors = const {},
    this.pinColors = const {},
  });

  int get _totalTables => rooms.fold(0, (sum, r) => sum + r.tables.length);

  int get _totalCapacity =>
      rooms.fold(0, (sum, r) => sum + r.tables.fold(0, (s, t) => s + t.capacity));

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildStatsRow(),
          const SizedBox(height: 24),
          if (rooms.isEmpty) _buildEmptyState() else _buildRoomsList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Salles du restaurant',
          style: GoogleFonts.nunito(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1A2E),
          ),
        ),
        ElevatedButton.icon(
          onPressed: onAddRoom,
          icon: const Icon(Icons.add, size: 18),
          label: Text(
            'Ajouter une salle',
            style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF9800),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Salles', rooms.length.toString(), Icons.meeting_room_outlined, const Color(0xFF700CBF))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Tables', _totalTables.toString(), Icons.table_restaurant_outlined, const Color(0xFFFF9800))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Couverts', _totalCapacity.toString(), Icons.people_outline, const Color(0xFF22C55E))),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
              ),
              Text(
                label,
                style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF6B7280)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Icon(Icons.meeting_room_outlined, size: 40, color: Color(0xFF9CA3AF)),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucune salle configurée',
            style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A2E)),
          ),
          const SizedBox(height: 8),
          Text(
            'Commencez par ajouter votre première salle pour configurer votre plan.',
            style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddRoom,
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              'Ajouter votre première salle',
              style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF9800),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomsList() {
    return Column(
      children: [
        _buildTableHeader(),
        const SizedBox(height: 8),
        ...rooms.map((room) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _RoomCard(
            room: room,
            onEditRoom: onEditRoom,
            onDeleteRoom: onDeleteRoom,
            onOpenEditor: onOpenEditor,
          ),
        )),
      ],
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text('Salle', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          Expanded(
            flex: 2,
            child: Text('Tables', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          Expanded(
            flex: 2,
            child: Text('Couverts', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          Expanded(
            flex: 3,
            child: Text('Détails', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          Expanded(
            flex: 3,
            child: Text('Actions', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final FloorRoom room;
  final Function(FloorRoom) onEditRoom;
  final Function(String) onDeleteRoom;
  final Function(String) onOpenEditor;

  const _RoomCard({
    required this.room,
    required this.onEditRoom,
    required this.onDeleteRoom,
    required this.onOpenEditor,
  });

  int get _roomCapacity => room.tables.fold(0, (sum, t) => sum + t.capacity);

  int get _pmrCount => room.tables.where((t) => t.pmr).length;

  Map<String, int> get _shapeBreakdown {
    final counts = <String, int>{};
    for (final t in room.tables) {
      counts[t.shape] = (counts[t.shape] ?? 0) + 1;
    }
    return counts;
  }

  String get _shapeDescription {
    final breakdown = _shapeBreakdown;
    if (breakdown.isEmpty) return 'Aucune table';
    final parts = <String>[];
    breakdown.forEach((shape, count) {
      final label = tableShapes[shape] ?? shape;
      final plural = count > 1 ? 's' : '';
      parts.add('$count ${label.toLowerCase()}$plural');
    });
    return parts.join(', ');
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Supprimer la salle ?',
          style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Toutes les tables et décorations de cette salle seront supprimées.',
          style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF6B7280)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Annuler', style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              onDeleteRoom(room.id);
            },
            icon: const Icon(Icons.delete_outline, size: 16),
            label: Text('Supprimer', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(room.bgColor),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    room.name,
                    style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${room.tables.length}',
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A2E)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '$_roomCapacity',
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1A1A2E)),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _shapeDescription,
                  style: GoogleFonts.nunito(fontSize: 12, color: const Color(0xFF6B7280)),
                  overflow: TextOverflow.ellipsis,
                ),
                if (_pmrCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        const Icon(Icons.accessible, size: 13, color: Color(0xFF2196F3)),
                        const SizedBox(width: 4),
                        Text(
                          '$_pmrCount PMR',
                          style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2196F3)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: 34,
                  child: ElevatedButton.icon(
                    onPressed: () => onOpenEditor(room.id),
                    icon: const Icon(Icons.edit_note, size: 16),
                    label: Text(
                      'Modifier le plan',
                      style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF700CBF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _ActionIconButton(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF6B7280),
                  tooltip: 'Modifier',
                  onPressed: () => onEditRoom(room),
                ),
                const SizedBox(width: 4),
                _ActionIconButton(
                  icon: Icons.delete_outline,
                  color: const Color(0xFFE53935),
                  tooltip: 'Supprimer',
                  onPressed: () => _showDeleteDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _ActionIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
