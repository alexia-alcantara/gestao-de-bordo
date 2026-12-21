package br.com.gestaodebordo.api.jornada;

import br.com.gestaodebordo.api.usuario.Usuario;
import br.com.gestaodebordo.api.veiculo.Veiculo;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import org.hibernate.annotations.BatchSize;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "jornada")
public class Jornada {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id")
    private Usuario usuario;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "veiculo_id")
    private Veiculo veiculo;

    @Column(nullable = false)
    private String objetivo;

    @Column(name = "termo_aceito_em", nullable = false, updatable = false)
    private OffsetDateTime termoAceitoEm;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatusJornada status;

    @Column(columnDefinition = "text")
    private String ocorrencia;

    @Column(name = "iniciada_em", nullable = false, updatable = false)
    private OffsetDateTime iniciadaEm;

    @Column(name = "encerrada_em")
    private OffsetDateTime encerradaEm;

    @OneToMany(mappedBy = "jornada", cascade = CascadeType.ALL)
    @OrderBy("registradoEm")
    @BatchSize(size = 20)
    private List<Registro> registros = new ArrayList<>();

    protected Jornada() {
    }

    public Jornada(Usuario usuario, Veiculo veiculo, String objetivo) {
        OffsetDateTime agora = OffsetDateTime.now();
        this.usuario = usuario;
        this.veiculo = veiculo;
        this.objetivo = objetivo;
        this.termoAceitoEm = agora;
        this.iniciadaEm = agora;
        this.status = StatusJornada.ABERTA;
    }

    public void registrar(TipoRegistro tipo, Integer km, BigDecimal latitude, BigDecimal longitude, String fotoChave) {
        registros.add(new Registro(this, tipo, km, latitude, longitude, fotoChave));
    }

    public void encerrar(String ocorrencia) {
        this.ocorrencia = ocorrencia;
        this.status = StatusJornada.FECHADA;
        this.encerradaEm = OffsetDateTime.now();
    }

    public boolean estaAberta() {
        return status == StatusJornada.ABERTA;
    }

    public Registro ultimoRegistro() {
        return registros.getLast();
    }

    public int kmPercorrido() {
        return ultimoRegistro().getKm() - registros.getFirst().getKm();
    }

    public Long getId() {
        return id;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public Veiculo getVeiculo() {
        return veiculo;
    }

    public String getObjetivo() {
        return objetivo;
    }

    public OffsetDateTime getTermoAceitoEm() {
        return termoAceitoEm;
    }

    public StatusJornada getStatus() {
        return status;
    }

    public String getOcorrencia() {
        return ocorrencia;
    }

    public OffsetDateTime getIniciadaEm() {
        return iniciadaEm;
    }

    public OffsetDateTime getEncerradaEm() {
        return encerradaEm;
    }

    public List<Registro> getRegistros() {
        return registros;
    }
}