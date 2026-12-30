import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_theme.dart';
import '../../models/appointment.dart';
import '../../services/app_store.dart';

class CalendarScreen extends StatefulWidget {
  final AppStore store;
  final void Function(DateTime prefillDateTime, String staffName) onBookSlot;
  final void Function(Appointment appt) onReschedule;

  const CalendarScreen({
    super.key,
    required this.store,
    required this.onBookSlot,
    required this.onReschedule,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  String? _selectedDoctor;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final activeDoctors = store.staff.where((s) => s.isActive).toList();
    final doctorName =
        _selectedDoctor != null &&
            activeDoctors.any((d) => d.name == _selectedDoctor)
        ? _selectedDoctor!
        : (activeDoctors.isNotEmpty ? activeDoctors.first.name : 'Unassigned');

    final isClosed = store.isClosedDay(_selectedDay);
    final isOnLeave = store.isDoctorOnLeave(doctorName, _selectedDay);
    final morningSlots = store.generateSessionSlots(
      _selectedDay,
      isMorning: true,
      doctorName: doctorName,
    );
    final eveningSlots = store.generateSessionSlots(
      _selectedDay,
      isMorning: false,
      doctorName: doctorName,
    );
    final dayAppts = store.appointmentsForDay(_selectedDay);
    final doc = store.findDoctorByName(doctorName);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
      children: [
        Card(
          child: TableCalendar<Appointment>(
            firstDay: DateTime.now().subtract(const Duration(days: 60)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: (day) => store.appointmentsForDay(day),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            calendarStyle: const CalendarStyle(
              selectedDecoration: BoxDecoration(
                color: AppTheme.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.w700,
              ),
              markerDecoration: BoxDecoration(
                color: AppTheme.secondary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Text(
              'Doctor:',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: activeDoctors.any((d) => d.name == doctorName)
                    ? doctorName
                    : null,
                isDense: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
                items: activeDoctors
                    .map(
                      (d) =>
                          DropdownMenuItem(value: d.name, child: Text(d.name)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedDoctor = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (isClosed)
          const Card(
            color: AppTheme.warningBg,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.event_busy_outlined, color: AppTheme.warning),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Clinic weekly off. You can still use "New OPD" for an emergency slot.',
                      style: TextStyle(
                        color: AppTheme.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (isOnLeave)
          Card(
            color: AppTheme.dangerBg,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.beach_access_outlined,
                    color: AppTheme.danger,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$doctorName is marked on leave for ${DateFormat('MMM d').format(_selectedDay)}.',
                      style: const TextStyle(
                        color: AppTheme.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          _SlotGroup(
            title:
                'Morning OPD (${doc?.shiftStart ?? store.morningStart} – ${doc?.shiftEnd ?? store.morningEnd})',
            slots: morningSlots,
            doctorName: doctorName,
            store: store,
            onBookSlot: widget.onBookSlot,
          ),
          const SizedBox(height: 12),
          _SlotGroup(
            title:
                'Evening OPD (${doc?.eveningShiftStart ?? store.eveningStart} – ${doc?.eveningShiftEnd ?? store.eveningEnd})',
            slots: eveningSlots,
            doctorName: doctorName,
            store: store,
            onBookSlot: widget.onBookSlot,
          ),
        ],
        const SizedBox(height: 18),
        Text(
          'Schedule for ${DateFormat('EEE, MMM d').format(_selectedDay)}',
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (dayAppts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No appointments booked for this day yet.',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          )
        else
          ...dayAppts.map((appt) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryLight,
                  child: Text(
                    '#${appt.tokenNumber}',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                title: Text(
                  '${appt.customerName} — ${appt.serviceName}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${DateFormat('h:mm a').format(appt.dateTime)} (${appt.durationMinutes}m) • ${appt.staffName}\n${appt.status.label} • ${appt.visitType.label}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Reschedule',
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => widget.onReschedule(appt),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _SlotGroup extends StatelessWidget {
  final String title;
  final List<DateTime> slots;
  final String doctorName;
  final AppStore store;
  final void Function(DateTime, String) onBookSlot;

  const _SlotGroup({
    required this.title,
    required this.slots,
    required this.doctorName,
    required this.store,
    required this.onBookSlot,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (slots.isEmpty)
          const Text(
            'No slots available in this session.',
            style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots.map((slot) {
              final booked = store.isSlotBooked(slot, doctorName);
              return ActionChip(
                label: Text(
                  DateFormat('h:mm a').format(slot),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: booked ? AppTheme.danger : AppTheme.success,
                  ),
                ),
                backgroundColor: booked
                    ? AppTheme.dangerBg
                    : AppTheme.successBg,
                side: BorderSide(
                  color: booked
                      ? AppTheme.danger.withValues(alpha: 0.25)
                      : AppTheme.success.withValues(alpha: 0.25),
                ),
                onPressed: booked ? null : () => onBookSlot(slot, doctorName),
              );
            }).toList(),
          ),
      ],
    );
  }
}
