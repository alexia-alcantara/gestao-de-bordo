package br.com.gestaodebordo.api.jornada;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface JornadaRepository extends JpaRepository<Jornada, Long> {

    boolean existsByVeiculoIdAndStatus(Long veiculoId, StatusJornada status);

    boolean existsByUsuarioIdAndStatus(Long usuarioId, StatusJornada status);

    Optional<Jornada> findByUsuarioIdAndStatus(Long usuarioId, StatusJornada status);

    @EntityGraph(attributePaths = {"usuario", "veiculo"})
    Page<Jornada> findByUsuarioId(Long usuarioId, Pageable pagina);

    @Override
    @EntityGraph(attributePaths = {"usuario", "veiculo"})
    Page<Jornada> findAll(Pageable pagina);
}