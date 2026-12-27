import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/donor.dart';
import '../models/donation.dart';

class DatabaseService {
  Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), 'donor_darah.db');
    _database =
        await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute(
          '''CREATE TABLE donors (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, bloodType TEXT NOT NULL, rhesus TEXT NOT NULL, birthDate TEXT NOT NULL, weight REAL NOT NULL, hemoglobin REAL NOT NULL, lastDonation TEXT)''');
      await db.execute(
          '''CREATE TABLE donations (id INTEGER PRIMARY KEY AUTOINCREMENT, donorId INTEGER NOT NULL, date TEXT NOT NULL, note TEXT, FOREIGN KEY(donorId) REFERENCES donors(id) ON DELETE CASCADE)''');
    });
    return _database!;
  }

  Future<List<Donor>> getDonors() async {
    final db = await database;
    final rows = await db.query('donors', orderBy: 'name COLLATE NOCASE');
    return rows.map(Donor.fromMap).toList();
  }

  Future<int> insertDonor(Donor donor) async =>
      (await database).insert('donors', donor.toMap()..remove('id'));
  Future<int> updateDonor(Donor donor) async =>
      (await database).update('donors', donor.toMap()..remove('id'),
          where: 'id = ?', whereArgs: [donor.id]);
  Future<int> deleteDonor(int id) async {
    final db = await database;
    await db.delete('donations', where: 'donorId = ?', whereArgs: [id]);
    return db.delete('donors', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Donation>> getDonations(int donorId) async {
    final rows = await (await database).query('donations',
        where: 'donorId = ?', whereArgs: [donorId], orderBy: 'date DESC');
    return rows.map(Donation.fromMap).toList();
  }

  Future<void> addDonation(Donation donation) async {
    final db = await database;
    await db.insert('donations', donation.toMap()..remove('id'));
    await db.update('donors', {'lastDonation': donation.date.toIso8601String()},
        where: 'id = ?', whereArgs: [donation.donorId]);
  }
}
