package br.com.gestaodebordo.api.auth.dto;

import java.time.Instant;

public record LoginResponse(String token, String tipo, Instant expiraEm) {

    public static LoginResponse bearer(String token, Instant expiraEm) {
        return new LoginResponse(token, "Bearer", expiraEm);
    }
}