import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/app_store.dart';

class WalkInSheet extends StatefulWidget {
  final AppStore store;

  const WalkInSheet({super.key, required this.store});

  static Future<void> show(BuildContext context, AppStore store) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => WalkInSheet(store: store),
    );
  }

  @override
  State<WalkInSheet> createState() => _WalkInSheetState();
}

class _WalkInSheetState extends State<WalkInSheet> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _doctorName;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeDoctors = widget.store.staff.where((s) => s.isActive).toList();
    final selectedDoc =
        _doctorName ??
        (activeDoctors.isNotEmpty ? activeDoctors.first.name : 'Unassigned');

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        20,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Fast Walk-in Token',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Patient Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number (optional)',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: activeDoctors.any((d) => d.name == selectedDoc)
                ? selectedDoc
                : null,
            decoration: const InputDecoration(labelText: 'Doctor'),
            items: activeDoctors
                .map(
                  (d) => DropdownMenuItem(value: d.name, child: Text(d.name)),
                )
                .toList(),
            onChanged: (v) => setState(() => _doctorName = v),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            icon: const Icon(Icons.confirmation_number_outlined),
            label: const Text('Issue Token & Check In'),
            onPressed: () {
              final name = _nameCtrl.text.trim();
              if (name.isEmpty) return;
              final service = widget.store.services.first;
              widget.store.addAppointment(
                Appointment(
                  id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                  customerName: name,
                  serviceName: service.name,
                  staffName: selectedDoc,
                  dateTime: DateTime.now(),
                  durationMinutes: service.durationMinutes,
                  price: service.price,
                  visitType: VisitType.walkIn,
                  chiefComplaint: 'Walk-in OPD',
                  status: AppointmentStatus.waiting,
                ),
                phone: _phoneCtrl.text.trim(),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Walk-in token issued for $name.')),
              );
            },
          ),
        ],
      ),
    );
  }
}
