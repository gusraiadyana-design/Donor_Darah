# Donor Darah – Aplikasi UAS Pemrograman Mobile

**Nama:** Ida Bagus Gede Angga Mahardika Pemaron  
**NIM:** 2401020083  
**Mata kuliah:** Pemrograman Mobile (IF23P1903)  
**Kelas:** TI PAGI3

## Deskripsi
Aplikasi Flutter untuk membantu komunitas donor darah mencatat pendonor, riwayat donor, pemeriksaan kelayakan berdasarkan aturan latihan, jadwal donor berikutnya, dan pencarian pendonor berdasarkan kompatibilitas golongan darah serta rhesus.

## Teknologi
- Flutter stable dan Dart 3
- Provider untuk state management
- SQLite (`sqflite`) untuk penyimpanan lokal permanen
- `Navigator` untuk perpindahan layar

## Fitur
1. Dashboard jumlah pendonor dan ringkasan jadwal.
2. CRUD data pendonor: nama, golongan darah, rhesus, tanggal lahir, berat, dan Hb.
3. Detail pendonor dan riwayat donor.
4. Catat tanggal donor dan hitung tanggal donor berikutnya (60 hari).
5. Pemeriksaan kelayakan berdasarkan umur, berat, Hb, dan jarak donor.
6. Pencarian pendonor yang cocok dengan golongan darah dan rhesus penerima.

## Aturan bisnis
- Umur 17–60 tahun.
- Berat minimal 45 kg.
- Hb 12,5–17 g/dL.
- Jarak donor minimal 60 hari.
- Kompatibilitas ABO: O → semua; A → A/AB; B → B/AB; AB → AB.
- Rhesus negatif → negatif/positif; rhesus positif → positif.

> Aturan tersebut merupakan penyederhanaan untuk latihan UAS, bukan panduan medis atau keputusan transfusi nyata.

## Struktur folder
```text
lib/
  logic/donor_rules.dart
  models/donor.dart
  models/donation.dart
  screens/home_screen.dart
  services/database_service.dart
  services/donor_provider.dart
  main.dart
test/
  donor_rules_test.dart
```

## Cara menjalankan
1. Install Flutter stable dan Android Studio/Android SDK.
2. Ekstrak project, lalu buka folder `donor_darah` di VS Code atau Android Studio.
3. Jalankan:
   ```bash
   flutter pub get
   flutter test
   flutter analyze
   flutter run
   ```
4. Database SQLite dibuat otomatis pada perangkat saat aplikasi pertama kali dijalankan.

## Membuat APK release
```bash
flutter build apk --release
```
APK akan berada di `build/app/outputs/flutter-apk/app-release.apk`.

## Screenshot aplikasi
Berikut tampilan aktual aplikasi APK Donor Darah di perangkat Android:

| Dashboard / Beranda | Data Pendonor |
|---|---|
| <img src="screenshots/dashboard.jpg" alt="Dashboard / Beranda" width="260" /> | <img src="screenshots/pendonor.jpg" alt="Data Pendonor" width="260" /> |

| Detail Pendonor | Cek Kelayakan |
|---|---|
| <img src="screenshots/detail_pendonor.jpg" alt="Detail Pendonor" width="260" /> | <img src="screenshots/kelayakan.jpg" alt="Cek Kelayakan" width="260" /> |

| Pilih Pendonor (Kelayakan) | Cari Pendonor |
|---|---|
| <img src="screenshots/kelayakan_dropdown.jpg" alt="Pilih Pendonor (Kelayakan)" width="260" /> | <img src="screenshots/pencarian.jpg" alt="Cari Pendonor" width="260" /> |

## Unit test
Unit test mencakup contoh kasus dari instruksi UAS dan tambahan pengujian interval donor serta tanggal donor berikutnya. Jalankan dengan `flutter test`.
