import '../models/donor.dart';

class DonorRules {
  static const int minimumIntervalDays = 60;

  // Menghitung umur pendonor berdasarkan tanggal tertentu.
  static int ageOn(DateTime birthDate, DateTime date) {
    var age = date.year - birthDate.year;

    if (date.month < birthDate.month ||
        (date.month == birthDate.month && date.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  // Memeriksa alasan pendonor belum memenuhi syarat.
  static List<String> eligibilityReasons(Donor donor, DateTime today) {
    final reasons = <String>[];
    final age = ageOn(donor.birthDate, today);

    if (age < 17 || age > 60) {
      reasons.add('Umur harus 17 sampai 60 tahun.');
    }

    if (donor.weight < 45) {
      reasons.add('Berat badan minimal 45 kg.');
    }

    if (donor.hemoglobin < 12.5 || donor.hemoglobin > 17) {
      reasons.add('Hb harus 12,5 sampai 17 g/dL.');
    }

    if (donor.lastDonation != null &&
        daysSince(donor.lastDonation!, today) < minimumIntervalDays) {
      reasons.add('Jarak donor terakhir belum mencapai 60 hari.');
    }

    return reasons;
  }

  // Memeriksa apakah pendonor memenuhi semua syarat.
  static bool isEligible(Donor donor, DateTime today) =>
      eligibilityReasons(donor, today).isEmpty;

  // Menghitung jarak hari antara dua tanggal.
  static int daysSince(DateTime from, DateTime to) =>
      DateTime(to.year, to.month, to.day)
          .difference(DateTime(from.year, from.month, from.day))
          .inDays;

  // Menghitung tanggal donor berikutnya.
  static DateTime? nextDonationDate(DateTime? lastDonation) =>
      lastDonation?.add(const Duration(days: minimumIntervalDays));

  // Memeriksa kecocokan golongan darah dan rhesus.
  static bool isCompatible({
    required String donorType,
    required String donorRhesus,
    required String recipientType,
    required String recipientRhesus,
  }) {
    const compatibleTypes = <String, List<String>>{
      'O': ['O', 'A', 'B', 'AB'],
      'A': ['A', 'AB'],
      'B': ['B', 'AB'],
      'AB': ['AB'],
    };

    final typeMatches =
        compatibleTypes[donorType]?.contains(recipientType) ?? false;

    final rhesusMatches = donorRhesus == '-' || recipientRhesus == '+';

    return typeMatches && rhesusMatches;
  }
}
