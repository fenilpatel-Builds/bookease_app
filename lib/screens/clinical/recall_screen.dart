import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/contact_actions.dart';
import '../../models/appointment.dart';
import '../../services/app_store.dart';

class RecallScreen extends StatelessWidget {
  final AppStore store;

  const RecallScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final recalls = store.pendingRecalls;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          store.s.recallTracker,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (recalls.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No recall reminders scheduled yet.\nOpen any visit → "Rx & Chart" to set a +7d, +1m, or +6m recall date.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textMuted),
                ),
              ),
            )
          else
            ...recalls.map((item) {
              final due = item.record.recallDate!;
              final isOverdue = due.isBefore(
                DateTime(now.year, now.month, now.day),
              );
              final patient = store.findPatientByName(item.appt.customerName);
              final phone = patient?.phone ?? '';

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.appt.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isOverdue
                                  ? AppTheme.dangerBg
                                  : AppTheme.warningBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              DateFormat('dd MMM yyyy').format(due),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isOverdue
                                    ? AppTheme.danger
                                    : AppTheme.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.record.recallReason} • ${item.appt.staffName}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textMuted,
                        ),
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
                                phone,
                                'Hello ${item.appt.customerName}, gentle reminder from ${store.businessName}: you are due for ${item.record.recallReason} on ${DateFormat('dd MMM yyyy').format(due)}. Reply to confirm your OPD slot!',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              icon: const Icon(Icons.event_available, size: 16),
                              label: const Text('Rebook'),
                              onPressed: () {
                                store.addAppointment(
                                  Appointment(
                                    id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                                    customerName: item.appt.customerName,
                                    serviceName: item.appt.serviceName,
                                    staffName: item.appt.staffName,
                                    dateTime: DateTime(
                                      due.year,
                                      due.month,
                                      due.day,
                                      17,
                                      0,
                                    ),
                                    durationMinutes: item.appt.durationMinutes,
                                    price: item.appt.price,
                                    visitType: VisitType.followUp,
                                    chiefComplaint: item.record.recallReason,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Follow-up OPD booked!'),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
