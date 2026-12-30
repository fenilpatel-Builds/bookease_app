import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'core/theme/app_theme.dart';
import 'models/appointment.dart';
import 'models/customer.dart';
import 'screens/calendar/calendar_screen.dart';
import 'screens/customers/customers_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/staff/staff_screen.dart';
import 'services/app_store.dart';
import 'services/notification_service.dart';
import 'widgets/walk_in_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  final store = AppStore();
  await store.load();
  runApp(BookEaseApp(store: store));
}

class BookEaseApp extends StatelessWidget {
  final AppStore store;

  const BookEaseApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (_, _) => MaterialApp(
        title: 'BookEase Clinic',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: store.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: AnimatedSplashScreen(
          clinicName: store.businessName,
          nextScreen: MainShell(store: store),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final AppStore store;

  const MainShell({super.key, required this.store});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  AppStore get _store => widget.store;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final str = _store.s;
    final pages = [
      DashboardScreen(
        store: _store,
        onReschedule: _showRescheduleDialog,
        onEdit: (appt) => _showBookingSheet(existing: appt),
        onBookFollowUp: _showFollowUpDialog,
      ),
      CalendarScreen(
        store: _store,
        onBookSlot: (dateTime, staffName) => _showBookingSheet(
          initialDateTime: dateTime,
          initialStaff: staffName,
        ),
        onReschedule: _showRescheduleDialog,
      ),
      StaffScreen(store: _store),
      CustomersScreen(store: _store),
      SettingsScreen(store: _store),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.local_hospital, color: AppTheme.primary, size: 22),
            SizedBox(width: 8),
            Text('BookEase', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => WalkInSheet.show(context, _store),
            icon: const Icon(Icons.bolt, size: 18),
            label: const Text('Walk-in'),
          ),
          IconButton(
            tooltip: 'Reminder Settings',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: _showReminderSettings,
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(_selectedIndex),
          child: pages[_selectedIndex],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            label: str.navOpd,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            label: str.navSchedule,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medical_services_outlined),
            label: str.navDoctors,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            label: str.navPatients,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: str.navClinic,
          ),
        ],
      ),
      floatingActionButton: (_selectedIndex == 0 || _selectedIndex == 1)
          ? FloatingActionButton.extended(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              onPressed: () => _showBookingSheet(),
              icon: const Icon(Icons.add),
              label: Text(str.newOpd),
            )
          : null,
    );
  }

  void _showBookingSheet({
    DateTime? initialDateTime,
    String? initialStaff,
    Appointment? existing,
  }) {
    final existingPatient = existing != null
        ? _store.findPatientByName(existing.customerName)
        : null;
    final nameCtrl = TextEditingController(text: existing?.customerName ?? '');
    final phoneCtrl = TextEditingController(text: existingPatient?.phone ?? '');
    final complaintCtrl = TextEditingController(
      text: existing?.chiefComplaint ?? '',
    );

    var selectedService = _store.services.firstWhere(
      (s) => s.name == existing?.serviceName,
      orElse: () => _store.services.first,
    );
    final activeDoctors = _store.staff.where((s) => s.isActive).toList();
    var selectedDoctor =
        existing?.staffName ??
        initialStaff ??
        (activeDoctors.isNotEmpty ? activeDoctors.first.name : 'Unassigned');
    var selectedVisitType = existing?.visitType ?? VisitType.newVisit;
    var selectedPayment = existing?.paymentStatus ?? PaymentStatus.pending;
    var repeatSessions = 1;
    var repeatIntervalDays = 7;
    var selectedDateTime =
        existing?.dateTime ??
        initialDateTime ??
        DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          17,
          0,
        );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final hasOverlap = _store.isSlotBooked(
            selectedDateTime,
            selectedDoctor,
            durationMinutes: selectedService.durationMinutes,
            excludeAppointmentId: existing?.id,
          );

          return Padding(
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
                        ? 'New OPD Appointment'
                        : 'Edit Appointment',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Autocomplete<Customer>(
                    initialValue: TextEditingValue(text: nameCtrl.text),
                    displayStringForOption: (c) => c.name,
                    optionsBuilder: (textValue) {
                      final q = textValue.text.trim().toLowerCase();
                      if (q.isEmpty) return const Iterable<Customer>.empty();
                      return _store.customers.where(
                        (c) =>
                            c.name.toLowerCase().contains(q) ||
                            c.phone.toLowerCase().contains(q),
                      );
                    },
                    onSelected: (selected) {
                      nameCtrl.text = selected.name;
                      phoneCtrl.text = selected.phone;
                    },
                    fieldViewBuilder: (_, textCtrl, focusNode, _) {
                      textCtrl.addListener(() => nameCtrl.text = textCtrl.text);
                      return TextField(
                        controller: textCtrl,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                          labelText: 'Patient Name (auto-suggests existing)',
                        ),
                      );
                    },
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number (for WhatsApp/Call)',
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: complaintCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Chief Complaint / Reason (Optional)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<VisitType>(
                    initialValue: selectedVisitType,
                    decoration: const InputDecoration(labelText: 'Visit Type'),
                    items: VisitType.values
                        .map(
                          (v) =>
                              DropdownMenuItem(value: v, child: Text(v.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedVisitType = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField(
                    initialValue: selectedService,
                    decoration: const InputDecoration(
                      labelText: 'Treatment / Service',
                    ),
                    items: _store.services
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(
                              '${s.name} (${s.durationMinutes}m • ₹${s.price.toStringAsFixed(0)})',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedService = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue:
                        activeDoctors.any((d) => d.name == selectedDoctor)
                        ? selectedDoctor
                        : (activeDoctors.isNotEmpty
                              ? activeDoctors.first.name
                              : null),
                    decoration: const InputDecoration(labelText: 'Doctor'),
                    items: activeDoctors
                        .map(
                          (d) => DropdownMenuItem(
                            value: d.name,
                            child: Text(d.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedDoctor = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<PaymentStatus>(
                    initialValue: selectedPayment,
                    decoration: const InputDecoration(
                      labelText: 'Payment Status',
                    ),
                    items: PaymentStatus.values
                        .map(
                          (p) =>
                              DropdownMenuItem(value: p, child: Text(p.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => selectedPayment = v);
                    },
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: repeatSessions,
                            decoration: const InputDecoration(
                              labelText: 'Sessions',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 1,
                                child: Text('1 visit'),
                              ),
                              DropdownMenuItem(
                                value: 3,
                                child: Text('3 sessions'),
                              ),
                              DropdownMenuItem(
                                value: 4,
                                child: Text('4 sessions'),
                              ),
                              DropdownMenuItem(
                                value: 8,
                                child: Text('8 sessions'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => repeatSessions = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: repeatIntervalDays,
                            decoration: const InputDecoration(
                              labelText: 'Repeat',
                            ),
                            items: const [
                              DropdownMenuItem(value: 7, child: Text('Weekly')),
                              DropdownMenuItem(
                                value: 14,
                                child: Text('Every 2 wks'),
                              ),
                              DropdownMenuItem(
                                value: 30,
                                child: Text('Monthly'),
                              ),
                            ],
                            onChanged: repeatSessions > 1
                                ? (v) {
                                    if (v != null) {
                                      setSheetState(
                                        () => repeatIntervalDays = v,
                                      );
                                    }
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      DateFormat(
                        'EEE, MMM d • h:mm a',
                      ).format(selectedDateTime),
                    ),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDateTime,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date == null || !ctx.mounted) return;
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                      );
                      if (time == null) return;
                      setSheetState(() {
                        selectedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    },
                  ),
                  if (hasOverlap) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.warningBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        selectedVisitType == VisitType.emergency
                            ? 'Overlaps an existing slot — allowed as Emergency squeeze-in.'
                            : 'Warning: overlaps another appointment or leave/break for $selectedDoctor.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.warning,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      if (existing == null) {
                        final base = Appointment(
                          id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                          customerName: nameCtrl.text.trim(),
                          serviceName: selectedService.name,
                          staffName: selectedDoctor,
                          dateTime: selectedDateTime,
                          durationMinutes: selectedService.durationMinutes,
                          price: selectedService.price,
                          visitType: selectedVisitType,
                          chiefComplaint: complaintCtrl.text.trim(),
                          paymentStatus: selectedPayment,
                        );
                        if (repeatSessions > 1) {
                          _store.addRecurringAppointments(
                            base,
                            sessions: repeatSessions,
                            intervalDays: repeatIntervalDays,
                            phone: phoneCtrl.text.trim(),
                          );
                        } else {
                          _store.addAppointment(
                            base,
                            phone: phoneCtrl.text.trim(),
                          );
                        }
                      } else {
                        _store.updateAppointment(
                          existing.copyWith(
                            customerName: nameCtrl.text.trim(),
                            serviceName: selectedService.name,
                            staffName: selectedDoctor,
                            dateTime: selectedDateTime,
                            durationMinutes: selectedService.durationMinutes,
                            price: selectedService.price,
                            visitType: selectedVisitType,
                            chiefComplaint: complaintCtrl.text.trim(),
                            paymentStatus: selectedPayment,
                          ),
                        );
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(
                      existing == null
                          ? (repeatSessions > 1
                                ? 'Book $repeatSessions Sessions'
                                : 'Confirm Booking')
                          : 'Save Changes',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showFollowUpDialog(Appointment completedAppt) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Book Follow-up?'),
        content: Text(
          'Schedule a follow-up visit for ${completedAppt.customerName} with ${completedAppt.staffName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _store.addAppointment(
                Appointment(
                  id: 'a_${DateTime.now().millisecondsSinceEpoch}',
                  customerName: completedAppt.customerName,
                  serviceName: completedAppt.serviceName,
                  staffName: completedAppt.staffName,
                  dateTime: completedAppt.dateTime.add(const Duration(days: 7)),
                  durationMinutes: completedAppt.durationMinutes,
                  price: completedAppt.price,
                  visitType: VisitType.followUp,
                  chiefComplaint: 'Follow-up visit',
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Follow-up scheduled for +7 days.'),
                ),
              );
            },
            child: const Text('+7 Days'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showBookingSheet(
                initialDateTime: completedAppt.dateTime.add(
                  const Duration(days: 14),
                ),
                initialStaff: completedAppt.staffName,
              );
            },
            child: const Text('Pick Date'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRescheduleDialog(Appointment appt) async {
    final date = await showDatePicker(
      context: context,
      initialDate: appt.dateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(appt.dateTime),
    );
    if (time == null) return;
    _store.rescheduleAppointment(
      appt.id,
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  void _showReminderSettings() {
    var enabled = _store.remindersEnabled;
    var dayBefore = _store.sendDayBeforeReminder;
    var hours = _store.reminderHoursBefore;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('No-Show Reminder Alerts'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable Reminders'),
                value: enabled,
                onChanged: (v) => setDlgState(() => enabled = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('24h Advance Reminder'),
                subtitle: const Text('Helps reduce next-day no-shows'),
                value: dayBefore,
                onChanged: enabled
                    ? (v) => setDlgState(() => dayBefore = v)
                    : null,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: hours,
                decoration: const InputDecoration(
                  labelText: 'Second reminder before visit',
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 hour before')),
                  DropdownMenuItem(value: 2, child: Text('2 hours before')),
                  DropdownMenuItem(value: 4, child: Text('4 hours before')),
                ],
                onChanged: enabled
                    ? (v) {
                        if (v != null) setDlgState(() => hours = v);
                      }
                    : null,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                _store.updateReminders(enabled, hours, dayBefore: dayBefore);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
