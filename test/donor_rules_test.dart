import 'package:flutter_test/flutter_test.dart';
import 'package:donor_darah/logic/donor_rules.dart';
import 'package:donor_darah/models/donor.dart';

Donor sample(
        {double weight = 50,
        double hb = 14,
        DateTime? lastDonation,
        String blood = 'O',
        String rhesus = '-',
        DateTime? birth}) =>
    Donor(
      name: 'Pendonor Uji',
      bloodType: blood,
      rhesus: rhesus,
      birthDate: birth ?? DateTime(2000, 1, 1),
      weight: weight,
      hemoglobin: hb,
      lastDonation: lastDonation,
    );

void main() {
  group('DonorRules', () {
    test(
        'donor terakhir 1 Oktober dan hari ini 2 Desember (62 hari) boleh donor',
        () {
      final donor = sample(lastDonation: DateTime(2026, 10, 1));
      expect(DonorRules.isEligible(donor, DateTime(2026, 12, 2)), isTrue);
    });
    test('berat 44 kg tidak layak', () {
      expect(DonorRules.isEligible(sample(weight: 44), DateTime(2026, 12, 2)),
          isFalse);
    });
    test('O negatif cocok untuk penerima A positif', () {
      expect(
          DonorRules.isCompatible(
              donorType: 'O',
              donorRhesus: '-',
              recipientType: 'A',
              recipientRhesus: '+'),
          isTrue);
    });
    test('A positif tidak cocok untuk penerima O positif', () {
      expect(
          DonorRules.isCompatible(
              donorType: 'A',
              donorRhesus: '+',
              recipientType: 'O',
              recipientRhesus: '+'),
          isFalse);
    });
    test('AB positif tidak cocok untuk penerima AB negatif', () {
      expect(
          DonorRules.isCompatible(
              donorType: 'AB',
              donorRhesus: '+',
              recipientType: 'AB',
              recipientRhesus: '-'),
          isFalse);
    });
    test('jarak 59 hari belum memenuhi interval minimal', () {
      final donor = sample(lastDonation: DateTime(2026, 10, 4));
      expect(DonorRules.isEligible(donor, DateTime(2026, 12, 2)), isFalse);
    });
    test('tanggal donor berikutnya adalah 60 hari setelah donor terakhir', () {
      expect(DonorRules.nextDonationDate(DateTime(2026, 10, 1)),
          DateTime(2026, 11, 30));
    });
  });
}
