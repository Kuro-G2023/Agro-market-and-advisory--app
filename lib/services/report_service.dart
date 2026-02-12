import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class ReportService {
  // FIX: Changed to ReportService (singular)
  // Generate Products Report
  static Future<File> generateProductsReport({
    required List<Map<String, dynamic>> products,
    required String farmerName,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateFormat = DateFormat('MMMM dd, yyyy');
    final timeFormat = DateFormat('hh:mm a');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: PdfColors.green100,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Products Report',
                            style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.green900,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'Agro Market & Advisory',
                            style: pw.TextStyle(
                              fontSize: 12,
                              color: PdfColors.green700,
                            ),
                          ),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            dateFormat.format(now),
                            style: pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            timeFormat.format(now),
                            style: pw.TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),
                  pw.Divider(color: PdfColors.green300),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Farmer: $farmerName',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary Statistics
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total Products', products.length.toString()),
                  _buildStatItem(
                    'Total Quantity',
                    '${products.fold<int>(0, (sum, p) => sum + (p['quantity'] as int? ?? 0))} kg',
                  ),
                  _buildStatItem(
                    'Total Value',
                    'RWF ${_calculateTotalValue(products).toStringAsFixed(0)}',
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Products Table
            pw.Text(
              'Products List',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(1.5),
                4: const pw.FlexColumnWidth(1.5),
              },
              children: [
                // Header
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.green200),
                  children: [
                    _buildTableCell('Crop Name', isHeader: true),
                    _buildTableCell('Category', isHeader: true),
                    _buildTableCell('Quantity', isHeader: true),
                    _buildTableCell('Price', isHeader: true),
                    _buildTableCell('Total', isHeader: true),
                  ],
                ),
                // Data rows
                ...products.map((product) {
                  final quantity = product['quantity'] as int? ?? 0;
                  final price = product['price'] as num? ?? 0;
                  final total = quantity * price;
                  return pw.TableRow(
                    children: [
                      _buildTableCell(product['name']?.toString() ?? 'N/A'),
                      _buildTableCell(product['category']?.toString() ?? 'N/A'),
                      _buildTableCell('$quantity kg'),
                      _buildTableCell('RWF ${price.toStringAsFixed(0)}'),
                      _buildTableCell('RWF ${total.toStringAsFixed(0)}'),
                    ],
                  );
                }),
              ],
            ),

            // Footer
            pw.SizedBox(height: 30),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text(
              'Generated by Agro Market & Advisory System',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              textAlign: pw.TextAlign.center,
            ),
          ];
        },
      ),
    );

    return _savePdf(pdf, 'products_report_${now.millisecondsSinceEpoch}.pdf');
  }

  // Generate Sales Report
  static Future<File> generateSalesReport({
    required List<Map<String, dynamic>> sales,
    required String farmerName,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateFormat = DateFormat('MMMM dd, yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue100,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Sales Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Period: ${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Farmer: $farmerName',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total Sales', sales.length.toString()),
                  _buildStatItem(
                    'Total Revenue',
                    'RWF ${_calculateTotalSalesValue(sales).toStringAsFixed(0)}',
                  ),
                  _buildStatItem(
                    'Avg. Sale',
                    sales.isEmpty
                        ? 'RWF 0'
                        : 'RWF ${(_calculateTotalSalesValue(sales) / sales.length).toStringAsFixed(0)}',
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Sales Table
            pw.Text(
              'Sales Details',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            if (sales.isEmpty)
              pw.Center(
                child: pw.Text(
                  'No sales recorded in this period',
                  style: pw.TextStyle(fontSize: 14, color: PdfColors.grey600),
                ),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.blue200,
                    ),
                    children: [
                      _buildTableCell('Date', isHeader: true),
                      _buildTableCell('Product', isHeader: true),
                      _buildTableCell('Buyer', isHeader: true),
                      _buildTableCell('Quantity', isHeader: true),
                      _buildTableCell('Amount', isHeader: true),
                    ],
                  ),
                  ...sales.map((sale) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(sale['date']?.toString() ?? 'N/A'),
                        _buildTableCell(
                          sale['productName']?.toString() ?? 'N/A',
                        ),
                        _buildTableCell(sale['buyerName']?.toString() ?? 'N/A'),
                        _buildTableCell('${sale['quantity']} kg'),
                        _buildTableCell(
                          'RWF ${(sale['amount'] as num?)?.toStringAsFixed(0) ?? '0'}',
                        ),
                      ],
                    );
                  }),
                ],
              ),

            pw.SizedBox(height: 30),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text(
              'Generated on ${dateFormat.format(now)}',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              textAlign: pw.TextAlign.center,
            ),
          ];
        },
      ),
    );

    return _savePdf(pdf, 'sales_report_${now.millisecondsSinceEpoch}.pdf');
  }

  // Generate Advisory Report
  static Future<File> generateAdvisoryReport({
    required List<Map<String, dynamic>> advisories,
    required String advisorName,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateFormat = DateFormat('MMMM dd, yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(
                color: PdfColors.orange100,
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Advisory Services Report',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.orange900,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Advisor: $advisorName',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Generated: ${dateFormat.format(now)}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    'Total Advisories',
                    advisories.length.toString(),
                  ),
                  _buildStatItem(
                    'Pending',
                    advisories
                        .where((a) => a['status'] == 'pending')
                        .length
                        .toString(),
                  ),
                  _buildStatItem(
                    'Completed',
                    advisories
                        .where((a) => a['status'] == 'completed')
                        .length
                        .toString(),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Advisories List
            pw.Text(
              'Advisory Requests',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            ...advisories.map((advisory) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 15),
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          advisory['farmerName']?.toString() ??
                              'Unknown Farmer',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: pw.BoxDecoration(
                            color: advisory['status'] == 'completed'
                                ? PdfColors.green200
                                : PdfColors.orange200,
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                          child: pw.Text(
                            (advisory['status']?.toString().toUpperCase() ??
                                'PENDING'),
                            style: pw.TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'Question: ${advisory['question']?.toString() ?? 'N/A'}',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    if (advisory['response'] != null) ...[
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Response: ${advisory['response']}',
                        style: pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.green900,
                        ),
                      ),
                    ],
                    pw.SizedBox(height: 6),
                    pw.Text(
                      'Date: ${advisory['date']?.toString() ?? 'N/A'}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              );
            }),

            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 10),
            pw.Text(
              'Agro Market & Advisory System',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              textAlign: pw.TextAlign.center,
            ),
          ];
        },
      ),
    );

    return _savePdf(pdf, 'advisory_report_${now.millisecondsSinceEpoch}.pdf');
  }

  // Helper Methods
  static pw.Widget _buildStatItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.green900,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
        ),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 11 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static double _calculateTotalValue(List<Map<String, dynamic>> products) {
    return products.fold<double>(0, (sum, p) {
      final quantity = (p['quantity'] as int? ?? 0).toDouble();
      final price = (p['price'] as num? ?? 0).toDouble();
      return sum + (quantity * price);
    });
  }

  static double _calculateTotalSalesValue(List<Map<String, dynamic>> sales) {
    return sales.fold<double>(
      0,
      (sum, s) => sum + ((s['amount'] as num? ?? 0).toDouble()),
    );
  }

  static Future<File> _savePdf(pw.Document pdf, String fileName) async {
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/$fileName');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  // Share Report
  static Future<void> shareReport(File file) async {
    await Share.shareXFiles([
      XFile(file.path),
    ], text: 'Report generated by Agro Market & Advisory');
  }
}
