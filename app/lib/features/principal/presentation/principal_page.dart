import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/data/auth_repository.dart';
import '../../historico/presentation/historico_page.dart';
import '../../inicio/presentation/inicio_page.dart';
import '../../veiculos/presentation/veiculos_page.dart';

class PrincipalPage extends StatefulWidget {
  const PrincipalPage({super.key});

  static Route<void> rota() => MaterialPageRoute(builder: (_) => const PrincipalPage());

  @override
  State<PrincipalPage> createState() => _PrincipalPageState();
}

class _PrincipalPageState extends State<PrincipalPage> {
  late final Future<bool> _ehGestor = context.read<AuthRepository>().usuarioLogadoEhGestor();
  int _abaAtual = 0;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _ehGestor,
      builder: (context, resultado) {
        final ehGestor = resultado.data;
        if (ehGestor == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          body: IndexedStack(
            index: _abaAtual,
            children: [
              const InicioPage(),
              HistoricoPage(ehGestor: ehGestor),
              VeiculosPage(ehGestor: ehGestor),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _abaAtual,
            onDestinationSelected: (aba) => setState(() => _abaAtual = aba),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
              NavigationDestination(icon: Icon(Icons.history), label: 'Histórico'),
              NavigationDestination(
                icon: Icon(Icons.directions_car_outlined),
                selectedIcon: Icon(Icons.directions_car),
                label: 'Veículos',
              ),
            ],
          ),
        );
      },
    );
  }
}
