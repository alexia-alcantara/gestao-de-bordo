package br.com.gestaodebordo.api.jornada;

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
import jakarta.persistence.Table;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

@Entity
@Table(name = "registro")
public class Registro {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "jornada_id")
    private Jornada jornada;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private TipoRegistro tipo;

    @Column(nullable = false)
    private Integer km;

    @Column(precision = 9, scale = 6)
    private BigDecimal latitude;

    @Column(precision = 9, scale = 6)
    private BigDecimal longitude;

    @Column(name = "foto_chave")
    private String fotoChave;

    @Column(name = "registrado_em", nullable = false, updatable = false)
    private OffsetDateTime registradoEm;

    protected Registro() {
    }

    Registro(Jornada jornada, TipoRegistro tipo, Integer km, BigDecimal latitude, BigDecimal longitude, String fotoChave) {
        this.jornada = jornada;
        this.tipo = tipo;
        this.km = km;
        this.latitude = latitude;
        this.longitude = longitude;
        this.fotoChave = fotoChave;
        this.registradoEm = OffsetDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public TipoRegistro getTipo() {
        return tipo;
    }

    public Integer getKm() {
        return km;
    }

    public BigDecimal getLatitude() {
        return latitude;
    }

    public BigDecimal getLongitude() {
        return longitude;
    }

    public String getFotoChave() {
        return fotoChave;
    }

    public OffsetDateTime getRegistradoEm() {
        return registradoEm;
    }
}
