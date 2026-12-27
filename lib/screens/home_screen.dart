import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../services/donor_provider.dart';
import '../models/donor.dart';
import '../models/donation.dart';
import '../logic/donor_rules.dart';

String dateText(DateTime? date) => date == null
    ? '-'
    : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  final pages = const [
    DashboardTab(),
    DonorListScreen(),
    EligibilityScreen(),
    SearchDonorScreen()
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Donor Darah',
                style: TextStyle(fontWeight: FontWeight.bold)),
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFFB71C1C),
            actions: [
              IconButton(
                  onPressed: () => context.read<DonorProvider>().load(),
                  icon: const Icon(Icons.refresh))
            ]),
        body: pages[index],
        bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (v) => setState(() => index = v),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined), label: 'Beranda'),
              NavigationDestination(
                  icon: Icon(Icons.people_outline), label: 'Pendonor'),
              NavigationDestination(
                  icon: Icon(Icons.fact_check_outlined), label: 'Kelayakan'),
              NavigationDestination(
                  icon: Icon(Icons.search), label: 'Pencarian')
            ]),
      );
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override
  Widget build(BuildContext context) =>
      Consumer<DonorProvider>(builder: (context, state, _) {
        if (state.loading && state.donors.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null) {
          return Center(child: Text(state.error!));
        }
        final eligible = state.donors
            .where((d) => DonorRules.isEligible(d, DateTime.now()))
            .length;
        return RefreshIndicator(
            onRefresh: state.load,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: const Color(0xFFB71C1C),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.volunteer_activism,
                            color: Colors.white, size: 38),
                        SizedBox(height: 12),
                        Text('Setetes darah, sejuta harapan',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold)),
                        Text('Kelola data dan jadwal komunitas donor darah.',
                            style: TextStyle(color: Colors.white70))
                      ])),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                    child: _StatCard(
                        title: 'Total Pendonor',
                        value: '${state.donors.length}',
                        icon: Icons.people)),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                        title: 'Layak Donor',
                        value: '$eligible',
                        icon: Icons.favorite))
              ]),
              const SizedBox(height: 20),
              const Text('Jadwal donor berikutnya',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (state.donors.where((d) => d.lastDonation != null).isEmpty)
                const Card(
                    child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada riwayat donor.'))),
              ...state.donors.where((d) => d.lastDonation != null).map((d) {
                final next = DonorRules.nextDonationDate(d.lastDonation!);
                return Card(
                    child: ListTile(
                        leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFE3E0),
                            child: Icon(Icons.event, color: Color(0xFFB71C1C))),
                        title: Text(d.name),
                        subtitle: Text(
                            '${d.bloodType} ${d.rhesus} • ${dateText(next)}'),
                        trailing: Text(
                            DonorRules.daysSince(DateTime.now(), next!) <= 0
                                ? 'Siap'
                                : 'Terjadwal',
                            style: const TextStyle(fontSize: 12))));
              }),
            ]));
      });
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.title, required this.value, required this.icon});
  final String title, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: const Color(0xFFB71C1C)),
            const SizedBox(height: 8),
            Text(value,
                style:
                    const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(color: Colors.black54))
          ])));
}

class DonorListScreen extends StatelessWidget {
  const DonorListScreen({super.key});
  @override
  Widget build(BuildContext context) => Consumer<DonorProvider>(
      builder: (context, state, _) => Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DonorFormScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Pendonor')),
          body: state.loading
              ? const Center(child: CircularProgressIndicator())
              : state.error != null
                  ? Center(child: Text(state.error!))
                  : state.donors.isEmpty
                      ? const Center(
                          child: Text(
                              'Belum ada data pendonor. Tekan + untuk menambahkan.'))
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: state.donors.length,
                          itemBuilder: (context, i) {
                            final d = state.donors[i];
                            return Card(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                child: ListTile(
                                    leading: CircleAvatar(
                                        backgroundColor:
                                            const Color(0xFFFFE3E0),
                                        child: Text(d.bloodType,
                                            style: const TextStyle(
                                                color: Color(0xFFB71C1C),
                                                fontWeight: FontWeight.bold))),
                                    title: Text(d.name),
                                    subtitle: Text(
                                        '${d.bloodType} ${d.rhesus} • ${d.weight} kg'),
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                DonorDetailScreen(donor: d))),
                                    trailing: PopupMenuButton<String>(
                                        onSelected: (v) {
                                          if (v == 'edit') {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    DonorFormScreen(donor: d),
                                              ),
                                            );
                                          }

                                          if (v == 'delete') {
                                            showDialog(
                                              context: context,
                                              builder: (dialogContext) =>
                                                  AlertDialog(
                                                title: const Text(
                                                    'Hapus pendonor?'),
                                                content: Text(
                                                    'Data ${d.name} akan dihapus.'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(
                                                          dialogContext);
                                                    },
                                                    child: const Text('Batal'),
                                                  ),
                                                  FilledButton(
                                                    onPressed: () {
                                                      context
                                                          .read<DonorProvider>()
                                                          .remove(d.id!);
                                                      Navigator.pop(
                                                          dialogContext);
                                                    },
                                                    child: const Text('Hapus'),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }
                                        },
                                        itemBuilder: (_) => const [
                                              PopupMenuItem(
                                                  value: 'edit',
                                                  child: Text('Edit')),
                                              PopupMenuItem(
                                                  value: 'delete',
                                                  child: Text('Hapus'))
                                            ])));
                          })));
}

