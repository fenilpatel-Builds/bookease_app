class Customer {
  final String id;
  final String patientCode;
  final String name;
  final String phone;
  final String email;
  final int? age;
  final String gender;
  String allergies;
  String notes;

  Customer({
    required this.id,
    this.patientCode = '',
    required this.name,
    required this.phone,
    this.email = '',
    this.age,
    this.gender = '',
    this.allergies = '',
    this.notes = '',
  });
}
