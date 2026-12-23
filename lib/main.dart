import 'package:flutter/material.dart';
import 'core/config/app_config.dart';
import 'core/services/api_client.dart';
import 'core/services/cnc_repository.dart';
import 'core/services/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/home/operator_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexoraOperatorApp());
}

class NexoraOperatorApp extends StatefulWidget {
  const NexoraOperatorApp({super.key});

  @override
  State<NexoraOperatorApp> createState() => _NexoraOperatorAppState();
}

class _NexoraOperatorAppState extends State<NexoraOperatorApp> {
  final TokenStorage _storage = TokenStorage();
  late final ApiClient _client = ApiClient(baseUrl: AppConfig.defaultBaseUrl);
  late final CncRepository _repository = CncRepository(client: _client, storage: _storage);

  bool _initializing = true;
  bool _authenticated = false;
  String _initialBaseUrl = AppConfig.defaultBaseUrl;
  String _initialEmail = '';

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final baseUrl = await _storage.readBaseUrl();
    final email = await _storage.readLastEmail();
    final token = await _storage.readToken();
    _client.updateBaseUrl(baseUrl);
    _client.updateToken(token);
    if (!mounted) return;
    setState(() {
      _initialBaseUrl = baseUrl;
      _initialEmail = email;
      _authenticated = token != null && token.isNotEmpty;
      _initializing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexora Operator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: _initializing
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _authenticated
              ? OperatorShell(
                  repository: _repository,
                  onSignedOut: () => setState(() => _authenticated = false),
                )
              : LoginScreen(
                  repository: _repository,
                  initialBaseUrl: _initialBaseUrl,
                  initialEmail: _initialEmail,
                  onSignedIn: () => setState(() => _authenticated = true),
                ),
    );
  }
}
