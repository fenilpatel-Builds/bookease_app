import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/appointment.dart';
import '../../models/clinical_models.dart';
import '../../services/app_store.dart';
import '../../services/pdf_service.dart';

class VisitClinicalSheet extends StatefulWidget {
  final AppStore store;
  final Appointment appt;

  const VisitClinicalSheet({
    super.key,
    required this.store,
    required this.appt,
  });

  @override
  State<VisitClinicalSheet> createState() => _VisitClinicalSheetState();
}

class _VisitClinicalSheetState extends State<VisitClinicalSheet> {
  static const _upperTeeth = [
    18,
    17,
    16,
    15,
    14,
    13,
    12,
    11,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
  ];
  static const _lowerTeeth = [
    48,
    47,
    46,
    45,
    44,
    43,
    42,
    41,
    31,
    32,
    33,
    34,
    35,
    36,
    37,
    38,
  ];
  static const _conditions = [
    'Normal',
    'Caries',
    'RCT',
    'Crown',
    'Filling',
    'Missing',
    'Extraction',
  ];

  late final TextEditingController _bpCtrl;
  late final TextEditingController _pulseCtrl;
  late final TextEditingController _tempCtrl;
  late final TextEditingController _spo2Ctrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _adviceCtrl;
  late final TextEditingController _recallReasonCtrl;

  late Map<String, String> _dentalChart;
  late List<RxMedicine> _medicines;
  DateTime? _recallDate;

  @override
  void initState() {
    super.initState();
    final rec = widget.store.recordFor(widget.appt.id);
    _bpCtrl = TextEditingController(text: rec.vitals.bp);
    _pulseCtrl = TextEditingController(text: rec.vitals.pulse);
    _tempCtrl = TextEditingController(text: rec.vitals.temp);
    _spo2Ctrl = TextEditingController(text: rec.vitals.spo2);
    _weightCtrl = TextEditingController(text: rec.vitals.weight);
    _adviceCtrl = TextEditingController(text: rec.advice);
    _recallReasonCtrl = TextEditingController(text: rec.recallReason);
    _dentalChart = Map<String, String>.from(rec.dentalChart);
    _medicines = List<RxMedicine>.from(rec.medicines);
    _recallDate = rec.recallDate;
  }

  ClinicalRecord _buildRecord() => ClinicalRecord(
    appointmentId: widget.appt.id,
    vitals: VitalsRecord(
      bp: _bpCtrl.text.trim(),
      pulse: _pulseCtrl.text.trim(),
      temp: _tempCtrl.text.trim(),
      spo2: _spo2Ctrl.text.trim(),
      weight: _weightCtrl.text.trim(),
    ),
    dentalChart: _dentalChart,
    medicines: _medicines,
    advice: _adviceCtrl.text.trim(),
    recallDate: _recallDate,
    recallReason: _recallReasonCtrl.text.trim().isEmpty
        ? '6-Month Dental Scaling & Check-up'
        : _recallReasonCtrl.text.trim(),
  );

  (Color fg, Color bg) _conditionColor(String? condition) {
    switch (condition) {
      case 'Caries':
        return (const Color(0xFFBE123C), const Color(0xFFFFE4E6));
      case 'RCT':
        return (const Color(0xFF6D28D9), const Color(0xFFEDE9FE));
      case 'Crown':
        return (const Color(0xFFB45309), const Color(0xFFFEF3C7));
      case 'Filling':
        return (const Color(0xFF0369A1), const Color(0xFFE0F2FE));
      case 'Missing':
        return (const Color(0xFF475569), const Color(0xFFE2E8F0));
      case 'Extraction':
        return (const Color(0xFF991B1B), const Color(0xFFFEE2E2));
      default:
        return (AppTheme.primary, AppTheme.primaryLight);
    }
  }

