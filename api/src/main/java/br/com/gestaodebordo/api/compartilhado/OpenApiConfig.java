package br.com.gestaodebordo.api.compartilhado.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI gestaoDeBordoOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("Gestão de Bordo API")
                        .description("API de controle de frota: veículos, usuários e jornadas de uso dos carros corporativos.")
                        .version("0.1.0"));
    }
}
