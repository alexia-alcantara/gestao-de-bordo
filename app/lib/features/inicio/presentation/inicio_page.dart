import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/login_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  static Route<void> rota() => MaterialPageRoute(builder: (_) => const InicioPage());

  Future<void> _sair(BuildContext context) async {
    await context.read<AuthRepository>().sair();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(LoginPage.rota(), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Bordo'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => _sair(context),
          ),
        ],
      ),
      body: FutureBuilder<String?>(
        future: context.read<AuthRepository>().nomeDoUsuarioLogado(),
        builder: (context, nome) => Center(
          child: Text(
            'Olá, ${nome.data ?? ''}!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }
}
