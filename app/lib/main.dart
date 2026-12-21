import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/api/api_client.dart';
import 'core/armazenamento/token_storage.dart';
import 'core/ui/tema.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/jornada/data/jornada_repository.dart';
import 'features/principal/presentation/principal_page.dart';
import 'features/veiculos/data/veiculo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);
  final authRepository = AuthRepository(apiClient, tokenStorage);
  final jornadaRepository = JornadaRepository(apiClient);
  final veiculoRepository = VeiculoRepository(apiClient);
  final estaLogado = await authRepository.estaLogado();

  runApp(
    GestaoDeBordoApp(
      apiClient: apiClient,
      authRepository: authRepository,
      jornadaRepository: jornadaRepository,
      veiculoRepository: veiculoRepository,
      estaLogado: estaLogado,
    ),
  );
}

class GestaoDeBordoApp extends StatefulWidget {
  const GestaoDeBordoApp({
    super.key,
    required this.apiClient,
    required this.authRepository,
    required this.jornadaRepository,
    required this.veiculoRepository,
    required this.estaLogado,
  });

  final ApiClient apiClient;
  final AuthRepository authRepository;
  final JornadaRepository jornadaRepository;
  final VeiculoRepository veiculoRepository;
  final bool estaLogado;

  @override
  State<GestaoDeBordoApp> createState() => _GestaoDeBordoAppState();
}

class _GestaoDeBordoAppState extends State<GestaoDeBordoApp> {
  final _navegador = GlobalKey<NavigatorState>();
  late final StreamSubscription<void> _sessaoExpirada;

  @override
  void initState() {
    super.initState();
    _sessaoExpirada = widget.apiClient.aoExpirarSessao.listen((_) {
      _navegador.currentState?.pushAndRemoveUntil(LoginPage.rota(), (_) => false);
    });
  }

  @override
  void dispose() {
    _sessaoExpirada.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.apiClient),
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.jornadaRepository),
        RepositoryProvider.value(value: widget.veiculoRepository),
      ],
      child: MaterialApp(
        title: 'Diário de Bordo',
        navigatorKey: _navegador,
        debugShowCheckedModeBanner: false,
        theme: TemaDoApp.claro,
        home: widget.estaLogado ? const PrincipalPage() : const LoginPage(),
      ),
    );
  }
}
