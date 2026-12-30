class RxMedicine {
  final String name;
  final String dosage; // e.g. 1-0-1
  final String duration; // e.g. 5 days
  final String timing; // e.g. After food

  const RxMedicine({
    required this.name,
    required this.dosage,
    required this.duration,
    this.timing = 'After food',
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'dosage': dosage,
    'duration': duration,
    'timing': timing,
  };

  factory RxMedicine.fromMap(Map<String, dynamic> m) => RxMedicine(
    name: (m['name'] ?? '') as String,
    dosage: (m['dosage'] ?? '1-0-1') as String,
    duration: (m['duration'] ?? '5 days') as String,
    timing: (m['timing'] ?? 'After food') as String,
  );
}

class VitalsRecord {
  final String bp;
  final String pulse;
  final String temp;
  final String spo2;
  final String weight;

  const VitalsRecord({
    this.bp = '',
    this.pulse = '',
    this.temp = '',
    this.spo2 = '',
    this.weight = '',
  });

  bool get isEmpty =>
      bp.isEmpty &&
      pulse.isEmpty &&
      temp.isEmpty &&
      spo2.isEmpty &&
      weight.isEmpty;

  Map<String, dynamic> toMap() => {
    'bp': bp,
    'pulse': pulse,
    'temp': temp,
    'spo2': spo2,
    'weight': weight,
  };

  factory VitalsRecord.fromMap(Map<String, dynamic> m) => VitalsRecord(
    bp: (m['bp'] ?? '') as String,
    pulse: (m['pulse'] ?? '') as String,
    temp: (m['temp'] ?? '') as String,
    spo2: (m['spo2'] ?? '') as String,
    weight: (m['weight'] ?? '') as String,
  );
}

class ClinicalRecord {
  final String appointmentId;
  final VitalsRecord vitals;
  final Map<String, String> dentalChart; // toothNumber -> condition
  final List<RxMedicine> medicines;
  final String advice;
  final DateTime? recallDate;
  final String recallReason;

  ClinicalRecord({
    required this.appointmentId,
    this.vitals = const VitalsRecord(),
    Map<String, String>? dentalChart,
    List<RxMedicine>? medicines,
    this.advice = '',
    this.recallDate,
    this.recallReason = '6-Month Dental Scaling & Check-up',
  }) : dentalChart = dentalChart ?? {},
       medicines = medicines ?? [];

  Map<String, dynamic> toMap() => {
    'appointmentId': appointmentId,
    'vitals': vitals.toMap(),
    'dentalChart': dentalChart,
    'medicines': medicines.map((e) => e.toMap()).toList(),
    'advice': advice,
    'recallDate': recallDate?.toIso8601String(),
    'recallReason': recallReason,
  };

  factory ClinicalRecord.fromMap(Map<String, dynamic> m) => ClinicalRecord(
    appointmentId: (m['appointmentId'] ?? '') as String,
    vitals: m['vitals'] is Map<String, dynamic>
        ? VitalsRecord.fromMap(m['vitals'] as Map<String, dynamic>)
        : const VitalsRecord(),
    dentalChart: (m['dentalChart'] as Map<String, dynamic>? ?? {}).map(
      (k, v) => MapEntry(k, v.toString()),
    ),
    medicines: (m['medicines'] as List<dynamic>? ?? [])
        .map((e) => RxMedicine.fromMap(e as Map<String, dynamic>))
        .toList(),
    advice: (m['advice'] ?? '') as String,
    recallDate: m['recallDate'] != null
        ? DateTime.tryParse(m['recallDate'] as String)
        : null,
    recallReason:
        (m['recallReason'] ?? '6-Month Dental Scaling & Check-up') as String,
  );
}

class ExpenseEntry {
  final String id;
  final String title;
  final String category; // Lab Fee, Consumables, Rent, Salary, Misc
  final double amount;
  final DateTime date;
  final String paymentMode; // Cash, UPI, Card

  ExpenseEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.paymentMode = 'Cash',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
    'paymentMode': paymentMode,
  };

  factory ExpenseEntry.fromMap(Map<String, dynamic> m) => ExpenseEntry(
    id: (m['id'] ?? '') as String,
    title: (m['title'] ?? '') as String,
    category: (m['category'] ?? 'Misc') as String,
    amount: (m['amount'] as num?)?.toDouble() ?? 0,
    date: DateTime.tryParse((m['date'] ?? '') as String) ?? DateTime.now(),
    paymentMode: (m['paymentMode'] ?? 'Cash') as String,
  );
}
