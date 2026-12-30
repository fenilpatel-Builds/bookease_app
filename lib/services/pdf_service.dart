import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/appointment.dart';
import '../models/clinical_models.dart';
import '../models/customer.dart';
import 'app_store.dart';

class PdfService {
  static Future<void> sharePrescriptionPdf({
    required AppStore store,
    required Appointment appt,
    required ClinicalRecord record,
    Customer? patient,
  }) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd MMM yyyy, h:mm a').format(appt.dateTime);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _clinicHeader(store, 'Token #${appt.tokenNumber}'),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Patient: ${appt.customerName}${patient?.age != null ? " (${patient!.age}y ${patient.gender})" : ""}',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'Date: $dateStr',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Doctor: ${appt.staffName}   |   Treatment: ${appt.serviceName}',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                  if (appt.chiefComplaint.trim().isNotEmpty)
                    pw.Text(
                      'Chief Complaint: ${appt.chiefComplaint}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (patient != null && patient.allergies.trim().isNotEmpty)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 4),
                      child: pw.Text(
                        'Medical Alert / Allergies: ${patient.allergies}',
                        style: pw.TextStyle(
                          color: PdfColors.red700,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!record.vitals.isEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text(
                'Vitals',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                [
                  if (record.vitals.bp.isNotEmpty) 'BP: ${record.vitals.bp}',
                  if (record.vitals.pulse.isNotEmpty)
                    'Pulse: ${record.vitals.pulse} bpm',
                  if (record.vitals.temp.isNotEmpty)
                    'Temp: ${record.vitals.temp}',
                  if (record.vitals.spo2.isNotEmpty)
                    'SpO2: ${record.vitals.spo2}%',
                  if (record.vitals.weight.isNotEmpty)
                    'Weight: ${record.vitals.weight} kg',
                ].join('   •   '),
                style: const pw.TextStyle(fontSize: 10),
              ),
            ],
            if (record.dentalChart.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text(
                'Dental Chart Findings',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Wrap(
                spacing: 8,
                runSpacing: 4,
                children: record.dentalChart.entries
                    .map(
                      (e) => pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromHex('#CCFBF1'),
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Text(
                          'Tooth #${e.key}: ${e.value}',
                          style: const pw.TextStyle(fontSize: 9.5),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            pw.SizedBox(height: 18),
            pw.Text(
              'Rx — Prescribed Medicines',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            if (record.medicines.isEmpty)
              pw.Text(
                'No medicines prescribed.',
                style: const pw.TextStyle(fontSize: 10),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey200,
                    ),
                    children: [
                      _cell('Medicine', bold: true),
                      _cell('Dosage', bold: true),
                      _cell('Duration', bold: true),
                      _cell('Timing', bold: true),
                    ],
                  ),
                  ...record.medicines.map(
                    (m) => pw.TableRow(
                      children: [
                        _cell(m.name),
                        _cell(m.dosage),
                        _cell(m.duration),
                        _cell(m.timing),
                      ],
                    ),
                  ),
                ],
              ),
            if (record.advice.trim().isNotEmpty) ...[
              pw.SizedBox(height: 16),
              pw.Text(
                'Advice & Post-Care Instructions',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(record.advice, style: const pw.TextStyle(fontSize: 10.5)),
            ],
            if (record.recallDate != null) ...[
              pw.SizedBox(height: 14),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FEF3C7'),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  'Next Recall / Follow-up: ${DateFormat('dd MMM yyyy').format(record.recallDate!)} — ${record.recallReason}',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
            pw.Spacer(),
            pw.Divider(color: PdfColors.grey300),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Generated by BookEase Clinic',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Text(
                  'Fee: Rs. ${appt.price.toStringAsFixed(0)} (${appt.paymentStatus.label})',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'Rx_${appt.customerName.replaceAll(' ', '_')}_T${appt.tokenNumber}.pdf',
    );
  }

  static Future<void> shareInvoicePdf({
    required AppStore store,
    required Appointment appt,
    required String paymentMode,
    double discount = 0,
    double? amountPaid,
    String gstOrRegNo = '',
    Customer? patient,
  }) async {
    final pdf = pw.Document();
    final receiptNo =
        'INV-${appt.dateTime.year}${appt.dateTime.month.toString().padLeft(2, '0')}-${appt.tokenNumber}';
    final dateStr = DateFormat('dd MMM yyyy, h:mm a').format(appt.dateTime);
    final safeDiscount = discount.clamp(0, appt.price).toDouble();
    final netTotal = (appt.price - safeDiscount)
        .clamp(0, double.infinity)
        .toDouble();
    final paid =
        (amountPaid ??
                (appt.paymentStatus == PaymentStatus.paid ? netTotal : 0))
            .clamp(0, netTotal)
            .toDouble();
    final balanceDue = (netTotal - paid).clamp(0, double.infinity).toDouble();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _clinicHeader(store, 'RECEIPT'),
            pw.SizedBox(height: 16),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Billed To: ${appt.customerName}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    if (patient != null && patient.phone.isNotEmpty)
                      pw.Text(
                        'Phone: ${patient.phone}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    pw.Text(
                      'Doctor: ${appt.staffName}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Receipt #: $receiptNo',
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Date: $dateStr',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    if (gstOrRegNo.trim().isNotEmpty)
                      pw.Text(
                        'Reg / GST: $gstOrRegNo',
                        style: const pw.TextStyle(fontSize: 9.5),
                      ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 18),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    _cell('Description', bold: true),
                    _cell('Visit Type', bold: true),
                    _cell('Amount (Rs.)', bold: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _cell(appt.serviceName),
                    _cell(appt.visitType.label),
                    _cell(appt.price.toStringAsFixed(0)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                width: 240,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  children: [
                    _summaryRow(
                      'Subtotal',
                      'Rs. ${appt.price.toStringAsFixed(0)}',
                    ),
                    if (safeDiscount > 0)
                      _summaryRow(
                        'Discount',
                        '-Rs. ${safeDiscount.toStringAsFixed(0)}',
                      ),
                    pw.Divider(color: PdfColors.grey400),
                    _summaryRow(
                      'Net Total',
                      'Rs. ${netTotal.toStringAsFixed(0)}',
                      bold: true,
                    ),
                    _summaryRow(
                      'Paid ($paymentMode)',
                      'Rs. ${paid.toStringAsFixed(0)}',
                    ),
                    _summaryRow(
                      'Balance Due',
                      'Rs. ${balanceDue.toStringAsFixed(0)}',
                      bold: balanceDue > 0,
                    ),
                  ],
                ),
              ),
            ),
            pw.Spacer(),
            pw.Divider(color: PdfColors.grey300),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Thank you for visiting ${store.businessName}',
                  style: const pw.TextStyle(
                    fontSize: 9.5,
                    color: PdfColors.grey700,
                  ),
                ),
                pw.Text(
                  'Authorized Signatory',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'Invoice_${appt.customerName.replaceAll(' ', '_')}_T${appt.tokenNumber}.pdf',
    );
  }

  static pw.Widget _clinicHeader(AppStore store, String badgeText) =>
      pw.Container(
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: PdfColor.fromHex('#0F766E'),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  store.businessName,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  '${store.businessCategory} • ${store.clinicAddress}',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            pw.Text(
              badgeText,
              style: pw.TextStyle(
                color: PdfColors.white,
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      );

  static pw.Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    ),
  );

  static pw.Widget _cell(String text, {bool bold = false}) => pw.Padding(
    padding: const pw.EdgeInsets.all(7),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 10,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    ),
  );
}
