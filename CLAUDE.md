# Gestão de Bordo — App de controle de frota

Projeto de estudo da Alexia (dev front-end aprendendo back-end Java). Substitui o termo de
responsabilidade em papel para uso de carros corporativos.

## Estrutura
- `api/` — Java 21, Spring Boot 4.2, PostgreSQL 17, Flyway (V1 a V6), Spring Security com JWT (HS256),
  RustFS (S3) para fotos, Swagger em http://localhost:8080/swagger-ui.html
- `app/` — Flutter 3.38, flutter_bloc (Cubit), Dio com interceptor do token, flutter_secure_storage
- `docker-compose.yml` — PostgreSQL (5432) e RustFS (9000 API, 9001 painel)
- `docs/design.md` — referência visual das telas do app (azul #0B4DA2, sem marca de terceiros); seguir ao criar telas

## Organização
- API por funcionalidade: `veiculo/`, `usuario/`, `jornada/`, `auth/`, `compartilhado/` (config, erro, armazenamento)
- App: `lib/core/` (config, api, armazenamento, ui) e `lib/features/` (auth, inicio, ...)

## Convenções
- Código e nomes em português, intuitivos e legíveis; clean code, sem excesso de comentários
- Mensagens de erro curtas e específicas
- Horários sempre em UTC na API
- Ir com calma, um passo de cada vez, explicando o que muda e onde
- Antes de criar uma migration, a API deve estar parada (o DevTools reinicia e roda o arquivo vazio)

## Usuários de teste
Existem só no banco local. Para criar o primeiro gestor, ver "Como rodar" no README.

## Andamento
Fases 1 a 5 prontas. API: CRUD, login/perfis, jornada, foto do hodômetro e histórico paginado
(`GET /jornadas`, com N+1 resolvido). App: login, início com a linha do tempo da jornada, registros
com foto e GPS, devolução, histórico com abas por perfil, veículos com cadastro/edição (gestor) e
barra de navegação inferior.
Demonstração no celular via Cloudflare Tunnel; variáveis de ambiente (CORS_ORIGENS,
STORAGE_ENDPOINT, JWT_SECRET) ficam na configuração do IntelliJ, nunca no código.
Próximo: migration com o gestor inicial e deploy (Render ou AWS) — fase 6.
Tarefas no Notion: página "Diário de Bordo — App de Controle de Frota".
