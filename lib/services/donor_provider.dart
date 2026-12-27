import 'package:flutter/foundation.dart';
import '../models/donor.dart';
import '../models/donation.dart';
import 'database_service.dart';

class DonorProvider extends ChangeNotifier {
  DonorProvider(this._db);
  final DatabaseService _db;
  List<Donor> donors = [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      donors = await _db.getDonors();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> save(Donor donor) async {
    if (donor.id == null) {
      await _db.insertDonor(donor);
    } else {
      await _db.updateDonor(donor);
    }
    await load();
  }

  Future<void> remove(int id) async {
    await _db.deleteDonor(id);
    await load();
  }

  Future<void> addDonation(Donation donation) async {
    await _db.addDonation(donation);
    await load();
  }

  Future<List<Donation>> history(int donorId) => _db.getDonations(donorId);
}
