import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/visit_database.dart';
import 'providers/visit_provider.dart';
import 'repositories/visit_repository.dart';
import 'screens/visits/visits_screen.dart';
import 'services/connectivity_service.dart';
import 'services/fake_api_service.dart';
import 'services/sync_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final db = VisitDatabase();
  final repository = VisitRepository(db);
  final connectivity = ConnectivityService();
  runApp(FieldnoteApp(
    repository: repository,
    connectivity: connectivity,
    sync: SyncService(repository, FakeApiService(), connectivity),
  ));
}

class FieldnoteApp extends StatelessWidget {
  const FieldnoteApp({super.key, required this.repository, required this.connectivity, required this.sync});
  final VisitRepository repository;
  final ConnectivityService connectivity;
  final SyncService sync;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => VisitProvider(repository, sync, connectivity),
        child: MaterialApp(
          title: 'Fieldnote',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const VisitsScreen(),
        ),
      );
}
