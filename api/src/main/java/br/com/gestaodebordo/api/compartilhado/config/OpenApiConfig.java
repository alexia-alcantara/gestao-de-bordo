package br.com.gestaodebordo.api.compartilhado.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    private static final String ESQUEMA_TOKEN = "token-jwt";

    @Bean
    public OpenAPI gestaoDeBordoOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("Gestão de Bordo API")
                        .description("API de controle de frota: veículos, usuários e jornadas de uso dos carros corporativos.")
                        .version("0.1.0"))
                .components(new Components()
                        .addSecuritySchemes(ESQUEMA_TOKEN, new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")))
                .addSecurityItem(new SecurityRequirement().addList(ESQUEMA_TOKEN));
    }
}