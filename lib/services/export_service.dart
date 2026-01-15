import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction.dart';

class ExportService {
  static Future<void> exportPdf(
    List<Transaction> transactions,
    DateTime start,
    DateTime end,
  ) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Laporan Keuangan',
                    style: const pw.TextStyle(fontSize: 24),
                  ),
                  pw.Text(
                    '${dateFormat.format(start)} - ${dateFormat.format(end)}',
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Tanggal', 'Keterangan', 'Kategori', 'Masuk', 'Keluar'],
              data: transactions.map((tx) {
                final isIncome = tx.type == TransactionType.income;
                return [
                  dateFormat.format(tx.date),
                  tx.title,
                  tx.category,
                  isIncome ? currency.format(tx.amount) : '-',
                  !isIncome ? currency.format(tx.amount) : '-',
                ];
              }).toList(),
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellAlignment: pw.Alignment.centerLeft,
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'laporan_keuangan.pdf',
    );
  }

  static Future<void> exportExcel(
    List<Transaction> transactions,
    DateTime start,
    DateTime end,
  ) async {
    var excel = Excel.createExcel();
    Sheet sheet = excel['Laporan'];

    // Header
    sheet.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('Keterangan'),
      TextCellValue('Tipe'),
      TextCellValue('Jumlah'),
    ]);

    final dateFormat = DateFormat('yyyy-MM-dd', 'id_ID');

    for (var tx in transactions) {
      sheet.appendRow([
        TextCellValue(dateFormat.format(tx.date)),
        TextCellValue(tx.title),
        TextCellValue(tx.type.name),
        DoubleCellValue(tx.amount),
      ]);
    }

    // Save
    final directory = await getTemporaryDirectory();
    final path = "${directory.path}/laporan_keuangan.xlsx";
    final file = File(path);
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles([XFile(path)], text: 'Laporan Keuangan Excel');
  }
}
