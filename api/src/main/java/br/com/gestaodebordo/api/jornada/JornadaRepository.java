package br.com.gestaodebordo.api.jornada;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface JornadaRepository extends JpaRepository<Jornada, Long> {

    boolean existsByVeiculoIdAndStatus(Long veiculoId, StatusJornada status);

    boolean existsByUsuarioIdAndStatus(Long usuarioId, StatusJornada status);

    Optional<Jornada> findByUsuarioIdAndStatus(Long usuarioId, StatusJornada status);
}