class DonorFormScreen extends StatefulWidget {
  const DonorFormScreen({super.key, this.donor});
  final Donor? donor;
  @override
  State<DonorFormScreen> createState() => _DonorFormScreenState();
}

class _DonorFormScreenState extends State<DonorFormScreen> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name, weight, hb;
  late DateTime birth;
  String blood = 'O', rhesus = '+';
  @override
  void initState() {
    super.initState();
    final d = widget.donor;
    name = TextEditingController(text: d?.name ?? '');
    weight = TextEditingController(text: d?.weight.toString() ?? '');
    hb = TextEditingController(text: d?.hemoglobin.toString() ?? '');
    birth = d?.birthDate ?? DateTime(2000, 1, 1);
    blood = d?.bloodType ?? 'O';
    rhesus = d?.rhesus ?? '+';
  }

  @override
  void dispose() {
    name.dispose();
    weight.dispose();
    hb.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title:
              Text(widget.donor == null ? 'Tambah Pendonor' : 'Edit Pendonor')),
      body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            TextFormField(
                controller: name,
                decoration: const InputDecoration(
                    labelText: 'Nama lengkap', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi.' : null),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
                initialValue: blood,
                decoration: const InputDecoration(
                    labelText: 'Golongan darah', border: OutlineInputBorder()),
                items: ['O', 'A', 'B', 'AB']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => blood = v!)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
                initialValue: rhesus,
                decoration: const InputDecoration(
                    labelText: 'Rhesus', border: OutlineInputBorder()),
                items: ['+', '-']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => setState(() => rhesus = v!)),
            const SizedBox(height: 12),
            ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal lahir'),
                subtitle: Text(dateText(birth)),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final picked = await showDatePicker(
                      context: context,
                      initialDate: birth,
                      firstDate: DateTime(1940),
                      lastDate: DateTime.now());
                  if (picked != null) setState(() => birth = picked);
                }),
            const SizedBox(height: 8),
            TextFormField(
                controller: weight,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Berat badan (kg)',
                    border: OutlineInputBorder()),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || n <= 0
                      ? 'Masukkan berat badan yang valid.'
                      : null;
                }),
            const SizedBox(height: 12),
            TextFormField(
                controller: hb,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                    labelText: 'Hemoglobin (g/dL)',
                    border: OutlineInputBorder()),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || n <= 0
                      ? 'Masukkan nilai Hb yang valid.'
                      : null;
                }),
            const SizedBox(height: 20),
            FilledButton.icon(
                onPressed: () async {
                  if (!form.currentState!.validate()) return;
                  final d = Donor(
                      id: widget.donor?.id,
                      name: name.text.trim(),
                      bloodType: blood,
                      rhesus: rhesus,
                      birthDate: birth,
                      weight: double.parse(weight.text),
                      hemoglobin: double.parse(hb.text),
                      lastDonation: widget.donor?.lastDonation);
                  await context.read<DonorProvider>().save(d);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.save),
                label: const Text('Simpan data'))
          ])));
}

class DonorDetailScreen extends StatefulWidget {
  const DonorDetailScreen({super.key, required this.donor});
  final Donor donor;
  @override
  State<DonorDetailScreen> createState() => _DonorDetailScreenState();
}

