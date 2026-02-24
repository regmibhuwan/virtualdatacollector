// ─────────────────────────────────────────────────────────────────────────────
// excel_service.dart – Generates a real .xlsx file from log entries.
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/log_entry.dart';

class ExcelService {
  /// Generate an Excel file and return the file path.
  static Future<String> generate(List<LogEntry> entries, String shiftId) async {
    final excel = Excel.createExcel();

    // Use default sheet and rename it
    final sheetName = 'TrayLog';
    final sheet = excel[sheetName];

    // Try to remove the default 'Sheet1' if it exists
    if (excel.sheets.containsKey('Sheet1') && sheetName != 'Sheet1') {
      excel.delete('Sheet1');
    }

    // ── Header row (bold, yellow background) ─────────────────────────────
    final headers = [
      'Timestamp',
      'Weight_kg',
      'Customer',
      'Product',
      'Station',
      'Shift_ID',
      'Total_Kg_Day',
    ];

    final headerStyle = CellStyle(
      bold: true,
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      backgroundColorHex: ExcelColor.fromHexString('#4CAF50'),
      fontSize: 12,
    );

    for (var col = 0; col < headers.length; col++) {
      final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.value = TextCellValue(headers[col]);
      cell.cellStyle = headerStyle;
    }

    // ── Data rows ────────────────────────────────────────────────────────
    final dateFmt = DateFormat('yyyy-MM-dd HH:mm:ss');

    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      final row = i + 1; // row 0 is header

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
          .value = TextCellValue(dateFmt.format(e.timestamp));

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
          .value = DoubleCellValue(e.weightKg);

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row))
          .value = TextCellValue(e.customer);

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row))
          .value = TextCellValue(e.product);

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row))
          .value = TextCellValue(e.station);

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row))
          .value = TextCellValue(e.shiftId);

      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row))
          .value = DoubleCellValue(e.runningTotalKg);
    }

    // ── Set column widths ────────────────────────────────────────────────
    sheet.setColumnWidth(0, 22); // Timestamp
    sheet.setColumnWidth(1, 12); // Weight
    sheet.setColumnWidth(2, 14); // Customer
    sheet.setColumnWidth(3, 20); // Product
    sheet.setColumnWidth(4, 14); // Station
    sheet.setColumnWidth(5, 22); // Shift ID
    sheet.setColumnWidth(6, 14); // Total Kg

    // ── Save file ────────────────────────────────────────────────────────
    final bytes = excel.save();
    if (bytes == null) throw Exception('Failed to encode Excel file.');

    // Save to app documents directory (always accessible)
    final docsDir = await getApplicationDocumentsDirectory();
    final sanitised = shiftId.replaceAll(RegExp(r'[^\w\-]'), '_');
    final filePath = '${docsDir.path}/TrayLog_$sanitised.xlsx';
    final file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);

    // Also try to copy to Downloads folder on Android
    try {
      final downloadsDir = Directory('/storage/emulated/0/Download');
      if (await downloadsDir.exists()) {
        final dlPath = '${downloadsDir.path}/TrayLog_$sanitised.xlsx';
        await file.copy(dlPath);
      }
    } catch (_) {
      // Not critical – the share button still works
    }

    return filePath;
  }
}
