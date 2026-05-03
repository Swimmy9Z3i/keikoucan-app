import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sales_record.dart';

class PrintService {
  /// 販売記録1件をPDF形式で印刷プレビュー表示する
  static Future<void> printSalesRecord(
    SalesRecord record,
    String storeName,
  ) async {
    final font = await PdfGoogleFonts.notoSansJPRegular();
    final fontBold = await PdfGoogleFonts.notoSansJPBold();
    final dateFormatter = DateFormat('yyyy年MM月dd日 HH時mm分');

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => _buildPage(
            record, storeName, font, fontBold, dateFormatter),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name:
          '携行缶販売記録_${record.customerName}_${DateFormat('yyyyMMdd').format(record.purchasedAt)}',
    );
  }

  /// 複数の販売記録を1つのPDFに一括出力する
  static Future<void> printMultipleSalesRecords(
    List<SalesRecord> records,
    String storeName,
  ) async {
    if (records.isEmpty) return;

    final font = await PdfGoogleFonts.notoSansJPRegular();
    final fontBold = await PdfGoogleFonts.notoSansJPBold();
    final dateFormatter = DateFormat('yyyy年MM月dd日 HH時mm分');

    final doc = pw.Document();
    for (final record in records) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (ctx) => _buildPage(
              record, storeName, font, fontBold, dateFormatter),
        ),
      );
    }

    await Printing.layoutPdf(
      onLayout: (_) async => doc.save(),
      name:
          '携行缶販売記録_まとめて_${DateFormat('yyyyMMdd').format(DateTime.now())}',
    );
  }

  static pw.Widget _buildPage(
    SalesRecord record,
    String storeName,
    pw.Font font,
    pw.Font fontBold,
    DateFormat dateFormatter,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // ヘッダー
        pw.Center(
          child: pw.Text(
            '携行缶ガソリン販売記録',
            style: pw.TextStyle(font: fontBold, fontSize: 20),
          ),
        ),
        if (storeName.isNotEmpty)
          pw.Center(
            child: pw.Text(
              storeName,
              style: pw.TextStyle(font: font, fontSize: 13),
            ),
          ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1.5),
        pw.SizedBox(height: 12),

        // 各フィールド
        _buildRow('購入日時', dateFormatter.format(record.purchasedAt),
            font, fontBold),
        _buildRow('氏　　名', record.customerName, font, fontBold),
        if (record.postalCode.isNotEmpty)
          _buildRow('郵便番号', '〒${record.postalCode}', font, fontBold),
        _buildRow('住　　所', record.address, font, fontBold),
        _buildRow('電話番号', record.phone, font, fontBold),
        _buildRow('油　　種', record.fuelType, font, fontBold),
        _buildRow('購入数量',
            '${record.quantity.toStringAsFixed(1)} L', font, fontBold),
        _buildRow('購入目的', record.purpose, font, fontBold),
        _buildRow('担当者名', record.staffName, font, fontBold),
        if (record.managerName.isNotEmpty)
          _buildRow('責任者名', record.managerName, font, fontBold),

        pw.SizedBox(height: 16),
        pw.Divider(),
        pw.Spacer(),

        // フッター
        pw.Divider(),
        pw.Text(
          '記録ID: ${record.id}　　作成日時: ${dateFormatter.format(record.createdAt)}',
          style: pw.TextStyle(
            font: font,
            fontSize: 9,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildRow(
    String label,
    String value,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 90,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 12,
                color: PdfColors.grey800,
              ),
            ),
          ),
          pw.Text('：', style: pw.TextStyle(font: font, fontSize: 12)),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(font: font, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