  @override
  void dispose() {
    _bpCtrl.dispose();
    _pulseCtrl.dispose();
    _tempCtrl.dispose();
    _spo2Ctrl.dispose();
    _weightCtrl.dispose();
    _adviceCtrl.dispose();
    _recallReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.s;
    return DefaultTabController(
      length: 3,
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.96,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${widget.appt.tokenNumber} • ${widget.appt.customerName}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${widget.appt.serviceName} • ${widget.appt.staffName}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Share Billing Receipt PDF',
                    icon: const Icon(Icons.receipt_long_outlined),
                    onPressed: _showInvoiceDialog,
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: Text(s.sharePdf),
                    onPressed: () async {
                      final rec = _buildRecord();
                      widget.store.saveClinicalRecord(rec);
                      await PdfService.sharePrescriptionPdf(
                        store: widget.store,
                        appt: widget.appt,
                        record: rec,
                        patient: widget.store.findPatientByName(
                          widget.appt.customerName,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            TabBar(
              labelColor: AppTheme.primary,
              indicatorColor: AppTheme.primary,
              tabs: [
                Tab(text: s.prescription),
                Tab(text: s.dentalChart),
                Tab(text: s.vitals),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // 1. Prescription (Rx) & Recall Tab
                  ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Medicines',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.add, size: 17),
                            label: Text(s.addMedicine),
                            onPressed: _addMedicineDialog,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_medicines.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No medicines added yet. Tap "Add Medicine".',
                              style: TextStyle(color: AppTheme.textMuted),
                            ),
                          ),
                        )
                      else
                        ..._medicines.asMap().entries.map((entry) {
                          final m = entry.value;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(
                                m.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${m.dosage} • ${m.duration} • ${m.timing}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => setState(
                                  () => _medicines.removeAt(entry.key),
                                ),
                              ),
                            ),
                          );
                        }),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _adviceCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Advice / Post-care Instructions',
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Set Recall / Follow-up Reminder',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ActionChip(
                            label: const Text('+7 Days'),
                            onPressed: () => setState(() {
                              _recallDate = DateTime.now().add(
                                const Duration(days: 7),
                              );
                            }),
                          ),
                          ActionChip(
                            label: const Text('+1 Month'),
                            onPressed: () => setState(() {
                              _recallDate = DateTime.now().add(
                                const Duration(days: 30),
                              );
                            }),
                          ),
                          ActionChip(
                            label: const Text('+6 Months'),
                            onPressed: () => setState(() {
                              _recallDate = DateTime.now().add(
                                const Duration(days: 180),
                              );
                            }),
                          ),
                          if (_recallDate != null)
                            InputChip(
                              label: Text(
                                DateFormat('dd MMM yyyy').format(_recallDate!),
                              ),
                              onDeleted: () =>
                                  setState(() => _recallDate = null),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _recallReasonCtrl,
                        decoration: const InputDecoration(
                          labelText:
                              'Recall Reason (e.g. Scaling, Crown Check)',
                        ),
                      ),
                    ],
                  ),

                  // 2. Color-Coded Dental Chart Tab (FDI 11-48)
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Tap any tooth (FDI numbering) to mark condition:',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _conditions.where((c) => c != 'Normal').map((
                          c,
                        ) {
                          final (fg, bg) = _conditionColor(c);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              c,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: fg,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Upper Arch',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      _toothGrid(_upperTeeth),
                      const SizedBox(height: 16),
                      const Text(
                        'Lower Arch',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      _toothGrid(_lowerTeeth),
                      if (_dentalChart.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Recorded Findings',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: _dentalChart.entries.map((e) {
                            final (fg, bg) = _conditionColor(e.value);
                            return InputChip(
                              backgroundColor: bg,
                              label: Text(
                                '#${e.key}: ${e.value}',
                                style: TextStyle(
                                  color: fg,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onDeleted: () =>
                                  setState(() => _dentalChart.remove(e.key)),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),

                  // 3. Vitals Tab
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _bpCtrl,
                              decoration: const InputDecoration(
                                labelText: 'BP (e.g. 120/80)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _pulseCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Pulse (bpm)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _tempCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Temp (e.g. 98.6°F)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _spo2Ctrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'SpO2 (%)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _weightCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(s.saveClinical),
                  onPressed: () {
                    widget.store.saveClinicalRecord(_buildRecord());
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Clinical record & Rx saved!'),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toothGrid(List<int> teeth) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: teeth.map((t) {
        final key = '$t';
        final cond = _dentalChart[key];
        final (fg, bg) = _conditionColor(cond);
        return InkWell(
          onTap: () => _pickToothCondition(key),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: fg, width: cond != null ? 1.8 : 1),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  key,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: fg,
                  ),
                ),
                if (cond != null)
                  Text(
                    cond.substring(0, 2).toUpperCase(),
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  void _pickToothCondition(String tooth) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Tooth #$tooth Condition'),
        children: _conditions.map((c) {
          final (fg, bg) = _conditionColor(c == 'Normal' ? null : c);
          return SimpleDialogOption(
            onPressed: () {
              setState(() {
                if (c == 'Normal') {
                  _dentalChart.remove(tooth);
                } else {
                  _dentalChart[tooth] = c;
                }
              });
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: bg,
                    border: Border.all(color: fg),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Text(c, style: const TextStyle(fontSize: 15)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showInvoiceDialog() {
    var mode = 'UPI';
    final discountCtrl = TextEditingController(text: '0');
    final paidCtrl = TextEditingController(
      text: widget.appt.paymentStatus == PaymentStatus.paid
          ? widget.appt.price.toStringAsFixed(0)
          : '0',
    );
    final gstCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Billing Receipt PDF'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: mode,
                decoration: const InputDecoration(labelText: 'Payment Mode'),
                items: const [
                  DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'Card', child: Text('Card')),
                  DropdownMenuItem(
                    value: 'Insurance',
                    child: Text('Insurance'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => mode = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: discountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Discount (₹)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: paidCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount Paid Now (₹)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: gstCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reg / GST No. (Optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.share_outlined, size: 17),
              label: const Text('Share Receipt'),
              onPressed: () async {
                final discount = double.tryParse(discountCtrl.text.trim()) ?? 0;
                final paid = double.tryParse(paidCtrl.text.trim()) ?? 0;
                final net = (widget.appt.price - discount).clamp(
                  0,
                  double.infinity,
                );
                if (paid >= net && net > 0) {
                  widget.store.updatePaymentStatus(
                    widget.appt.id,
                    PaymentStatus.paid,
                  );
                } else if (paid > 0) {
                  widget.store.updatePaymentStatus(
                    widget.appt.id,
                    PaymentStatus.partial,
                  );
                }
                Navigator.pop(ctx);
                await PdfService.shareInvoicePdf(
                  store: widget.store,
                  appt: widget.appt,
                  paymentMode: mode,
                  discount: discount,
                  amountPaid: paid,
                  gstOrRegNo: gstCtrl.text.trim(),
                  patient: widget.store.findPatientByName(
                    widget.appt.customerName,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addMedicineDialog() {
    final nameCtrl = TextEditingController();
    var dosage = '1-0-1';
    final durationCtrl = TextEditingController(text: '5 days');
    var timing = 'After food';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Add Medicine'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Medicine Name (e.g. Tab. Amoxicillin 500mg)',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: dosage,
                decoration: const InputDecoration(labelText: 'Dosage'),
                items: const [
                  DropdownMenuItem(
                    value: '1-0-0',
                    child: Text('1-0-0 (Morning)'),
                  ),
                  DropdownMenuItem(
                    value: '0-0-1',
                    child: Text('0-0-1 (Night)'),
                  ),
                  DropdownMenuItem(
                    value: '1-0-1',
                    child: Text('1-0-1 (Twice)'),
                  ),
                  DropdownMenuItem(
                    value: '1-1-1',
                    child: Text('1-1-1 (Thrice)'),
                  ),
                  DropdownMenuItem(value: 'SOS', child: Text('SOS (If pain)')),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => dosage = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: durationCtrl,
                decoration: const InputDecoration(labelText: 'Duration'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: timing,
                decoration: const InputDecoration(labelText: 'Timing'),
                items: const [
                  DropdownMenuItem(
                    value: 'After food',
                    child: Text('After food'),
                  ),
                  DropdownMenuItem(
                    value: 'Before food',
                    child: Text('Before food'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => timing = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  _medicines.add(
                    RxMedicine(
                      name: nameCtrl.text.trim(),
                      dosage: dosage,
                      duration: durationCtrl.text.trim(),
                      timing: timing,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
