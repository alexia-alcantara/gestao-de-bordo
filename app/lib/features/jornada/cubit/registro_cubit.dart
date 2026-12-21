import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/mensagem_da_api.dart';
import '../../../core/localizacao/servico_de_localizacao.dart';
import '../data/jornada.dart';
import '../data/jornada_repository.dart';
import 'registro_state.dart';

class RegistroCubit extends Cubit<RegistroState> {
  RegistroCubit(this._jornadaRepository, this._servicoDeLocalizacao, this.tipo) : super(const RegistroPreenchendo());

  final JornadaRepository _jornadaRepository;
  final ServicoDeLocalizacao _servicoDeLocalizacao;
  final TipoRegistro tipo;

  Future<void> registrar({required int km, String? ocorrencia, FotoDoHodometro? foto}) async {
    final estado = state;
    if (estado is! RegistroPreenchendo || estado.enviando) return;

    emit(const RegistroPreenchendo(enviando: true));

    try {
      final jornada = tipo == TipoRegistro.devolucao
          ? await _jornadaRepository.devolver(km: km, ocorrencia: ocorrencia)
          : await _registrarNaJornada(km: km, foto: foto);

      emit(RegistroConcluido(jornada));
    } on LocalizacaoIndisponivel catch (erro) {
      emit(RegistroPreenchendo(mensagemDeErro: erro.mensagem));
    } on DioException catch (erro) {
      emit(RegistroPreenchendo(mensagemDeErro: erro.mensagemDaApi));
    }
  }

  Future<Jornada> _registrarNaJornada({required int km, FotoDoHodometro? foto}) async {
    final localizacao = tipo.exigeFotoELocalizacao ? await _servicoDeLocalizacao.obterAtual() : null;

    return _jornadaRepository.registrar(
      tipo: tipo,
      km: km,
      latitude: localizacao?.latitude,
      longitude: localizacao?.longitude,
      foto: foto,
    );
  }
}
