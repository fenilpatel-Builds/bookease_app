import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/contact_actions.dart';
import '../../models/appointment.dart';
import '../../services/app_store.dart';
import '../clinical/visit_clinical_sheet.dart';

class DashboardScreen extends StatefulWidget {
  final AppStore store;
  final void Function(Appointment appt) onReschedule;
  final void Function(Appointment appt) onEdit;
  final void Function(Appointment appt) onBookFollowUp;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onReschedule,
    required this.onEdit,
    required this.onBookFollowUp,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _filter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final str = store.s;
    final todayAll = store.appointmentsForDay(DateTime.now());
    final activeToday = todayAll
        .where(
          (a) =>
              a.status != AppointmentStatus.cancelled &&
              a.status != AppointmentStatus.noShow,
        )
        .length;

    final filtered = todayAll.where((a) {
      final matchesFilter = switch (_filter) {
        'Waiting' =>
          a.status == AppointmentStatus.waiting ||
              a.status == AppointmentStatus.inConsultation,
        'Upcoming' =>
          a.status == AppointmentStatus.confirmed ||
              a.status == AppointmentStatus.pending ||
              a.status == AppointmentStatus.rescheduled,
        'Completed' => a.status == AppointmentStatus.completed,
        'No-Show' => a.status == AppointmentStatus.noShow,
        _ => true,
      };
      final q = _search.trim().toLowerCase();
      final matchesSearch =
          q.isEmpty ||
          a.customerName.toLowerCase().contains(q) ||
          a.staffName.toLowerCase().contains(q) ||
          a.serviceName.toLowerCase().contains(q) ||
          '#${a.tokenNumber}'.contains(q);
      return matchesFilter && matchesSearch;
    }).toList();

    final activeDoctors = store.staff.where((s) => s.isActive).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final hPad = isWide ? (constraints.maxWidth - 680) / 2 : 16.0;

