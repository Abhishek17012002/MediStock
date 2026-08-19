import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/sale_model.dart';

class InvoicePdfGenerator {
  static Future<Uint8List> generate(Sale sale) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    try {
      final logoData = await rootBundle.load('assets/icon/medistocklogo.png');
      logoImage = pw.MemoryImage(logoData.buffer.asUint8List());
    } catch (_) {}

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(sale, logoImage),
          pw.SizedBox(height: 20),
          _buildCustomerInfo(sale),
          pw.SizedBox(height: 20),
          _buildInvoiceTable(sale),
          pw.SizedBox(height: 30),
          _buildSummary(sale),
          pw.SizedBox(height: 30),
          pw.Center(
            child: pw.BarcodeWidget(
              data: 'MS-${sale.saleId}',
              barcode: pw.Barcode.code128(),
              width: 200,
              height: 50,
            ),
          ),
          pw.SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader(Sale sale, pw.MemoryImage? logoImage) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Row(
          children: [
            if (logoImage != null) ...[
              pw.Image(logoImage, width: 60, height: 60),
              pw.SizedBox(width: 10),
            ],
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'MediStock Pharmacy',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
                ),
                pw.Text('123 Medical Square, Health City'),
                pw.Text('Phone: +91 98765 43210'),
                pw.Text('GSTIN: 27AAAAA0000A1Z5'),
              ],
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('INVOICE', style: pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
            pw.Text('Invoice #: MS-${sale.saleId}'),
            pw.Text('Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(sale.saleDate)}'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(Sale sale) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('BILL TO:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey600)),
              pw.Text(sale.customerName ?? 'Walk-in Customer', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              pw.Text('Phone: ${sale.customerPhone ?? "N/A"}'),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('PAYMENT METHOD:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfColors.grey600)),
              pw.Text(sale.paymentMethod.toValue(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceTable(Sale sale) {
    final headers = ['Item Name', 'Batch', 'Qty', 'Price', 'GST', 'Total'];

    final data = (sale.items ?? []).map((item) {
      return [
        item.medicineName ?? 'Medicine',
        item.batchNo ?? '-',
        item.quantity.toString(),
        item.price.toStringAsFixed(2),
        '${item.gstPercentage}%',
        item.lineTotal.toStringAsFixed(2),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
      cellHeight: 30,
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.center,
        3: pw.Alignment.centerRight,
        4: pw.Alignment.centerRight,
        5: pw.Alignment.centerRight,
      },
    );
  }

  static pw.Widget _buildSummary(Sale sale) {
    final subtotal = (sale.items ?? []).fold(0.0, (sum, item) => sum + (item.price * item.quantity));
    final totalGst = sale.gstAmount;

    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _summaryRow('Subtotal:', subtotal.toStringAsFixed(2)),
            _summaryRow('GST Amount:', totalGst.toStringAsFixed(2)),
            pw.Divider(color: PdfColors.grey400),
            _summaryRow(
              'Grand Total:', 
              sale.totalAmount.toStringAsFixed(2), 
              isBold: true, 
              fontSize: 18, 
              color: PdfColors.green800
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _summaryRow(String label, String value, {bool isBold = false, double fontSize = 12, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal, fontSize: fontSize)),
          pw.SizedBox(width: 20),
          pw.SizedBox(
            width: 100,
            child: pw.Text(
              'Rs. $value', 
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold, 
                fontSize: fontSize,
                color: color ?? PdfColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey300),
        pw.SizedBox(height: 10),
        pw.Text('Thank you for choosing MediStock!', style: pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey600)),
        pw.SizedBox(height: 5),
        pw.Text('This is a computer generated invoice and does not require a physical signature.', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
      ],
    );
  }
}
