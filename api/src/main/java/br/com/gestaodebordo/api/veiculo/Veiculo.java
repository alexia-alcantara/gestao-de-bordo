package br.com.gestaodebordo.api.veiculo;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;

import java.time.OffsetDateTime;

@Entity
@Table(name = "veiculo")
public class Veiculo {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 7)
    private String placa;

    @Column(nullable = false, length = 80)
    private String modelo;

    @Column(name = "km_atual", nullable = false)
    private Integer kmAtual;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private StatusVeiculo status;

    @Column(name = "criado_em", nullable = false, updatable = false)
    private OffsetDateTime criadoEm;

    protected Veiculo() {
    }

    public Veiculo(String placa, String modelo, Integer kmAtual) {
        this.placa = placa;
        this.modelo = modelo;
        this.kmAtual = kmAtual;
        this.status = StatusVeiculo.DISPONIVEL;
    }

    @PrePersist
    private void registrarCriacao() {
        this.criadoEm = OffsetDateTime.now();
    }

    public void atualizar(String placa, String modelo, Integer kmAtual) {
        this.placa = placa;
        this.modelo = modelo;
        this.kmAtual = kmAtual;
    }

    public boolean estaEmUso() {
        return status == StatusVeiculo.EM_USO;
    }

    public boolean estaDisponivel() {
        return status == StatusVeiculo.DISPONIVEL;
    }

    public void iniciarUso(Integer km) {
        this.kmAtual = km;
        this.status = StatusVeiculo.EM_USO;
    }

    public void registrarKm(Integer km) {
        this.kmAtual = km;
    }

    public void liberar(Integer km) {
        this.kmAtual = km;
        this.status = StatusVeiculo.DISPONIVEL;
    }

    public Long getId() {
        return id;
    }

    public String getPlaca() {
        return placa;
    }

    public String getModelo() {
        return modelo;
    }

    public Integer getKmAtual() {
        return kmAtual;
    }

    public StatusVeiculo getStatus() {
        return status;
    }

    public OffsetDateTime getCriadoEm() {
        return criadoEm;
    }
}
