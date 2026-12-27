class Donor {
  const Donor(
      {this.id,
      required this.name,
      required this.bloodType,
      required this.rhesus,
      required this.birthDate,
      required this.weight,
      required this.hemoglobin,
      this.lastDonation});

  final int? id;
  final String name;
  final String bloodType;
  final String rhesus;
  final DateTime birthDate;
  final double weight;
  final double hemoglobin;
  final DateTime? lastDonation;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'bloodType': bloodType,
        'rhesus': rhesus,
        'birthDate': birthDate.toIso8601String(),
        'weight': weight,
        'hemoglobin': hemoglobin,
        'lastDonation': lastDonation?.toIso8601String(),
      };

  factory Donor.fromMap(Map<String, Object?> map) => Donor(
        id: map['id'] as int?,
        name: map['name'] as String,
        bloodType: map['bloodType'] as String,
        rhesus: map['rhesus'] as String,
        birthDate: DateTime.parse(map['birthDate'] as String),
        weight: (map['weight'] as num).toDouble(),
        hemoglobin: (map['hemoglobin'] as num).toDouble(),
        lastDonation: map['lastDonation'] == null
            ? null
            : DateTime.parse(map['lastDonation'] as String),
      );
}
