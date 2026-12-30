import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/l10n/app_strings.dart';
import '../models/appointment.dart';
import '../models/clinical_models.dart';
import '../models/customer.dart';
import '../models/service_item.dart';
import '../models/staff_member.dart';
import 'notification_service.dart';

class AppStore extends ChangeNotifier {
  static const String _storageKey = 'bookease_clinic_data_v3';

  bool isLoaded = false;
  bool isDarkMode = false;
  String languageCode = 'en'; // 'en', 'gu', 'hi'

  bool remindersEnabled = true;
  bool sendDayBeforeReminder = true;
  int reminderHoursBefore = 2;
  String reminderWebhookUrl = '';

  String businessName = 'SmileCare Clinic & Dental';
  String businessCategory = 'Dental & General Clinic';
  String clinicAddress = 'C.G. Road, Ahmedabad';
  String subscriptionPlan = 'Pro';

  String morningStart = '09:30';
  String morningEnd = '13:30';
  String eveningStart = '17:00';
  String eveningEnd = '21:00';
  int closedWeekday = DateTime.sunday;

  final List<ServiceItem> services = [];
  final List<StaffMember> staff = [];
  final List<Customer> customers = [];
  final List<Appointment> appointments = [];
  final Map<String, ClinicalRecord> clinicalRecords = {};
  final List<ExpenseEntry> expenses = [];

