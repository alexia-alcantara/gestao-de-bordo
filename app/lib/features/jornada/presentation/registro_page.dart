import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/localizacao/servico_de_localizacao.dart';
import '../../../core/ui/aviso.dart';
import '../cubit/registro_cubit.dart';
import '../cubit/registro_state.dart';
import '../data/jornada.dart';
import '../data/jornada_repository.dart';

class RegistroPage extends StatelessWidget {
  const RegistroPage({super.key, required this.jornada, required this.tipo});

  final Jornada jornada;
  final TipoRegistro tipo;

  static Route<bool> rota({required Jornada jornada, required TipoRegistro tipo}) =>
      MaterialPageRoute(builder: (_) => RegistroPage(jornada: jornada, tipo: tipo));

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegistroCubit(context.read<JornadaRepository>(), ServicoDeLocalizacao(), tipo),
      child: _RegistroView(jornada: jornada, tipo: tipo),
    );
  }
}

class _RegistroView extends StatefulWidget {
  const _RegistroView({required this.jornada, required this.tipo});

  final Jornada jornada;
  final TipoRegistro tipo;

  @override
  State<_RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<_RegistroView> {
  final _formulario = GlobalKey<FormState>();
  late final _km = TextEditingController(text: widget.jornada.kmAtual.toString());
  final _ocorrencia = TextEditingController();

  FotoDoHodometro? _foto;
  bool _mostrarErroDaFoto = false;

  bool get _ehDevolucao => widget.tipo == TipoRegistro.devolucao;
  bool get _exigeFoto => widget.tipo.exigeFotoELocalizacao;

  @override
  void dispose() {
    _km.dispose();
    _ocorrencia.dispose();
    super.dispose();
  }

  Future<void> _tirarFoto() async {
    final arquivo = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 85);
    if (arquivo == null) return;

    final bytes = await arquivo.readAsBytes();
    setState(() {
      _foto = FotoDoHodometro(bytes: bytes, nomeDoArquivo: arquivo.name);
      _mostrarErroDaFoto = false;
    });
  }

  void _confirmar() {
    final formularioValido = _formulario.currentState!.validate();
    final faltaFoto = _exigeFoto && _foto == null;
    setState(() => _mostrarErroDaFoto = faltaFoto);

    if (!formularioValido || faltaFoto) return;

    final ocorrencia = _ocorrencia.text.trim();

    context.read<RegistroCubit>().registrar(
      km: int.parse(_km.text),
      ocorrencia: ocorrencia.isEmpty ? null : ocorrencia,
      foto: _foto,
    );
  }

  void _reagir(BuildContext context, RegistroState estado) {
    switch (estado) {
      case RegistroConcluido(:final jornada):
        Aviso.sucesso(
          context,
          _ehDevolucao ? 'Veículo ${jornada.placa} devolvido' : '${widget.tipo.descricao} registrada',
        );
        Navigator.of(context).pop(true);
      case RegistroPreenchendo(:final mensagemDeErro?):
        Aviso.erro(context, mensagemDeErro);
      case _:
        break;
    }
  }

  String? _validarKm(String? valor) {
    final km = int.tryParse(valor ?? '');
    final kmMinimo = widget.jornada.kmAtual;

    if (km == null) return 'Informe o km do hodômetro';
    if (km < kmMinimo) return 'Deve ser no mínimo $kmMinimo km';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final jornada = widget.jornada;

    return Scaffold(
      appBar: AppBar(title: Text(widget.tipo.descricao)),
      body: BlocConsumer<RegistroCubit, RegistroState>(
        listener: _reagir,
        builder: (context, estado) {
          final enviando = estado is RegistroPreenchendo && estado.enviando;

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
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.directions_car_filled),
                            title: Text(jornada.placa, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${jornada.modelo} · último km: ${jornada.kmAtual}'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text('Km do hodômetro agora', style: textos.titleMedium),
                        const SizedBox(height: 12),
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
                        if (_exigeFoto) ...[
                          const SizedBox(height: 16),
                          Text('Foto do hodômetro', style: textos.titleMedium),
                          const SizedBox(height: 12),
                          _CampoDaFoto(
                            foto: _foto,
                            mostrarErro: _mostrarErroDaFoto,
                            aoTirarFoto: enviando ? null : _tirarFoto,
                          ),
                          const SizedBox(height: 16),
                          const _AvisoDeLocalizacao(),
                        ],
                        if (_ehDevolucao) ...[
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _ocorrencia,
                            enabled: !enviando,
                            maxLines: 3,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Ocorrência (opcional)',
                              hintText: 'Ex.: Pneu dianteiro calibrado, luz do painel acesa',
                              prefixIcon: Icon(Icons.report_outlined),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: enviando ? null : _confirmar,
                          icon: enviando
                              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                              : Icon(_ehDevolucao ? Icons.key_off_outlined : Icons.check),
                          label: Text(_ehDevolucao ? 'Confirmar devolução' : 'Confirmar registro'),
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

class _CampoDaFoto extends StatelessWidget {
  const _CampoDaFoto({required this.foto, required this.mostrarErro, required this.aoTirarFoto});

  final FotoDoHodometro? foto;
  final bool mostrarErro;
  final VoidCallback? aoTirarFoto;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final fotoTirada = foto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fotoTirada != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(fotoTirada.bytes, height: 200, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: aoTirarFoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(fotoTirada == null ? 'Registrar foto' : 'Trocar foto'),
        ),
        if (mostrarErro)
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 8),
            child: Text(
              'Foto do hodômetro obrigatória',
              style: TextStyle(color: cores.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _AvisoDeLocalizacao extends StatelessWidget {
  const _AvisoDeLocalizacao();

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 20, color: cores.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'A localização é registrada ao confirmar',
            style: TextStyle(color: cores.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
