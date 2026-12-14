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
- ana.paula@empresa.com / Troque@123 (GESTOR)
- marcos.lima@empresa.com / Senha@2026 (TECNICO)

## Andamento
Fases 1 a 4 prontas na API (CRUD, login/perfis, jornada, foto do hodômetro).
Fase 5 (app Flutter) em andamento: login e tela inicial prontos.
Próximo: componente de aviso `app/lib/core/ui/aviso.dart`, depois as telas da jornada.
Tarefas no Notion: página "Diário de Bordo — App de Controle de Frota".