  AppStrings get s => AppStrings(languageCode);

  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime _todayAt(int hour, int minute) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        _applyMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedDefaults();
        await _save();
      }
    } else {
      _seedDefaults();
      await _save();
    }

    isLoaded = true;
    await _resyncAllReminders();
    notifyListeners();
  }

  void _applyMap(Map<String, dynamic> map) {
    isDarkMode = (map['isDarkMode'] ?? false) as bool;
    languageCode = (map['languageCode'] ?? 'en') as String;
    remindersEnabled = (map['remindersEnabled'] ?? true) as bool;
    sendDayBeforeReminder = (map['sendDayBeforeReminder'] ?? true) as bool;
    reminderHoursBefore = (map['reminderHoursBefore'] ?? 2) as int;
    reminderWebhookUrl = (map['reminderWebhookUrl'] ?? '') as String;
    businessName =
        (map['businessName'] ?? 'SmileCare Clinic & Dental') as String;
    businessCategory =
        (map['businessCategory'] ?? 'Dental & General Clinic') as String;
    clinicAddress = (map['clinicAddress'] ?? 'C.G. Road, Ahmedabad') as String;
    subscriptionPlan = (map['subscriptionPlan'] ?? 'Pro') as String;
    morningStart = (map['morningStart'] ?? '09:30') as String;
    morningEnd = (map['morningEnd'] ?? '13:30') as String;
    eveningStart = (map['eveningStart'] ?? '17:00') as String;
    eveningEnd = (map['eveningEnd'] ?? '21:00') as String;
    closedWeekday = (map['closedWeekday'] ?? DateTime.sunday) as int;

    final savedServices = map['services'] as List<dynamic>? ?? [];
    services.clear();
    if (savedServices.isNotEmpty) {
      services.addAll(
        savedServices.map((e) {
          final m = e as Map<String, dynamic>;
          return ServiceItem(
            id: m['id'] as String,
            name: m['name'] as String,
            durationMinutes: (m['durationMinutes'] ?? 30) as int,
            price: (m['price'] as num).toDouble(),
          );
        }),
      );
    } else {
      _seedDefaultServices();
    }

    staff
      ..clear()
      ..addAll(
        (map['staff'] as List<dynamic>? ?? []).map((e) {
          final m = e as Map<String, dynamic>;
          return StaffMember(
            id: m['id'] as String,
            name: m['name'] as String,
            role: (m['role'] ?? 'Doctor') as String,
            consultationFee: (m['consultationFee'] as num?)?.toDouble() ?? 500,
            shiftStart: (m['shiftStart'] ?? '09:30') as String,
            shiftEnd: (m['shiftEnd'] ?? '13:30') as String,
            eveningShiftStart: (m['eveningShiftStart'] ?? '17:00') as String,
            eveningShiftEnd: (m['eveningShiftEnd'] ?? '21:00') as String,
            breakStart: (m['breakStart'] ?? '13:30') as String,
            breakEnd: (m['breakEnd'] ?? '17:00') as String,
            leaveDates: (m['leaveDates'] as List<dynamic>? ?? [])
                .map((d) => d.toString())
                .toList(),
            isActive: (m['isActive'] ?? true) as bool,
          );
        }),
      );

    customers
      ..clear()
      ..addAll(
        (map['customers'] as List<dynamic>? ?? []).map((e) {
          final m = e as Map<String, dynamic>;
          return Customer(
            id: m['id'] as String,
            patientCode: (m['patientCode'] ?? '') as String,
            name: m['name'] as String,
            phone: (m['phone'] ?? '') as String,
            email: (m['email'] ?? '') as String,
            age: m['age'] as int?,
            gender: (m['gender'] ?? '') as String,
            allergies: (m['allergies'] ?? '') as String,
            notes: (m['notes'] ?? '') as String,
          );
        }),
      );

    appointments
      ..clear()
      ..addAll(
        (map['appointments'] as List<dynamic>? ?? []).map((e) {
          final m = e as Map<String, dynamic>;
          return Appointment(
            id: m['id'] as String,
            tokenNumber: (m['tokenNumber'] ?? 1) as int,
            customerName: m['customerName'] as String,
            serviceName: m['serviceName'] as String,
            staffName: m['staffName'] as String,
            dateTime: DateTime.parse(m['dateTime'] as String),
            durationMinutes: (m['durationMinutes'] ?? 30) as int,
            price: (m['price'] as num).toDouble(),
            visitType: VisitType.values.firstWhere(
              (v) => v.name == m['visitType'],
              orElse: () => VisitType.newVisit,
            ),
            chiefComplaint: (m['chiefComplaint'] ?? '') as String,
            paymentStatus: PaymentStatus.values.firstWhere(
              (p) => p.name == m['paymentStatus'],
              orElse: () => PaymentStatus.pending,
            ),
            status: AppointmentStatus.values.firstWhere(
              (s) => s.name == m['status'],
              orElse: () => AppointmentStatus.confirmed,
            ),
          );
        }),
      );

    clinicalRecords.clear();
    final savedRecords = map['clinicalRecords'] as Map<String, dynamic>? ?? {};
    for (final entry in savedRecords.entries) {
      if (entry.value is Map<String, dynamic>) {
        clinicalRecords[entry.key] = ClinicalRecord.fromMap(
          entry.value as Map<String, dynamic>,
        );
      }
    }

    expenses
      ..clear()
      ..addAll(
        (map['expenses'] as List<dynamic>? ?? []).map(
          (e) => ExpenseEntry.fromMap(e as Map<String, dynamic>),
        ),
      );
  }

  void _seedDefaultServices() {
    services
      ..clear()
      ..addAll(const [
        ServiceItem(
          id: 's1',
          name: 'General Consultation',
          durationMinutes: 15,
          price: 400,
        ),
        ServiceItem(
          id: 's2',
          name: 'Dental Check-up & Scaling',
          durationMinutes: 30,
          price: 800,
        ),
        ServiceItem(
          id: 's3',
          name: 'Root Canal / Follow-up',
          durationMinutes: 45,
          price: 1500,
        ),
        ServiceItem(
          id: 's4',
          name: 'Tooth Extraction',
          durationMinutes: 60,
          price: 1200,
        ),
        ServiceItem(
          id: 's5',
          name: 'Emergency Slot',
          durationMinutes: 20,
          price: 600,
        ),
      ]);
  }

  void _seedDefaults() {
    _seedDefaultServices();
    staff
      ..clear()
      ..addAll([
        StaffMember(
          id: 'dr1',
          name: 'Dr. Riya Sharma',
          role: 'BDS • Dental Surgeon',
          consultationFee: 500,
        ),
        StaffMember(
          id: 'dr2',
          name: 'Dr. Dev Patel',
          role: 'MBBS • General Physician',
          consultationFee: 400,
          shiftStart: '10:00',
          shiftEnd: '13:30',
          eveningShiftStart: '17:30',
          eveningShiftEnd: '21:00',
        ),
      ]);

    customers
      ..clear()
      ..addAll([
        Customer(
          id: 'p1',
          patientCode: 'PT-101',
          name: 'Aarav Shah',
          phone: '+91 98765 43210',
          email: 'aarav@example.com',
          age: 29,
          gender: 'Male',
          allergies: 'Penicillin allergy',
          notes: 'Prefers evening OPD slots.',
        ),
        Customer(
          id: 'p2',
          patientCode: 'PT-102',
          name: 'Meera Patel',
          phone: '+91 98250 11223',
          email: 'meera@example.com',
          age: 34,
          gender: 'Female',
          allergies: '',
          notes: 'Follow-up after scaling.',
        ),
      ]);

    appointments
      ..clear()
      ..addAll([
        Appointment(
          id: 'a1',
          tokenNumber: 1,
          customerName: 'Aarav Shah',
          serviceName: 'Dental Check-up & Scaling',
          staffName: 'Dr. Riya Sharma',
          dateTime: _todayAt(10, 0),
          durationMinutes: 30,
          price: 800,
          visitType: VisitType.newVisit,
          chiefComplaint: 'Sensitivity in lower molar',
          paymentStatus: PaymentStatus.pending,
          status: AppointmentStatus.waiting,
        ),
        Appointment(
          id: 'a2',
          tokenNumber: 1,
          customerName: 'Meera Patel',
          serviceName: 'General Consultation',
          staffName: 'Dr. Dev Patel',
          dateTime: _todayAt(11, 0),
          durationMinutes: 15,
          price: 400,
          visitType: VisitType.followUp,
          chiefComplaint: 'Routine BP check',
          paymentStatus: PaymentStatus.paid,
          status: AppointmentStatus.confirmed,
        ),
      ]);

    expenses
      ..clear()
      ..add(
        ExpenseEntry(
          id: 'e1',
          title: 'Disposable gloves & masks',
          category: 'Consumables',
          amount: 450,
          date: DateTime.now(),
          paymentMode: 'UPI',
        ),
      );
  }

  Map<String, dynamic> _toMap() {
    return {
      'isDarkMode': isDarkMode,
      'languageCode': languageCode,
      'remindersEnabled': remindersEnabled,
      'sendDayBeforeReminder': sendDayBeforeReminder,
      'reminderHoursBefore': reminderHoursBefore,
      'reminderWebhookUrl': reminderWebhookUrl,
      'businessName': businessName,
      'businessCategory': businessCategory,
      'clinicAddress': clinicAddress,
      'subscriptionPlan': subscriptionPlan,
      'morningStart': morningStart,
      'morningEnd': morningEnd,
      'eveningStart': eveningStart,
      'eveningEnd': eveningEnd,
      'closedWeekday': closedWeekday,
      'services': services
          .map(
            (s) => {
              'id': s.id,
              'name': s.name,
              'durationMinutes': s.durationMinutes,
              'price': s.price,
            },
          )
          .toList(),
      'staff': staff
          .map(
            (s) => {
              'id': s.id,
              'name': s.name,
              'role': s.role,
              'consultationFee': s.consultationFee,
              'shiftStart': s.shiftStart,
              'shiftEnd': s.shiftEnd,
              'eveningShiftStart': s.eveningShiftStart,
              'eveningShiftEnd': s.eveningShiftEnd,
              'breakStart': s.breakStart,
              'breakEnd': s.breakEnd,
              'leaveDates': s.leaveDates,
              'isActive': s.isActive,
            },
          )
          .toList(),
      'customers': customers
          .map(
            (c) => {
              'id': c.id,
              'patientCode': c.patientCode,
              'name': c.name,
              'phone': c.phone,
              'email': c.email,
              'age': c.age,
              'gender': c.gender,
              'allergies': c.allergies,
              'notes': c.notes,
            },
          )
          .toList(),
      'appointments': appointments
          .map(
            (a) => {
              'id': a.id,
              'tokenNumber': a.tokenNumber,
              'customerName': a.customerName,
              'serviceName': a.serviceName,
              'staffName': a.staffName,
              'dateTime': a.dateTime.toIso8601String(),
              'durationMinutes': a.durationMinutes,
              'price': a.price,
              'visitType': a.visitType.name,
              'chiefComplaint': a.chiefComplaint,
              'paymentStatus': a.paymentStatus.name,
              'status': a.status.name,
            },
          )
          .toList(),
      'clinicalRecords': clinicalRecords.map((k, v) => MapEntry(k, v.toMap())),
      'expenses': expenses.map((e) => e.toMap()).toList(),
    };
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_toMap()));
  }

  Future<void> _resyncAllReminders() async {
    await NotificationService.instance.cancelAll();
    if (!remindersEnabled) return;
    for (final appt in appointments) {
      await NotificationService.instance.scheduleReminder(
        appointment: appt,
        hoursBefore: reminderHoursBefore,
        sendDayBefore: sendDayBeforeReminder,
      );
    }
  }

  Future<void> _notifyWebhook(Appointment appt, String event) async {
    final url = reminderWebhookUrl.trim();
    if (url.isEmpty) return;
    final patient = findPatientByName(appt.customerName);
    try {
      await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'event': event,
          'clinicName': businessName,
          'clinicAddress': clinicAddress,
          'appointmentId': appt.id,
          'tokenNumber': appt.tokenNumber,
          'patientName': appt.customerName,
          'patientPhone': patient?.phone ?? '',
          'doctorName': appt.staffName,
          'serviceName': appt.serviceName,
          'dateTime': appt.dateTime.toIso8601String(),
          'price': appt.price,
          'status': appt.status.name,
          'message': formatConfirmationMessage(appt),
        }),
      );
    } catch (_) {}
  }

  // ---- Clinical Records, Recall & Expenses ----

  ClinicalRecord recordFor(String appointmentId) =>
      clinicalRecords[appointmentId] ??
      ClinicalRecord(appointmentId: appointmentId);

  void saveClinicalRecord(ClinicalRecord record) {
    clinicalRecords[record.appointmentId] = record;
    _save();
    notifyListeners();
  }

  List<({Appointment appt, ClinicalRecord record})> get pendingRecalls {
    final items = <({Appointment appt, ClinicalRecord record})>[];
    for (final entry in clinicalRecords.entries) {
      if (entry.value.recallDate == null) continue;
      try {
        final appt = appointments.firstWhere((a) => a.id == entry.key);
        items.add((appt: appt, record: entry.value));
      } catch (_) {}
    }
    items.sort((a, b) => a.record.recallDate!.compareTo(b.record.recallDate!));
    return items;
  }

  void addExpense(ExpenseEntry entry) {
    expenses.insert(0, entry);
    _save();
    notifyListeners();
  }

  void deleteExpense(String id) {
    expenses.removeWhere((e) => e.id == id);
    _save();
    notifyListeners();
  }

  double get todayExpensesTotal {
    final now = DateTime.now();
    return expenses
        .where(
          (e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get totalExpensesAll => expenses.fold(0.0, (s, e) => s + e.amount);

  double get totalCollectedAll => appointments
      .where(
        (a) =>
            a.paymentStatus == PaymentStatus.paid &&
            a.status != AppointmentStatus.cancelled,
      )
      .fold(0.0, (s, a) => s + a.price);

  // ---- Appearance & Language ----

  void toggleDarkMode(bool value) {
    isDarkMode = value;
    _save();
    notifyListeners();
  }

  void setLanguage(String code) {
    languageCode = code;
    _save();
    notifyListeners();
  }

  void updateWebhookUrl(String url) {
    reminderWebhookUrl = url.trim();
    _save();
    notifyListeners();
  }

  // ---- Scheduling & Doctor Leave/Breaks ----

  bool isClosedDay(DateTime day) => day.weekday == closedWeekday;

  StaffMember? findDoctorByName(String name) {
    try {
      return staff.firstWhere((d) => d.name == name);
    } catch (_) {
      return null;
    }
  }

  bool isDoctorOnLeave(String doctorName, DateTime day) {
    final doc = findDoctorByName(doctorName);
    return doc != null && doc.isOnLeave(day);
  }

  void toggleDoctorLeaveDate(String doctorId, DateTime day) {
    final idx = staff.indexWhere((s) => s.id == doctorId);
    if (idx == -1) return;
    final key = dateKey(day);
    final list = staff[idx].leaveDates;
    if (list.contains(key)) {
      list.remove(key);
    } else {
      list.add(key);
      list.sort();
    }
    _save();
    notifyListeners();
  }

  int _parseMinutes(String hhmm, int fallbackMinutes) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return fallbackMinutes;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null) return fallbackMinutes;
    return (h.clamp(0, 23) * 60) + m.clamp(0, 59);
  }

  bool _isInBreak(DateTime slotStart, StaffMember? doc) {
    if (doc == null) return false;
    final bStart = _parseMinutes(doc.breakStart, 13 * 60 + 30);
    final bEnd = _parseMinutes(doc.breakEnd, 17 * 60);
    if (bEnd <= bStart) return false;
    final m = slotStart.hour * 60 + slotStart.minute;
    return m >= bStart && m < bEnd;
  }

  int nextTokenFor(DateTime day, String staffName) {
    final sameDayDoctor = appointments.where(
      (a) =>
          a.staffName == staffName &&
          a.dateTime.year == day.year &&
          a.dateTime.month == day.month &&
          a.dateTime.day == day.day,
    );
    if (sameDayDoctor.isEmpty) return 1;
    final maxToken = sameDayDoctor
        .map((a) => a.tokenNumber)
        .reduce((a, b) => a > b ? a : b);
    return maxToken + 1;
  }

  List<Appointment> appointmentsForDay(DateTime day) {
    return appointments
        .where(
          (a) =>
              a.dateTime.year == day.year &&
              a.dateTime.month == day.month &&
              a.dateTime.day == day.day,
        )
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  bool isSlotBooked(
    DateTime slotStart,
    String staffName, {
    int durationMinutes = 30,
    String? excludeAppointmentId,
  }) {
    final doc = findDoctorByName(staffName);
    if (doc != null && doc.isOnLeave(slotStart)) return true;
    if (_isInBreak(slotStart, doc)) return true;

    final slotEnd = slotStart.add(Duration(minutes: durationMinutes));
    return appointments.any((a) {
      if (excludeAppointmentId != null && a.id == excludeAppointmentId) {
        return false;
      }
      if (a.status == AppointmentStatus.cancelled ||
          a.status == AppointmentStatus.noShow) {
        return false;
      }
      if (a.staffName != staffName) return false;
      return slotStart.isBefore(a.endTime) && slotEnd.isAfter(a.dateTime);
    });
  }

  List<DateTime> generateSessionSlots(
    DateTime day, {
    required bool isMorning,
    String? doctorName,
    int stepMinutes = 30,
  }) {
    if (isClosedDay(day)) return [];
    final doc = doctorName != null ? findDoctorByName(doctorName) : null;
    if (doc != null && doc.isOnLeave(day)) return [];

    final startMins = isMorning
        ? _parseMinutes(doc?.shiftStart ?? morningStart, 9 * 60 + 30)
        : _parseMinutes(doc?.eveningShiftStart ?? eveningStart, 17 * 60);
    final endMins = isMorning
        ? _parseMinutes(doc?.shiftEnd ?? morningEnd, 13 * 60 + 30)
        : _parseMinutes(doc?.eveningShiftEnd ?? eveningEnd, 21 * 60);

    final slots = <DateTime>[];
    for (int m = startMins; m + stepMinutes <= endMins; m += stepMinutes) {
      final candidate = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
      if (!_isInBreak(candidate, doc)) {
        slots.add(candidate);
      }
    }
    return slots;
  }

  // ---- Patient Helpers ----

  String _nextPatientCode() => 'PT-${101 + customers.length}';

  Customer? findPatientByName(String name) {
    final target = name.trim().toLowerCase();
    try {
      return customers.firstWhere((c) => c.name.trim().toLowerCase() == target);
    } catch (_) {
      return null;
    }
  }

  List<Appointment> historyForPatient(String name) {
    final target = name.trim().toLowerCase();
    return appointments
        .where((a) => a.customerName.trim().toLowerCase() == target)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  int visitCountForCustomer(String name) => appointments
      .where(
        (a) =>
            a.customerName.toLowerCase() == name.toLowerCase() &&
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.noShow,
      )
      .length;

  double totalSpentForPatient(String name) => appointments
      .where(
        (a) =>
            a.customerName.toLowerCase() == name.toLowerCase() &&
            a.paymentStatus == PaymentStatus.paid &&
            a.status != AppointmentStatus.cancelled,
      )
      .fold(0.0, (sum, a) => sum + a.price);

  double pendingDuesForPatient(String name) => appointments
      .where(
        (a) =>
            a.customerName.toLowerCase() == name.toLowerCase() &&
            a.paymentStatus != PaymentStatus.paid &&
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.noShow,
      )
      .fold(0.0, (sum, a) => sum + a.price);

  // ---- CRUD Actions ----

  void addAppointment(Appointment appt, {String phone = ''}) {
    final withToken = appt.copyWith(
      tokenNumber: nextTokenFor(appt.dateTime, appt.staffName),
    );
    appointments.add(withToken);

    if (findPatientByName(withToken.customerName) == null) {
      customers.add(
        Customer(
          id: 'p_${DateTime.now().microsecondsSinceEpoch}',
          patientCode: _nextPatientCode(),
          name: withToken.customerName,
          phone: phone.trim().isEmpty ? 'Not added' : phone.trim(),
        ),
      );
    }

    if (remindersEnabled) {
      NotificationService.instance.scheduleReminder(
        appointment: withToken,
        hoursBefore: reminderHoursBefore,
        sendDayBefore: sendDayBeforeReminder,
      );
    }
    _notifyWebhook(withToken, 'created');
    _save();
    notifyListeners();
  }

  void addRecurringAppointments(
    Appointment base, {
    required int sessions,
    required int intervalDays,
    String phone = '',
  }) {
    for (int i = 0; i < sessions; i++) {
      final dt = base.dateTime.add(Duration(days: intervalDays * i));
      final item = base.copyWith(
        dateTime: dt,
        visitType: i == 0 ? base.visitType : VisitType.followUp,
      );
      addAppointment(
        Appointment(
          id: 'a_${DateTime.now().microsecondsSinceEpoch}_$i',
          customerName: item.customerName,
          serviceName: item.serviceName,
          staffName: item.staffName,
          dateTime: item.dateTime,
          durationMinutes: item.durationMinutes,
          price: item.price,
          visitType: item.visitType,
          chiefComplaint: i == 0
              ? item.chiefComplaint
              : '${item.chiefComplaint} (Session ${i + 1}/$sessions)'.trim(),
          paymentStatus: item.paymentStatus,
        ),
        phone: phone,
      );
    }
  }

  void updateAppointment(Appointment updated) {
    final index = appointments.indexWhere((a) => a.id == updated.id);
    if (index == -1) return;
    appointments[index] = updated;
    if (remindersEnabled) {
      NotificationService.instance.scheduleReminder(
        appointment: updated,
        hoursBefore: reminderHoursBefore,
        sendDayBefore: sendDayBeforeReminder,
      );
    }
    _notifyWebhook(updated, 'updated');
    _save();
    notifyListeners();
  }

  void deleteAppointment(String id) {
    appointments.removeWhere((a) => a.id == id);
    clinicalRecords.remove(id);
    NotificationService.instance.cancelReminder(id);
    _save();
    notifyListeners();
  }

  void updateStatus(String id, AppointmentStatus newStatus) {
    final index = appointments.indexWhere((a) => a.id == id);
    if (index == -1) return;
    appointments[index].status = newStatus;
    if (newStatus == AppointmentStatus.cancelled ||
        newStatus == AppointmentStatus.completed ||
        newStatus == AppointmentStatus.noShow) {
      NotificationService.instance.cancelReminder(id);
    }
    _notifyWebhook(appointments[index], newStatus.name);
    _save();
    notifyListeners();
  }

  void updatePaymentStatus(String id, PaymentStatus status) {
    final index = appointments.indexWhere((a) => a.id == id);
    if (index == -1) return;
    appointments[index].paymentStatus = status;
    _save();
    notifyListeners();
  }

  void rescheduleAppointment(String id, DateTime newDateTime) {
    final index = appointments.indexWhere((a) => a.id == id);
    if (index == -1) return;
    final old = appointments[index];
    final updated = old.copyWith(
      dateTime: newDateTime,
      tokenNumber: nextTokenFor(newDateTime, old.staffName),
      status: AppointmentStatus.rescheduled,
    );
    appointments[index] = updated;
    if (remindersEnabled) {
      NotificationService.instance.scheduleReminder(
        appointment: updated,
        hoursBefore: reminderHoursBefore,
        sendDayBefore: sendDayBeforeReminder,
      );
    }
    _notifyWebhook(updated, 'rescheduled');
    _save();
    notifyListeners();
  }

  void addStaff({
    required String name,
    required String role,
    double consultationFee = 500,
    String shiftStart = '09:30',
    String shiftEnd = '13:30',
    String eveningShiftStart = '17:00',
    String eveningShiftEnd = '21:00',
    String breakStart = '13:30',
    String breakEnd = '17:00',
  }) {
    staff.add(
      StaffMember(
        id: 'dr_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        role: role,
        consultationFee: consultationFee,
        shiftStart: shiftStart,
        shiftEnd: shiftEnd,
        eveningShiftStart: eveningShiftStart,
        eveningShiftEnd: eveningShiftEnd,
        breakStart: breakStart,
        breakEnd: breakEnd,
      ),
    );
    _save();
    notifyListeners();
  }

  void updateStaff(StaffMember updated) {
    final index = staff.indexWhere((s) => s.id == updated.id);
    if (index == -1) return;
    staff[index] = updated;
    _save();
    notifyListeners();
  }

  void deleteStaff(String id) {
    if (staff.length <= 1) return;
    staff.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  void toggleStaffActive(String id) {
    final index = staff.indexWhere((s) => s.id == id);
    if (index == -1) return;
    staff[index].isActive = !staff[index].isActive;
    _save();
    notifyListeners();
  }

  void addCustomer({
    required String name,
    required String phone,
    String email = '',
    int? age,
    String gender = '',
    String allergies = '',
    String notes = '',
  }) {
    customers.add(
      Customer(
        id: 'p_${DateTime.now().millisecondsSinceEpoch}',
        patientCode: _nextPatientCode(),
        name: name,
        phone: phone,
        email: email,
        age: age,
        gender: gender,
        allergies: allergies,
        notes: notes,
      ),
    );
    _save();
    notifyListeners();
  }

  void updateCustomer(Customer updated) {
    final index = customers.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    customers[index] = updated;
    _save();
    notifyListeners();
  }

  void deleteCustomer(String id) {
    customers.removeWhere((c) => c.id == id);
    _save();
    notifyListeners();
  }

  void updateReminders(bool enabled, int hoursBefore, {bool? dayBefore}) {
    remindersEnabled = enabled;
    reminderHoursBefore = hoursBefore;
    if (dayBefore != null) sendDayBeforeReminder = dayBefore;
    _resyncAllReminders();
    _save();
    notifyListeners();
  }

  void updateBusinessProfile(String name, String category, String address) {
    businessName = name;
    businessCategory = category;
    clinicAddress = address;
    _save();
    notifyListeners();
  }

  void updateClinicHours({
    required String morningStart,
    required String morningEnd,
    required String eveningStart,
    required String eveningEnd,
    required int closedWeekday,
  }) {
    this.morningStart = morningStart;
    this.morningEnd = morningEnd;
    this.eveningStart = eveningStart;
    this.eveningEnd = eveningEnd;
    this.closedWeekday = closedWeekday;
    _save();
    notifyListeners();
  }

  void updateSubscriptionPlan(String plan) {
    subscriptionPlan = plan;
    _save();
    notifyListeners();
  }

  void addService(String name, int durationMinutes, double price) {
    services.add(
      ServiceItem(
        id: 's_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        durationMinutes: durationMinutes,
        price: price,
      ),
    );
    _save();
    notifyListeners();
  }

  void removeService(String id) {
    if (services.length <= 1) return;
    services.removeWhere((s) => s.id == id);
    _save();
    notifyListeners();
  }

  void loadDemoData() {
    _seedDefaults();
    _save();
    _resyncAllReminders();
    notifyListeners();
  }

  void clearAllData() {
    appointments.clear();
    customers.clear();
    clinicalRecords.clear();
    expenses.clear();
    _save();
    _resyncAllReminders();
    notifyListeners();
  }

  // ---- Daily OPD Stats ----

  double get todayRevenue => appointmentsForDay(DateTime.now())
      .where(
        (a) =>
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.noShow,
      )
      .fold(0.0, (sum, a) => sum + a.price);

  double get todayCollectedRevenue => appointmentsForDay(DateTime.now())
      .where(
        (a) =>
            a.paymentStatus == PaymentStatus.paid &&
            a.status != AppointmentStatus.cancelled,
      )
      .fold(0.0, (sum, a) => sum + a.price);

  double get totalPendingDues => appointments
      .where(
        (a) =>
            a.paymentStatus != PaymentStatus.paid &&
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.noShow,
      )
      .fold(0.0, (sum, a) => sum + a.price);

  int get todayWaitingCount => appointmentsForDay(
    DateTime.now(),
  ).where((a) => a.status == AppointmentStatus.waiting).length;

  int get todayCompletedCount => appointmentsForDay(
    DateTime.now(),
  ).where((a) => a.status == AppointmentStatus.completed).length;

  int get todayNoShowCount => appointmentsForDay(
    DateTime.now(),
  ).where((a) => a.status == AppointmentStatus.noShow).length;

  int activeTodayCountForDoctor(String doctorName) =>
      appointmentsForDay(DateTime.now())
          .where(
            (a) =>
                a.staffName == doctorName &&
                a.status != AppointmentStatus.cancelled &&
                a.status != AppointmentStatus.noShow,
          )
          .length;

  Appointment? currentTokenForDoctor(String doctorName) {
    final list = appointmentsForDay(
      DateTime.now(),
    ).where((a) => a.staffName == doctorName).toList();
    try {
      return list.firstWhere(
        (a) => a.status == AppointmentStatus.inConsultation,
      );
    } catch (_) {
      try {
        return list.firstWhere((a) => a.status == AppointmentStatus.waiting);
      } catch (_) {
        return null;
      }
    }
  }

  String formatConfirmationMessage(Appointment appt) {
    final dateStr =
        '${appt.dateTime.day}/${appt.dateTime.month}/${appt.dateTime.year}';
    final hour = appt.dateTime.hour % 12 == 0 ? 12 : appt.dateTime.hour % 12;
    final min = appt.dateTime.minute.toString().padLeft(2, '0');
    final amPm = appt.dateTime.hour >= 12 ? 'PM' : 'AM';
    return 'Appointment Reminder — $businessName\n'
        'Token: #${appt.tokenNumber}\n'
        'Patient: ${appt.customerName}\n'
        'Doctor: ${appt.staffName}\n'
        'Service: ${appt.serviceName} (${appt.visitType.label})\n'
        'Date & Time: $dateStr at $hour:$min $amPm\n'
        'Fee: ₹${appt.price.toStringAsFixed(0)} (${appt.paymentStatus.label})\n'
        'Clinic: $clinicAddress\n\n'
        'Reply 1 to Confirm or 2 to Reschedule.';
  }

  // ---- File Backup / Restore & CSV Export ----

  String exportBackupJson() =>
      const JsonEncoder.withIndent('  ').convert(_toMap());

  Future<bool> importBackupJson(String rawJson) async {
    try {
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      _applyMap(map);
      await _save();
      await _resyncAllReminders();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> exportBackupFile() async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/bookease_backup_${dateKey(DateTime.now())}.json',
    );
    await file.writeAsString(exportBackupJson());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'BookEase Backup (${dateKey(DateTime.now())})',
      ),
    );
  }

  Future<bool> importBackupFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty || files.first.path == null) return false;
    final raw = await File(files.first.path!).readAsString();
    return importBackupJson(raw);
  }

  Future<void> exportCsvFile(List<Appointment> rows) async {
    final buf = StringBuffer();
    buf.writeln(
      'Token,Date,Patient,Doctor,Service,VisitType,DurationMin,FeeINR,PaymentStatus,Status,Complaint',
    );
    String esc(String v) => '"${v.replaceAll('"', '""')}"';
    for (final a in rows) {
      buf.writeln(
        '${a.tokenNumber},'
        '${esc(a.dateTime.toIso8601String())},'
        '${esc(a.customerName)},'
        '${esc(a.staffName)},'
        '${esc(a.serviceName)},'
        '${esc(a.visitType.label)},'
        '${a.durationMinutes},'
        '${a.price.toStringAsFixed(0)},'
        '${esc(a.paymentStatus.label)},'
        '${esc(a.status.label)},'
        '${esc(a.chiefComplaint)}',
      );
    }
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/bookease_report_${dateKey(DateTime.now())}.csv',
    );
    await file.writeAsString(buf.toString());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'BookEase OPD Report (${dateKey(DateTime.now())})',
      ),
    );
  }
}
