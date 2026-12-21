import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/aviso.dart';
import '../../../core/ui/erro_ao_carregar.dart';
import '../cubit/retirada_cubit.dart';
import '../cubit/retirada_state.dart';
import '../../veiculos/data/veiculo_repository.dart';
import '../data/jornada_repository.dart';
import '../data/veiculo.dart';
import 'widgets/cartao_do_veiculo.dart';

class RetiradaPage extends StatelessWidget {
  const RetiradaPage({super.key});

  static Route<bool> rota() => MaterialPageRoute(builder: (_) => const RetiradaPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          RetiradaCubit(context.read<JornadaRepository>(), context.read<VeiculoRepository>())..carregarVeiculos(),
      child: const _RetiradaView(),
    );
  }
}

class _RetiradaView extends StatefulWidget {
  const _RetiradaView();

  @override
  State<_RetiradaView> createState() => _RetiradaViewState();
}

class _RetiradaViewState extends State<_RetiradaView> {
  final _formulario = GlobalKey<FormState>();
  final _objetivo = TextEditingController();
  final _km = TextEditingController();

  Veiculo? _veiculo;
  bool _termoAceito = false;
  bool _mostrarErroDoTermo = false;

  @override
  void dispose() {
    _objetivo.dispose();
    _km.dispose();
    super.dispose();
  }

  void _selecionar(Veiculo veiculo) {
    setState(() {
      _veiculo = veiculo;
      _km.text = veiculo.kmAtual.toString();
    });
  }

  void _confirmar() {
    final formularioValido = _formulario.currentState!.validate();
    setState(() => _mostrarErroDoTermo = !_termoAceito);

    if (!formularioValido || !_termoAceito) return;

    context.read<RetiradaCubit>().retirar(
      veiculo: _veiculo!,
      objetivo: _objetivo.text,
      km: int.parse(_km.text),
      termoAceito: _termoAceito,
    );
  }

  void _reagir(BuildContext context, RetiradaState estado) {
    switch (estado) {
      case RetiradaConcluida(:final jornada):
        Aviso.sucesso(context, 'Veículo ${jornada.placa} retirado');
        Navigator.of(context).pop(true);
      case RetiradaPronta(:final mensagemDeErro?):
        Aviso.erro(context, mensagemDeErro);
      case _:
        break;
    }
  }

  String? _validarKm(String? valor) {
    final km = int.tryParse(valor ?? '');
    if (km == null) return 'Informe o km do hodômetro';
    if (km < _veiculo!.kmAtual) return 'Deve ser no mínimo ${_veiculo!.kmAtual} km';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Retirar veículo')),
      body: BlocConsumer<RetiradaCubit, RetiradaState>(
        listener: _reagir,
        builder: (context, estado) => switch (estado) {
          RetiradaCarregando() || RetiradaConcluida() => const Center(child: CircularProgressIndicator()),
          RetiradaErroAoCarregar(:final mensagem) => ErroAoCarregar(
            mensagem: mensagem,
            aoTentarNovamente: context.read<RetiradaCubit>().carregarVeiculos,
          ),
          RetiradaPronta(:final veiculos, :final enviando) => _formularioDeRetirada(veiculos, enviando),
        },
      ),
    );
  }

  Widget _formularioDeRetirada(List<Veiculo> veiculos, bool enviando) {
    final textos = Theme.of(context).textTheme;
    final veiculo = _veiculo;

    return Form(
      key: _formulario,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Escolha o veículo', style: textos.titleMedium),
                  const SizedBox(height: 12),
                  if (veiculos.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Nenhum veículo disponível no momento', textAlign: TextAlign.center),
                      ),
                    ),
                  for (final opcao in veiculos) ...[
                    CartaoDoVeiculo(
                      veiculo: opcao,
                      selecionado: opcao.id == veiculo?.id,
                      aoSelecionar: enviando ? null : () => _selecionar(opcao),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (veiculo != null) ...[
                    const SizedBox(height: 12),
                    Text('Dados da retirada', style: textos.titleMedium),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _objetivo,
                      enabled: !enviando,
                      maxLength: 255,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Objetivo da viagem',
                        hintText: 'Ex.: Visita técnica ao cliente',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      validator: (valor) =>
                          (valor == null || valor.trim().isEmpty) ? 'Informe o objetivo da viagem' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _km,
                      enabled: !enviando,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Km do hodômetro',
                        suffixText: 'km',
                        prefixIcon: Icon(Icons.speed),
                      ),
                      validator: _validarKm,
                    ),
                    const SizedBox(height: 16),
                    _TermoDeResponsabilidade(
                      aceito: _termoAceito,
                      mostrarErro: _mostrarErroDoTermo,
                      aoMudar: enviando
                          ? null
                          : (aceito) => setState(() {
                              _termoAceito = aceito;
                              if (aceito) _mostrarErroDoTermo = false;
                            }),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: enviando ? null : _confirmar,
                      icon: enviando
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                          : const Icon(Icons.key_outlined),
                      label: const Text('Confirmar retirada'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermoDeResponsabilidade extends StatelessWidget {
  const _TermoDeResponsabilidade({required this.aceito, required this.mostrarErro, required this.aoMudar});

  final bool aceito;
  final bool mostrarErro;
  final ValueChanged<bool>? aoMudar;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: aceito,
              onChanged: aoMudar == null ? null : (valor) => aoMudar!(valor ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: const Text('Termo de responsabilidade'),
              subtitle: const Text(
                'Declaro que recebi o veículo em boas condições e me responsabilizo pelo seu uso '
                'durante a jornada, seguindo as regras de uso da frota.',
              ),
            ),
            if (mostrarErro)
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: Text(
                  'Aceite o termo para retirar o veículo',
                  style: TextStyle(color: cores.error, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
