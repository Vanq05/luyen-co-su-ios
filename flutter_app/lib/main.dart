import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/game_config.dart';
import 'data/repositories/account_repository.dart';
import 'data/services/cloudflare_api_service.dart';
import 'data/services/local_storage_service.dart';
import 'ui/screens/game_screen.dart';
import 'ui/screens/gate_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final repository = AccountRepository(
    apiService: CloudflareApiService(),
    storageService: LocalStorageService(),
  );
  await repository.initialize();

  runApp(CoTienLoApp(repository: repository));
}

class CoTienLoApp extends StatefulWidget {
  const CoTienLoApp({super.key, required this.repository});

  final AccountRepository repository;

  @override
  State<CoTienLoApp> createState() => _CoTienLoAppState();
}

class _CoTienLoAppState extends State<CoTienLoApp> {
  bool _inWorld = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: GameConfig.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: GameConfig.bgDeep,
      ),
      home: _inWorld && widget.repository.profile?.activeCharacter != null
          ? GameScreen(
              repository: widget.repository,
              onBackToGate: () => setState(() => _inWorld = false),
            )
          : GateScreen(
              repository: widget.repository,
              onEnterWorld: () => setState(() => _inWorld = true),
            ),
    );
  }
}
