package br.com.gestaodebordo.api.usuario.dto;

import br.com.gestaodebordo.api.usuario.PerfilUsuario;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record NovoUsuarioRequest(

        @NotBlank
        @Size(max = 120)
        String nome,

        @NotBlank
        @Email
        String email,

        @NotNull
        PerfilUsuario perfil,

        @NotBlank
        @Size(min = 8, max = 72)
        String senha
) {

    public String emailNormalizado() {
        return email.trim().toLowerCase();
    }
}