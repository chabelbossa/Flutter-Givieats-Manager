import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../data/tables.dart';

class ChairsPainter extends CustomPainter {
  final FloorTable table;
  final bool isEditor;
  final Color? roomBgColor;

  ChairsPainter({required this.table, this.isEditor = false, this.roomBgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final capacity = table.capacity;
    if (capacity <= 0) return;
    final w = size.width;
    final h = size.height;
    final isCircle = table.shape == 'circle';
    const chairW = 18.0;
    const chairH = 10.0;
    const chairGap = 2.0;

    Color chairColor;
    Color chairBorderColor;
    if (roomBgColor != null) {
      final luminance = roomBgColor!.computeLuminance();
      if (luminance > 0.5) {
        chairColor = const Color(0xFF5D4037);
        chairBorderColor = const Color(0xFF3E2723);
      } else {
        chairColor = const Color(0xFFD7CCC8);
        chairBorderColor = const Color(0xFFBCAAA4);
      }
    } else {
      chairColor = const Color(0xFF8B6914);
      chairBorderColor = const Color(0xFF6B5210);
    }

    final chairPaint = Paint()
      ..color = chairColor
      ..style = PaintingStyle.fill;

    final chairBorderPaint = Paint()
      ..color = chairBorderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    if (isCircle) {
      final rx = w / 2 + chairGap + chairH / 2;
      final ry = h / 2 + chairGap + chairH / 2;
      for (int i = 0; i < capacity; i++) {
        final angle = (2 * math.pi * i / capacity) - math.pi / 2;
        final cx = w / 2 + rx * math.cos(angle);
        final cy = h / 2 + ry * math.sin(angle);
        final tangentAngle = math.atan2(rx * math.sin(angle), ry * math.cos(angle));
        final rot = tangentAngle + math.pi / 2;

        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(rot);

        final rrect = RRect.fromRectAndCorners(
          Rect.fromCenter(center: Offset.zero, width: chairW, height: chairH),
          topLeft: const Radius.circular(chairW / 2),
          topRight: const Radius.circular(chairW / 2),
        );
        canvas.drawRRect(rrect, chairPaint);
        canvas.drawRRect(rrect, chairBorderPaint);
        canvas.restore();
      }
    } else {
      const cornerInset = chairW / 2 + 4;
      final usableTop = math.max(0.0, w - 2 * cornerInset);
      final usableBottom = math.max(0.0, w - 2 * cornerInset);
      final usableLeft = math.max(0.0, h - 2 * cornerInset);
      final usableRight = math.max(0.0, h - 2 * cornerInset);

      final sides = [
        _Side('top', usableTop),
        _Side('bottom', usableBottom),
        _Side('left', usableLeft),
        _Side('right', usableRight),
      ];

      final totalPerimeter = sides.fold<double>(0, (s, p) => s + p.len);
      if (totalPerimeter <= 0) return;

      for (final side in sides) {
        side.count = math.max(0, ((side.len / totalPerimeter) * capacity).round());
      }

      var total = sides.fold<int>(0, (s, p) => s + p.count);
      while (total < capacity) {
        _Side longest = sides[0];
        double bestRatio = -1;
        for (final s in sides) {
          final ratio = s.len / (s.count + 1);
          if (ratio > bestRatio) {
            bestRatio = ratio;
            longest = s;
          }
        }
        longest.count++;
        total++;
      }
      while (total > capacity) {
        _Side? most;
        double bestRatio = double.infinity;
        for (final s in sides) {
          if (s.count <= 0) continue;
          final ratio = s.len / s.count;
          if (ratio < bestRatio) {
            bestRatio = ratio;
            most = s;
          }
        }
        if (most != null) {
          most.count--;
          total--;
        } else {
          break;
        }
      }

      for (final side in sides) {
        if (side.count <= 0) continue;
        for (int i = 0; i < side.count; i++) {
          final t = (i + 0.5) / side.count;
          double cx, cy, rot;
          switch (side.name) {
            case 'top':
              cx = cornerInset + t * usableTop;
              cy = -chairGap - chairH / 2;
              rot = 0;
              break;
            case 'bottom':
              cx = cornerInset + t * usableBottom;
              cy = h + chairGap + chairH / 2;
              rot = math.pi;
              break;
            case 'left':
              cx = -chairGap - chairH / 2;
              cy = cornerInset + t * usableLeft;
              rot = -math.pi / 2;
              break;
            case 'right':
              cx = w + chairGap + chairH / 2;
              cy = cornerInset + t * usableRight;
              rot = math.pi / 2;
              break;
            default:
              cx = 0;
              cy = 0;
              rot = 0;
          }

          canvas.save();
          canvas.translate(cx, cy);
          canvas.rotate(rot);

          final rrect = RRect.fromRectAndCorners(
            Rect.fromCenter(center: Offset.zero, width: chairW, height: chairH),
            topLeft: const Radius.circular(chairW / 2),
            topRight: const Radius.circular(chairW / 2),
          );
          canvas.drawRRect(rrect, chairPaint);
          canvas.drawRRect(rrect, chairBorderPaint);
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChairsPainter oldDelegate) =>
      table.capacity != oldDelegate.table.capacity ||
      table.shape != oldDelegate.table.shape ||
      table.width != oldDelegate.table.width ||
      table.height != oldDelegate.table.height ||
      roomBgColor != oldDelegate.roomBgColor;
}

class _Side {
  final String name;
  final double len;
  int count = 0;

  _Side(this.name, this.len);
}
