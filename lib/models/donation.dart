class Donation {
  const Donation(
      {this.id, required this.donorId, required this.date, this.note = ''});
  final int? id;
  final int donorId;
  final DateTime date;
  final String note;
  Map<String, Object?> toMap() => {
        'id': id,
        'donorId': donorId,
        'date': date.toIso8601String(),
        'note': note
      };
  factory Donation.fromMap(Map<String, Object?> map) => Donation(
        id: map['id'] as int?,
        donorId: map['donorId'] as int,
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
      );
}