class _DonorDetailScreenState extends State<DonorDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final d = widget.donor;
    return Scaffold(
        appBar: AppBar(title: const Text('Detail Pendonor')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text('Golongan darah: ${d.bloodType} ${d.rhesus}'),
                        Text('Tanggal lahir: ${dateText(d.birthDate)}'),
                        Text('Berat: ${d.weight} kg'),
                        Text('Hb: ${d.hemoglobin} g/dL'),
                        Text('Donor terakhir: ${dateText(d.lastDonation)}'),
                        Text(
                            'Donor berikutnya: ${dateText(DonorRules.nextDonationDate(d.lastDonation))}')
                      ]))),
          FilledButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );

                if (!context.mounted) return;

                if (date != null) {
                  await context
                      .read<DonorProvider>()
                      .addDonation(Donation(donorId: d.id!, date: date));

                  if (!mounted) return;
                  setState(() {});
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Catat donor')),
          const SizedBox(height: 12),
          const Text('Riwayat donor',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          FutureBuilder(
              future: context.read<DonorProvider>().history(d.id!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final rows = snapshot.data!;
                if (rows.isEmpty) {
                  return const Text('Belum ada riwayat donor.');
                }
                return Column(
                    children: rows
                        .map((r) => ListTile(
                            leading:
                                const Icon(Icons.bloodtype, color: Colors.red),
                            title: Text(dateText(r.date)),
                            subtitle:
                                Text(r.note.isEmpty ? 'Donor darah' : r.note)))
                        .toList());
              })
        ]));
  }
}

class EligibilityScreen extends StatefulWidget {
  const EligibilityScreen({super.key});
  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {
  int? selected;
  @override
  Widget build(BuildContext context) =>
      Consumer<DonorProvider>(builder: (context, state, _) {
        if (state.donors.isEmpty) {
          return const Center(
            child: Text('Tambahkan pendonor terlebih dahulu.'),
          );
        }
        final donor = state.donors.firstWhere((d) => d.id == selected,
            orElse: () => state.donors.first);
        final reasons = DonorRules.eligibilityReasons(donor, DateTime.now());
        return ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Pemeriksaan Kelayakan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
              initialValue: donor.id,
              decoration: const InputDecoration(
                  labelText: 'Pilih pendonor', border: OutlineInputBorder()),
              items: state.donors
                  .map(
                      (d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                  .toList(),
              onChanged: (v) => setState(() => selected = v)),
          const SizedBox(height: 16),
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            reasons.isEmpty
                                ? 'Memenuhi aturan kelayakan latihan'
                                : 'Belum memenuhi aturan',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    reasons.isEmpty ? Colors.green : Colors.red,
                                fontSize: 17)),
                        const SizedBox(height: 8),
                        if (reasons.isEmpty)
                          const Text(
                              'Seluruh syarat pada simulasi UAS terpenuhi.')
                        else
                          ...reasons.map((r) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text('• $r'))),
                        const Divider(),
                        Text(
                            'Tanggal donor berikutnya: ${dateText(DonorRules.nextDonationDate(donor.lastDonation))}')
                      ])))
        ]);
      });
}

class SearchDonorScreen extends StatefulWidget {
  const SearchDonorScreen({super.key});
  @override
  State<SearchDonorScreen> createState() => _SearchDonorScreenState();
}

class _SearchDonorScreenState extends State<SearchDonorScreen> {
  String recipient = 'A', rhesus = '+';
  @override
  Widget build(BuildContext context) =>
      Consumer<DonorProvider>(builder: (context, state, _) {
        final matches = state.donors
            .where((d) => DonorRules.isCompatible(
                donorType: d.bloodType,
                donorRhesus: d.rhesus,
                recipientType: recipient,
                recipientRhesus: rhesus))
            .toList();
        return ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Cari Pendonor yang Cocok',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
              initialValue: recipient,
              decoration: const InputDecoration(
                  labelText: 'Golongan darah penerima',
                  border: OutlineInputBorder()),
              items: ['O', 'A', 'B', 'AB']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => recipient = v!)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
              initialValue: rhesus,
              decoration: const InputDecoration(
                  labelText: 'Rhesus penerima', border: OutlineInputBorder()),
              items: ['+', '-']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => rhesus = v!)),
          const SizedBox(height: 16),
          Text('Pendonor cocok: ${matches.length}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          if (matches.isEmpty)
            const Padding(
                padding: EdgeInsets.all(18),
                child: Text('Belum ada pendonor dengan kecocokan tersebut.'))
          else
            ...matches.map((d) => Card(
                child: ListTile(
                    leading: const Icon(Icons.bloodtype, color: Colors.red),
                    title: Text(d.name),
                    subtitle:
                        Text('${d.bloodType} ${d.rhesus} • ${d.weight} kg'))))
        ]);
      });
}
