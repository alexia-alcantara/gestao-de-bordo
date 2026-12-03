package br.com.gestaodebordo.api.usuario.dto;

import br.com.gestaodebordo.api.usuario.PerfilUsuario;
import br.com.gestaodebordo.api.usuario.Usuario;

import java.time.OffsetDateTime;

public record UsuarioResponse(
        Long id,
        String nome,
        String email,
        PerfilUsuario perfil,
        Boolean ativo,
        OffsetDateTime criadoEm
) {

    public static UsuarioResponse de(Usuario usuario) {
        return new UsuarioResponse(
                usuario.getId(),
                usuario.getNome(),
                usuario.getEmail(),
                usuario.getPerfil(),
                usuario.getAtivo(),
                usuario.getCriadoEm()
        );
    }
}
