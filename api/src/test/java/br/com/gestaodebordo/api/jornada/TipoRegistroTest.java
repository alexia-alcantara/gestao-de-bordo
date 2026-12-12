package br.com.gestaodebordo.api.jornada;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class TipoRegistroTest {

    @Test
    void retiradaPermiteChegadaEmCasaChegadaNaEmpresaOuDevolucao() {
        assertThat(TipoRegistro.RETIRADA.permiteEmSeguida(TipoRegistro.CHEGADA_CASA)).isTrue();
        assertThat(TipoRegistro.RETIRADA.permiteEmSeguida(TipoRegistro.CHEGADA_EMPRESA)).isTrue();
        assertThat(TipoRegistro.RETIRADA.permiteEmSeguida(TipoRegistro.DEVOLUCAO)).isTrue();
    }

    @Test
    void chegadaEmCasaSoPermiteSaidaDeCasa() {
        assertThat(TipoRegistro.CHEGADA_CASA.permiteEmSeguida(TipoRegistro.SAIDA_CASA)).isTrue();
        assertThat(TipoRegistro.CHEGADA_CASA.permiteEmSeguida(TipoRegistro.CHEGADA_EMPRESA)).isFalse();
        assertThat(TipoRegistro.CHEGADA_CASA.permiteEmSeguida(TipoRegistro.DEVOLUCAO)).isFalse();
    }

    @Test
    void saidaDeCasaNaoPermiteDevolucaoDireta() {
        assertThat(TipoRegistro.SAIDA_CASA.permiteEmSeguida(TipoRegistro.DEVOLUCAO)).isFalse();
    }

    @Test
    void depoisDaDevolucaoNadaEPermitido() {
        for (TipoRegistro tipo : TipoRegistro.values()) {
            assertThat(TipoRegistro.DEVOLUCAO.permiteEmSeguida(tipo)).isFalse();
        }
    }

    @Test
    void soOsRegistrosDeCasaExigemLocalizacao() {
        assertThat(TipoRegistro.CHEGADA_CASA.exigeLocalizacao()).isTrue();
        assertThat(TipoRegistro.SAIDA_CASA.exigeLocalizacao()).isTrue();
        assertThat(TipoRegistro.RETIRADA.exigeLocalizacao()).isFalse();
        assertThat(TipoRegistro.CHEGADA_EMPRESA.exigeLocalizacao()).isFalse();
        assertThat(TipoRegistro.DEVOLUCAO.exigeLocalizacao()).isFalse();
    }
}
