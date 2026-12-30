import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/appointment.dart';
import '../../services/app_store.dart';

class ReportsScreen extends StatefulWidget {
  final AppStore store;

  const ReportsScreen({super.key, required this.store});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _range = 'Month'; // Today, Week, Month, All

  List<Appointment> _filteredAppointments() {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    return widget.store.appointments.where((a) {
      switch (_range) {
        case 'Today':
          return a.dateTime.year == now.year &&
              a.dateTime.month == now.month &&
              a.dateTime.day == now.day;
        case 'Week':
          return !a.dateTime.isBefore(
            startOfToday.subtract(const Duration(days: 6)),
          );
        case 'Month':
          return a.dateTime.year == now.year && a.dateTime.month == now.month;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filteredAppointments();
    final valid = list
        .where(
          (a) =>
              a.status != AppointmentStatus.cancelled &&
              a.status != AppointmentStatus.noShow,
        )
        .toList();
    final collected = valid
        .where((a) => a.paymentStatus == PaymentStatus.paid)
        .fold(0.0, (s, a) => s + a.price);
    final pending = valid
        .where((a) => a.paymentStatus != PaymentStatus.paid)
        .fold(0.0, (s, a) => s + a.price);
    final noShows = list
        .where((a) => a.status == AppointmentStatus.noShow)
        .length;
    final newCount = valid
        .where((a) => a.visitType == VisitType.newVisit)
        .length;
    final followUpCount = valid
        .where((a) => a.visitType == VisitType.followUp)
        .length;
    final noShowRate = list.isEmpty ? 0.0 : (noShows / list.length) * 100;

    final serviceCounts = <String, int>{};
    for (final a in valid) {
      serviceCounts[a.serviceName] = (serviceCounts[a.serviceName] ?? 0) + 1;
    }
    final topServices = serviceCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Revenue & OPD Reports',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.download_outlined),
            onPressed: () async {
              await widget.store.exportCsvFile(list);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('CSV report ready to share.')),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Today', 'Week', 'Month', 'All']
                  .map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(r),
                        selected: _range == r,
                        onSelected: (_) => setState(() => _range = r),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ReportKpi(
                  label: 'Collected Revenue',
                  value: '₹${collected.toStringAsFixed(0)}',
                  color: AppTheme.success,
                  bg: AppTheme.successBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReportKpi(
                  label: 'Pending Dues',
                  value: '₹${pending.toStringAsFixed(0)}',
                  color: AppTheme.warning,
                  bg: AppTheme.warningBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ReportKpi(
                  label: 'Total Seen / Booked',
                  value: '${valid.length}',
                  color: AppTheme.primary,
                  bg: AppTheme.primaryLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReportKpi(
                  label: 'No-Show Rate',
                  value: '${noShowRate.toStringAsFixed(1)}%',
                  color: AppTheme.danger,
                  bg: AppTheme.dangerBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniLabel('New Visits', '$newCount'),
                  _MiniLabel('Follow-ups', '$followUpCount'),
                  _MiniLabel('No-Shows', '$noShows'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Top Treatments',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (topServices.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No treatments recorded in this period.'),
              ),
            )
          else
            ...topServices
                .take(6)
                .map(
                  (e) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        e.key,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Chip(label: Text('${e.value} visit(s)')),
                    ),
                  ),
                ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              await widget.store.exportCsvFile(list);
            },
            icon: const Icon(Icons.share_outlined),
            label: Text(
              'Export $_range Report (${DateFormat('MMM y').format(DateTime.now())}) CSV',
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _ReportKpi({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniLabel extends StatelessWidget {
  final String title;
  final String count;
  const _MiniLabel(this.title, this.count);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