        return ListView(
          padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 92),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.businessName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${DateFormat('EEEE, MMM d').format(DateTime.now())} • ${store.subscriptionPlan}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            store.remindersEnabled
                                ? (store.sendDayBeforeReminder
                                      ? 'Dual Alerts ON (24h + ${store.reminderHoursBefore}h)'
                                      : 'Alerts ON (${store.reminderHoursBefore}h before)')
                                : 'Alerts OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        str.collected,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '₹${store.todayCollectedRevenue.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Est. ₹${store.todayRevenue.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: str.opdToday,
                    value: '$activeToday',
                    color: AppTheme.primary,
                    bg: AppTheme.primaryLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    label: str.waiting,
                    value: '${store.todayWaitingCount}',
                    color: AppTheme.warning,
                    bg: AppTheme.warningBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    label: str.done,
                    value: '${store.todayCompletedCount}',
                    color: AppTheme.success,
                    bg: AppTheme.successBg,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    label: str.noShow,
                    value: '${store.todayNoShowCount}',
                    color: AppTheme.danger,
                    bg: AppTheme.dangerBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (activeDoctors.isNotEmpty) ...[
              Text(
                str.liveQueue,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 74,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: activeDoctors.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final doc = activeDoctors[i];
                    final current = store.currentTokenForDoctor(doc.name);
                    final onLeave = doc.isOnLeave(DateTime.now());
                    return Container(
                      width: 215,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: onLeave ? AppTheme.danger : AppTheme.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: onLeave
                                ? AppTheme.dangerBg
                                : (current != null
                                      ? AppTheme.primaryLight
                                      : const Color(0xFFF1F5F9)),
                            child: Text(
                              onLeave
                                  ? 'OFF'
                                  : (current != null
                                        ? '#${current.tokenNumber}'
                                        : '—'),
                              style: TextStyle(
                                color: onLeave
                                    ? AppTheme.danger
                                    : AppTheme.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: onLeave ? 10 : 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  onLeave
                                      ? 'On leave today'
                                      : (current != null
                                            ? '${current.status.label}: ${current.customerName}'
                                            : 'Queue empty'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: str.searchHint,
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    [
                          ('All', str.filterAll),
                          ('Waiting', str.filterWaiting),
                          ('Upcoming', str.filterUpcoming),
                          ('Completed', str.filterCompleted),
                          ('No-Show', str.filterNoShow),
                        ]
                        .map(
                          (pair) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(pair.$2),
                              selected: _filter == pair.$1,
                              onSelected: (_) =>
                                  setState(() => _filter = pair.$1),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.event_note_outlined,
                        size: 36,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        todayAll.isEmpty
                            ? 'No OPD appointments booked for today.'
                            : 'No appointments match "$_filter".',
                        style: const TextStyle(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...filtered.map(
                (appt) => _AppointmentCard(
                  appt: appt,
                  store: store,
                  onReschedule: () => widget.onReschedule(appt),
                  onEdit: () => widget.onEdit(appt),
                  onBookFollowUp: () => widget.onBookFollowUp(appt),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appt;
  final AppStore store;
  final VoidCallback onReschedule;
  final VoidCallback onEdit;
  final VoidCallback onBookFollowUp;

  const _AppointmentCard({
    required this.appt,
    required this.store,
    required this.onReschedule,
    required this.onEdit,
    required this.onBookFollowUp,
  });

  (Color fg, Color bg) _statusColors(AppointmentStatus s) {
    switch (s) {
      case AppointmentStatus.completed:
        return (AppTheme.success, AppTheme.successBg);
      case AppointmentStatus.waiting:
        return (AppTheme.warning, AppTheme.warningBg);
      case AppointmentStatus.inConsultation:
        return (AppTheme.primary, AppTheme.primaryLight);
      case AppointmentStatus.noShow:
      case AppointmentStatus.cancelled:
        return (AppTheme.danger, AppTheme.dangerBg);
      case AppointmentStatus.rescheduled:
      case AppointmentStatus.confirmed:
      case AppointmentStatus.pending:
        return (AppTheme.info, AppTheme.infoBg);
    }
  }

  Widget? _nextStatusButton(BuildContext context) {
    final s = store.s;
    switch (appt.status) {
      case AppointmentStatus.pending:
      case AppointmentStatus.confirmed:
      case AppointmentStatus.rescheduled:
        return FilledButton.tonalIcon(
          icon: const Icon(Icons.login, size: 15),
          label: Text(s.checkIn),
          onPressed: () =>
              store.updateStatus(appt.id, AppointmentStatus.waiting),
        );
      case AppointmentStatus.waiting:
        return FilledButton.tonalIcon(
          icon: const Icon(Icons.medical_services_outlined, size: 15),
          label: Text(s.startVisit),
          onPressed: () =>
              store.updateStatus(appt.id, AppointmentStatus.inConsultation),
        );
      case AppointmentStatus.inConsultation:
        return FilledButton.icon(
          icon: const Icon(Icons.check_circle_outline, size: 15),
          label: Text(s.complete),
          onPressed: () {
            store.updateStatus(appt.id, AppointmentStatus.completed);
            onBookFollowUp();
          },
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusFg, statusBg) = _statusColors(appt.status);
    final patient = store.findPatientByName(appt.customerName);
    final phone = patient?.phone ?? '';
    final hasAllergy = patient != null && patient.allergies.trim().isNotEmpty;
    final timeStr = DateFormat('h:mm a').format(appt.dateTime);
    final nextBtn = _nextStatusButton(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '#${appt.tokenNumber}',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appt.customerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${appt.serviceName} • ${appt.staffName}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    appt.status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: statusFg,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  onSelected: (action) => _handleAction(context, action),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'clinical',
                      child: Text('Rx, Chart & Vitals'),
                    ),
                    PopupMenuItem(value: 'noShow', child: Text('Mark No-Show')),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'copy',
                      child: Text('Copy Reminder Text'),
                    ),
                    PopupMenuItem(
                      value: 'reschedule',
                      child: Text('Reschedule'),
                    ),
                    PopupMenuItem(value: 'edit', child: Text('Edit Details')),
                    PopupMenuItem(
                      value: 'cancelled',
                      child: Text('Cancel Appointment'),
                    ),
                  ],
                ),
              ],
            ),
            if (appt.chiefComplaint.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Complaint: ${appt.chiefComplaint}',
                style: const TextStyle(fontSize: 12.5),
              ),
            ],
            if (hasAllergy) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.dangerBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Alert: ${patient.allergies}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.danger,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.schedule, size: 14, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  '$timeStr (${appt.durationMinutes}m) • ${appt.visitType.label}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    final next = appt.paymentStatus == PaymentStatus.paid
                        ? PaymentStatus.pending
                        : PaymentStatus.paid;
                    store.updatePaymentStatus(appt.id, next);
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: appt.paymentStatus == PaymentStatus.paid
                          ? AppTheme.successBg
                          : AppTheme.warningBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '₹${appt.price.toStringAsFixed(0)} • ${appt.paymentStatus.label}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: appt.paymentStatus == PaymentStatus.paid
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ?nextBtn,
                OutlinedButton.icon(
                  icon: const Icon(Icons.description_outlined, size: 15),
                  label: Text(store.s.clinicalRx),
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) =>
                        VisitClinicalSheet(store: store, appt: appt),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.chat_outlined, size: 16),
                    label: Text(store.s.whatsapp),
                    onPressed: () => ContactActions.openWhatsApp(
                      context,
                      phone,
                      store.formatConfirmationMessage(appt),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: Text(store.s.call),
                    onPressed: () => ContactActions.callPatient(context, phone),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, String action) {
    switch (action) {
      case 'clinical':
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => VisitClinicalSheet(store: store, appt: appt),
        );
        break;
      case 'noShow':
        store.updateStatus(appt.id, AppointmentStatus.noShow);
        break;
      case 'cancelled':
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Cancel Appointment?'),
            content: Text(
              'Cancel token #${appt.tokenNumber} for ${appt.customerName}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Keep'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
                onPressed: () {
                  store.updateStatus(appt.id, AppointmentStatus.cancelled);
                  Navigator.pop(ctx);
                },
                child: const Text('Cancel Visit'),
              ),
            ],
          ),
        );
        break;
      case 'copy':
        Clipboard.setData(
          ClipboardData(text: store.formatConfirmationMessage(appt)),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder copied — paste in WhatsApp or SMS.'),
          ),
        );
        break;
      case 'reschedule':
        onReschedule();
        break;
      case 'edit':
        onEdit();
        break;
    }
  }
}
