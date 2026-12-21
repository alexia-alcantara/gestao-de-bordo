import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ui/aviso.dart';
import '../../jornada/data/veiculo.dart';
import '../cubit/formulario_de_veiculo_cubit.dart';
import '../cubit/formulario_de_veiculo_state.dart';
import '../data/veiculo_repository.dart';

class FormularioDeVeiculoPage extends StatelessWidget {
  const FormularioDeVeiculoPage({super.key, this.veiculo});

  final Veiculo? veiculo;

  static Route<bool> rota({Veiculo? veiculo}) =>
      MaterialPageRoute(builder: (_) => FormularioDeVeiculoPage(veiculo: veiculo));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FormularioDeVeiculoCubit(context.read<VeiculoRepository>(), veiculoEmEdicao: veiculo),
      child: _FormularioView(veiculo: veiculo),
    );
  }
}

class _FormularioView extends StatefulWidget {
  const _FormularioView({required this.veiculo});

  final Veiculo? veiculo;

  @override
  State<_FormularioView> createState() => _FormularioViewState();
}

class _FormularioViewState extends State<_FormularioView> {
  static final _formatoDaPlaca = RegExp(r'^[A-Z]{3}-?\d[A-Z0-9]\d{2}$');

  final _formulario = GlobalKey<FormState>();
  late final _placa = TextEditingController(text: widget.veiculo?.placa);
  late final _modelo = TextEditingController(text: widget.veiculo?.modelo);
  late final _km = TextEditingController(text: widget.veiculo?.kmAtual.toString());

  bool get _ehEdicao => widget.veiculo != null;

  @override
  void dispose() {
    _placa.dispose();
    _modelo.dispose();
    _km.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formulario.currentState!.validate()) return;

    context.read<FormularioDeVeiculoCubit>().salvar(
      placa: _placa.text.trim(),
      modelo: _modelo.text.trim(),
      kmAtual: int.parse(_km.text),
    );
  }

  void _reagir(BuildContext context, FormularioDeVeiculoState estado) {
    switch (estado) {
      case FormularioSalvo(:final veiculo):
        Aviso.sucesso(context, 'Veículo ${veiculo.placa} ${_ehEdicao ? 'atualizado' : 'cadastrado'}');
        Navigator.of(context).pop(true);
      case FormularioPreenchendo(:final mensagemDeErro?):
        Aviso.erro(context, mensagemDeErro);
      case _:
        break;
    }
  }

  String? _validarPlaca(String? valor) {
    final placa = valor?.trim() ?? '';
    if (placa.isEmpty) return 'Informe a placa';
    if (!_formatoDaPlaca.hasMatch(placa)) return 'Use o formato ABC1D23 ou ABC-1234';
    return null;
  }

  String? _validarKm(String? valor) {
    final km = int.tryParse(valor ?? '');
    final kmMinimo = widget.veiculo?.kmAtual ?? 0;

    if (km == null) return 'Informe o km atual';
    if (km < kmMinimo) return 'Deve ser no mínimo $kmMinimo km';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_ehEdicao ? 'Editar veículo' : 'Novo veículo')),
      body: BlocConsumer<FormularioDeVeiculoCubit, FormularioDeVeiculoState>(
        listener: _reagir,
        builder: (context, estado) {
          final enviando = estado is FormularioPreenchendo && estado.enviando;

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
                        TextFormField(
                          controller: _placa,
                          enabled: !enviando,
                          maxLength: 8,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            TextInputFormatter.withFunction(
                              (_, novo) => novo.copyWith(text: novo.text.toUpperCase()),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Placa',
                            hintText: 'ABC1D23',
                            prefixIcon: Icon(Icons.pin_outlined),
                          ),
                          validator: _validarPlaca,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _modelo,
                          enabled: !enviando,
                          maxLength: 80,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Modelo',
                            hintText: 'Ex.: Onix Plus',
                            prefixIcon: Icon(Icons.directions_car_outlined),
                          ),
                          validator: (valor) =>
                              (valor == null || valor.trim().isEmpty) ? 'Informe o modelo' : null,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _km,
                          enabled: !enviando,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            labelText: 'Km atual',
                            suffixText: 'km',
                            prefixIcon: Icon(Icons.speed),
                          ),
                          validator: _validarKm,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: enviando ? null : _salvar,
                          icon: enviando
                              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                              : const Icon(Icons.check),
                          label: Text(_ehEdicao ? 'Salvar alterações' : 'Cadastrar veículo'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
