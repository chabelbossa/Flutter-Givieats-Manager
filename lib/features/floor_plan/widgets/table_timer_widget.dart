import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TableTimerWidget extends StatefulWidget {
  final DateTime startedAt;
  final int durationMin;
  final int extraMin;

  const TableTimerWidget({
    super.key,
    required this.startedAt,
    this.durationMin = 45,
    this.extraMin = 0,
  });

  @override
  State<TableTimerWidget> createState() => _TableTimerWidgetState();
}

class _TableTimerWidgetState extends State<TableTimerWidget> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateElapsed();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateElapsed());
  }

  void _updateElapsed() {
    setState(() {
      _elapsed = DateTime.now().difference(widget.startedAt);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSec = (widget.durationMin + widget.extraMin) * 60;
    final elapsedSec = _elapsed.inSeconds;
    final elapsedMin = _elapsed.inMinutes;
    final remaining = totalSec - elapsedSec;
    final isOvertime = remaining <= 0;
    final isNearEnd = remaining <= 10 * 60 && remaining > 0;
    final progress = totalSec > 0 ? (elapsedSec / totalSec).clamp(0.0, 1.5) : 1.0;

    Color color;
    if (elapsedMin >= 45 || isOvertime) {
      color = const Color(0xFFE53935);
    } else if (elapsedMin >= 30 || isNearEnd) {
      color = const Color(0xFFFF9800);
    } else {
      color = const Color(0xFF4CAF50);
    }

    final displayMin = elapsedSec ~/ 60;
    final displaySec = elapsedSec % 60;
    final label = '${displayMin.toString().padLeft(2, '0')}:${displaySec.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 2,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                label,
                style: GoogleFonts.nunito(fontSize: 9, fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
          if (isNearEnd)
            Text(
              'libre bientôt',
              style: GoogleFonts.nunito(fontSize: 7, fontWeight: FontWeight.w600, color: const Color(0xFFFF9800)),
            ),
        ],
      ),
    );
  }
}
