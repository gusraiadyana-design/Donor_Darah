import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'services/database_service.dart';
import 'services/donor_provider.dart';
import 'screens/home_screen.dart';

void main() => runApp(const DonorDarahApp());

class DonorDarahApp extends StatelessWidget {
  const DonorDarahApp({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => DonorProvider(DatabaseService())..load(),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Donor Darah',
          theme: ThemeData(
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xFFB71C1C)),
              useMaterial3: true,
              scaffoldBackgroundColor: const Color(0xFFFFF8F7)),
          home: const HomeScreen(),
        ),
      );
}
