import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/staff_member.dart';
import '../../services/app_store.dart';

class StaffScreen extends StatelessWidget {
  final AppStore store;

  const StaffScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Doctors & Specialists',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            FilledButton.icon(
              onPressed: () => _showDoctorSheet(context),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add Doctor'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...store.staff.map((doc) {
          final todayCount = store.activeTodayCountForDoctor(doc.name);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primaryLight,
                        child: Text(
                          doc.name.isNotEmpty
                              ? doc.name.replaceAll('Dr. ', '')[0].toUpperCase()
                              : 'D',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${doc.role} • Fee ₹${doc.consultationFee.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: doc.isActive,
                        onChanged: (_) => store.toggleStaffActive(doc.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _InfoTag('AM: ${doc.shiftStart}–${doc.shiftEnd}'),
                      _InfoTag(
                        'PM: ${doc.eveningShiftStart}–${doc.eveningShiftEnd}',
                      ),
                      _InfoTag('Break: ${doc.breakStart}–${doc.breakEnd}'),
                      _InfoTag('$todayCount today'),
                      if (doc.leaveDates.isNotEmpty)
                        _InfoTag('${doc.leaveDates.length} leave(s)'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => _manageLeaveSheet(context, doc),
                        icon: const Icon(Icons.beach_access_outlined, size: 16),
                        label: const Text('Leaves'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            _showDoctorSheet(context, existing: doc),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                      if (store.staff.length > 1)
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.danger,
                          ),
                          onPressed: () => store.deleteStaff(doc.id),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Remove'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _manageLeaveSheet(BuildContext context, StaffMember doc) async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final current = store.findDoctorByName(doc.name) ?? doc;
          return Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Leave Dates — ${current.name}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                if (current.leaveDates.isEmpty)
                  const Text(
                    'No leave dates scheduled.',
                    style: TextStyle(color: AppTheme.textMuted),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: current.leaveDates
                        .map(
                          (d) => InputChip(
                            label: Text(d),
                            onDeleted: () {
                              final parts = d.split('-');
                              store.toggleDoctorLeaveDate(
                                current.id,
                                DateTime(
                                  int.parse(parts[0]),
                                  int.parse(parts[1]),
                                  int.parse(parts[2]),
                                ),
                              );
                              setSheetState(() {});
                            },
                          ),
                        )
                        .toList(),
                  ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Leave Date'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      store.toggleDoctorLeaveDate(current.id, picked);
                      setSheetState(() {});
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDoctorSheet(BuildContext context, {StaffMember? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl = TextEditingController(text: existing?.role ?? '');
    final feeCtrl = TextEditingController(
      text: existing != null
          ? existing.consultationFee.toStringAsFixed(0)
          : '500',
    );
    final amStartCtrl = TextEditingController(
      text: existing?.shiftStart ?? '09:30',
    );
    final amEndCtrl = TextEditingController(
      text: existing?.shiftEnd ?? '13:30',
    );
    final pmStartCtrl = TextEditingController(
      text: existing?.eveningShiftStart ?? '17:00',
    );
    final pmEndCtrl = TextEditingController(
      text: existing?.eveningShiftEnd ?? '21:00',
    );
    final brkStartCtrl = TextEditingController(
      text: existing?.breakStart ?? '13:30',
    );
    final brkEndCtrl = TextEditingController(
      text: existing?.breakEnd ?? '17:00',
    );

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
                existing == null ? 'Add Doctor' : 'Edit Doctor',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Doctor Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Specialization (e.g. BDS • Dentist)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Consultation Fee (₹)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: amStartCtrl,
                      decoration: const InputDecoration(labelText: 'AM Start'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: amEndCtrl,
                      decoration: const InputDecoration(labelText: 'AM End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: pmStartCtrl,
                      decoration: const InputDecoration(labelText: 'PM Start'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: pmEndCtrl,
                      decoration: const InputDecoration(labelText: 'PM End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: brkStartCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Break Start',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: brkEndCtrl,
                      decoration: const InputDecoration(labelText: 'Break End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final fee = double.tryParse(feeCtrl.text.trim()) ?? 500;
                  if (existing == null) {
                    store.addStaff(
                      name: nameCtrl.text.trim(),
                      role: roleCtrl.text.trim().isEmpty
                          ? 'General Physician'
                          : roleCtrl.text.trim(),
                      consultationFee: fee,
                      shiftStart: amStartCtrl.text.trim(),
                      shiftEnd: amEndCtrl.text.trim(),
                      eveningShiftStart: pmStartCtrl.text.trim(),
                      eveningShiftEnd: pmEndCtrl.text.trim(),
                      breakStart: brkStartCtrl.text.trim(),
                      breakEnd: brkEndCtrl.text.trim(),
                    );
                  } else {
                    store.updateStaff(
                      StaffMember(
                        id: existing.id,
                        name: nameCtrl.text.trim(),
                        role: roleCtrl.text.trim(),
                        consultationFee: fee,
                        shiftStart: amStartCtrl.text.trim(),
                        shiftEnd: amEndCtrl.text.trim(),
                        eveningShiftStart: pmStartCtrl.text.trim(),
                        eveningShiftEnd: pmEndCtrl.text.trim(),
                        breakStart: brkStartCtrl.text.trim(),
                        breakEnd: brkEndCtrl.text.trim(),
                        leaveDates: existing.leaveDates,
                        isActive: existing.isActive,
                      ),
                    );
                  }
                  Navigator.pop(ctx);
                },
                child: Text(existing == null ? 'Save Doctor' : 'Update Doctor'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  final String text;
  const _InfoTag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppTheme.primary,
        ),
      ),
    );
  }
}
