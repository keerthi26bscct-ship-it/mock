import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/local_storage_service.dart';
import 'services/offline_vault_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  await OfflineVaultService(storage).syncEssentialData();
  runApp(StormSafeApp(storage: storage));
}
