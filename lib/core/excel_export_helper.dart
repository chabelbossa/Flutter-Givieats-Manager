import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'download_helper.dart';

class ExcelExportHelper {
  static const _headerColorHex = '700CBF';
  static const _altRowColorHex = 'F3E5F5';
  static const _borderColorHex = 'CCCCCC';

  static CellStyle _headerStyle() {
    return CellStyle(
      bold: true,
      fontSize: 12,
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      backgroundColorHex: ExcelColor.fromHexString('#$_headerColorHex'),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      textWrapping: TextWrapping.WrapText,
      leftBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      rightBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      topBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      bottomBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
    );
  }

  static CellStyle _dataStyle({bool altRow = false}) {
    return CellStyle(
      fontSize: 11,
      verticalAlign: VerticalAlign.Center,
      backgroundColorHex: altRow ? ExcelColor.fromHexString('#$_altRowColorHex') : ExcelColor.fromHexString('#FFFFFF'),
      leftBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      rightBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      topBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      bottomBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
    );
  }

  static CellStyle _currencyStyle({bool altRow = false}) {
    return CellStyle(
      fontSize: 11,
      verticalAlign: VerticalAlign.Center,
      horizontalAlign: HorizontalAlign.Right,
      backgroundColorHex: altRow ? ExcelColor.fromHexString('#$_altRowColorHex') : ExcelColor.fromHexString('#FFFFFF'),
      leftBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      rightBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      topBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
      bottomBorder: Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.fromHexString('#$_borderColorHex')),
    );
  }

  static Uint8List buildExcel({
    required String sheetName,
    required List<String> headers,
    required List<List<dynamic>> rows,
    List<double>? columnWidths,
    List<int>? currencyColumns,
  }) {
    final excel = Excel.createExcel();
    final sheet = excel[sheetName];

    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.delete(defaultSheet);
    }

    final hStyle = _headerStyle();
    for (int c = 0; c < headers.length; c++) {
      final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = TextCellValue(headers[c]);
      cell.cellStyle = hStyle;
    }

    final currCols = currencyColumns?.toSet() ?? {};
    for (int r = 0; r < rows.length; r++) {
      final row = rows[r];
      final isAlt = r.isOdd;
      for (int c = 0; c < row.length && c < headers.length; c++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1));
        final value = row[c];
        if (value is double || value is int) {
          cell.value = DoubleCellValue((value is int) ? value.toDouble() : value as double);
          cell.cellStyle = _currencyStyle(altRow: isAlt);
        } else {
          cell.value = TextCellValue((value ?? '').toString());
          cell.cellStyle = currCols.contains(c) ? _currencyStyle(altRow: isAlt) : _dataStyle(altRow: isAlt);
        }
      }
    }

    if (columnWidths != null) {
      for (int c = 0; c < columnWidths.length && c < headers.length; c++) {
        sheet.setColumnWidth(c, columnWidths[c]);
      }
    } else {
      for (int c = 0; c < headers.length; c++) {
        double w = headers[c].length * 1.3 + 4;
        if (w < 12) w = 12;
        if (w > 45) w = 45;
        sheet.setColumnWidth(c, w);
      }
    }

    final bytes = excel.save();
    if (bytes == null) throw Exception('Failed to generate Excel file');
    return Uint8List.fromList(bytes);
  }

  static void downloadExcelFile(Uint8List bytes, String fileName) {
    if (kIsWeb) {
      downloadFile(bytes, fileName, 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    }
  }
}
