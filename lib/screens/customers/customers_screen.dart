import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/contact_actions.dart';
import '../../models/appointment.dart';
import '../../models/customer.dart';
import '../../services/app_store.dart';

class CustomersScreen extends StatefulWidget {
  final AppStore store;

  const CustomersScreen({super.key, required this.store});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final filtered = store.customers.where((c) {
      final q = _query.trim().toLowerCase();
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.patientCode.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search patient name, phone, or PT code...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: () => _showPatientSheet(context),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        if (store.totalPendingDues > 0) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.warningBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: AppTheme.warning,
                ),
                const SizedBox(width: 8),
                Text(
                  'Total Pending Patient Dues: ₹${store.totalPendingDues.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warning,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No matching patients found.',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          )
        else
          ...filtered.map((p) {
            final visits = store.visitCountForCustomer(p.name);
            final dues = store.pendingDuesForPatient(p.name);
            final hasAllergy = p.allergies.trim().isNotEmpty;

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _showPatientHistory(context, p),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primaryLight,
                        child: Text(
                          p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                if (p.patientCode.isNotEmpty)
                                  Text(
                                    p.patientCode,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${p.phone}${p.age != null ? " • ${p.age}y" : ""}${p.gender.isNotEmpty ? " ${p.gender}" : ""} • $visits visit(s)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            if (hasAllergy) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.dangerBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Alert: ${p.allergies}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.danger,
                                  ),
                                ),
                              ),
                            ],
                            if (dues > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Pending due: ₹${dues.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.warning,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppTheme.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  void _showPatientHistory(BuildContext context, Customer patient) {
    final store = widget.store;
    final history = store.historyForPatient(patient.name);
    final spent = store.totalSpentForPatient(patient.name);
    final dues = store.pendingDuesForPatient(patient.name);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.74,
        maxChildSize: 0.92,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${patient.patientCode} • ${patient.phone}',
                        style: const TextStyle(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit patient',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _showPatientSheet(context, existing: patient);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.chat_outlined, size: 16),
                    label: Text(store.s.whatsapp),
                    onPressed: () => ContactActions.openWhatsApp(
                      context,
                      patient.phone,
                      'Hello ${patient.name}, message from ${store.businessName} (${store.clinicAddress}).',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: Text(store.s.call),
                    onPressed: () =>
                        ContactActions.callPatient(context, patient.phone),
                  ),
                ),
              ],
            ),
            if (patient.allergies.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.dangerBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppTheme.danger,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Medical Alert: ${patient.allergies}',
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SummaryBox(
                    label: 'Total Visits',
                    value: '${history.length}',
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryBox(
                    label: 'Paid',
                    value: '₹${spent.toStringAsFixed(0)}',
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryBox(
                    label: 'Pending',
                    value: '₹${dues.toStringAsFixed(0)}',
                    color: AppTheme.warning,
                  ),
                ),
              ],
            ),
            if (patient.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text(
                'Clinical Notes',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                patient.notes,
                style: const TextStyle(color: AppTheme.textMuted),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Visit History',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (history.isEmpty)
              const Text(
                'No appointments recorded yet.',
                style: TextStyle(color: AppTheme.textMuted),
              )
            else
              ...history.map(
                (a) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      '${a.serviceName} (#${a.tokenNumber})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${DateFormat('EEE, MMM d, y • h:mm a').format(a.dateTime)}\n${a.staffName} • ${a.status.label} • ₹${a.price.toStringAsFixed(0)} (${a.paymentStatus.label})',
                    ),
                    isThreeLine: true,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
              onPressed: () {
                store.deleteCustomer(patient.id);
                Navigator.pop(ctx);
              },
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Delete Patient Profile'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPatientSheet(BuildContext context, {Customer? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final ageCtrl = TextEditingController(
      text: existing?.age?.toString() ?? '',
    );
    final genderCtrl = TextEditingController(text: existing?.gender ?? '');
    final allergyCtrl = TextEditingController(text: existing?.allergies ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null
                    ? 'New Patient Profile'
                    : 'Edit Patient Profile',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Age'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: genderCtrl,
                      decoration: const InputDecoration(labelText: 'Gender'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: allergyCtrl,
                decoration: const InputDecoration(
                  labelText:
                      'Allergies / Medical Alert (e.g. Diabetic, Penicillin)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Clinical Notes'),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final age = int.tryParse(ageCtrl.text.trim());
                  if (existing == null) {
                    widget.store.addCustomer(
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      age: age,
                      gender: genderCtrl.text.trim(),
                      allergies: allergyCtrl.text.trim(),
                      notes: notesCtrl.text.trim(),
                    );
                  } else {
                    widget.store.updateCustomer(
                      Customer(
                        id: existing.id,
                        patientCode: existing.patientCode,
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        email: existing.email,
                        age: age,
                        gender: genderCtrl.text.trim(),
                        allergies: allergyCtrl.text.trim(),
                        notes: notesCtrl.text.trim(),
                      ),
                    );
                  }
                  Navigator.pop(ctx);
                },
                child: Text(
                  existing == null ? 'Save Patient' : 'Update Patient',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
