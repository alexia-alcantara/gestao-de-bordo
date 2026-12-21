# Diário de Bordo 🚗

![Java](https://img.shields.io/badge/Java-21-orange)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.2-6DB33F)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-336791)
![Flutter](https://img.shields.io/badge/Flutter-3.38-02569B)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED)

Aplicativo de controle de frota que substitui o **termo de responsabilidade em papel** usado na retirada de carros corporativos.

O técnico registra pelo celular a retirada do veículo, a chegada e a saída de casa (com **foto do hodômetro** e **localização**), a chegada na empresa e a devolução. O gestor acompanha as jornadas de toda a equipe e mantém o cadastro da frota.

> Projeto pessoal, construído do zero para aprofundar meus conhecimentos em back-end (Java, banco de dados e Docker), a partir de um problema real: o controle de carros feito em papel numa empresa de assistência técnica.

## O problema

Hoje o controle é feito num formulário impresso: quem retirou o carro, km de saída, horário, km de chegada. Isso traz alguns problemas:

- não há como saber **quem estava com o carro** num dia e horário sem procurar papel por papel
- o km é anotado à mão, sem prova, e erros só aparecem muito depois
- quando o carro dorme na casa do técnico, não existe registro de onde ele ficou

## A solução

- Cada uso do carro vira uma **jornada**, com uma linha do tempo de registros
- Os registros seguem uma **ordem obrigatória** validada pela API (não dá para "chegar em casa" sem ter saído da empresa)
- Ao chegar e ao sair de casa, o app exige **foto do hodômetro** e **localização GPS**
- O km nunca pode diminuir, e cada registro guarda data e hora exatas

## Telas

| Login | Início | Jornada em andamento |
|---|---|---|
| ![Login](docs/imagens/login.png) | ![Início](docs/imagens/inicio.png) | ![Jornada](docs/imagens/jornada.png) |

| Linha do tempo com fotos | Histórico (gestor) | Veículos |
|---|---|---|
| ![Linha do tempo](docs/imagens/linha-do-tempo.png) | ![Histórico](docs/imagens/historico.png) | ![Veículos](docs/imagens/veiculos.png) |

## Funcionalidades

**Técnico**
- Login com e-mail e senha
- Retirada do veículo com aceite do termo de responsabilidade
- Registro de chegada e saída de casa com foto do hodômetro e GPS
- Registro de chegada na empresa e devolução com ocorrências
- Linha do tempo da jornada atual, com fotos e localização
- Histórico das próprias viagens

**Gestor**
- Tudo o que o técnico faz
- Histórico de jornadas de toda a equipe
- Cadastro e edição de veículos
- Cadastro de usuários (pela API)

## Arquitetura

```mermaid
flowchart LR
    App["App Flutter<br/>(Android, iOS e Web)"] -- "HTTPS + JWT" --> API["API REST<br/>Java 21 + Spring Boot"]
    API -- "JPA / Hibernate" --> DB[("PostgreSQL")]
    API -- "SDK S3" --> Storage[("Storage S3<br/>fotos do hodômetro")]
    App -. "link temporário" .-> Storage
```

A API é organizada **por funcionalidade** (`veiculo`, `usuario`, `jornada`, `auth`), e cada uma segue as mesmas camadas:

```
Controller  →  recebe a requisição HTTP e devolve DTOs
Service     →  regras de negócio e transações
Repository  →  acesso ao banco (Spring Data JPA)
Entidade    →  dados e comportamento do domínio
```

### Sequência dos registros de uma jornada

```mermaid
stateDiagram-v2
    [*] --> Retirada
    Retirada --> ChegadaEmCasa
    Retirada --> ChegadaNaEmpresa
    Retirada --> Devolucao
    ChegadaEmCasa --> SaidaDeCasa
    SaidaDeCasa --> ChegadaEmCasa
    SaidaDeCasa --> ChegadaNaEmpresa
    ChegadaNaEmpresa --> Devolucao
    Devolucao --> [*]
```

`ChegadaEmCasa` e `SaidaDeCasa` exigem foto do hodômetro e localização.

## Destaques técnicos

- **Regras de negócio no service**, protegidas por testes unitários (JUnit 5, Mockito e AssertJ): um técnico só pode ter uma jornada aberta, um carro só pode estar com uma pessoa, o km não pode diminuir e a sequência dos registros é validada
- **Garantias também no banco**: índices únicos parciais impedem duas jornadas abertas para o mesmo carro ou para o mesmo técnico, mesmo em requisições simultâneas
- **Autenticação stateless com JWT** (Spring Security + OAuth2 Resource Server), senhas com **BCrypt** e permissões por perfil (`TECNICO` e `GESTOR`)
- **Migrations versionadas com Flyway**; o Hibernate só valida o esquema (`ddl-auto=validate`)
- **Fotos fora do banco**: enviadas para um storage compatível com Amazon S3, com acesso por **links temporários assinados** (presigned URLs). O upload só acontece depois de todas as validações, para não deixar arquivos órfãos
- **Histórico paginado** com Spring Data (`Pageable`) e **problema N+1 resolvido** com `@EntityGraph` e `@BatchSize`: a listagem caiu de mais de 10 consultas para 2
- **Tratamento de erros padronizado** com `@RestControllerAdvice`: cada situação devolve o status certo (400, 401, 403, 404 e 409) e uma mensagem clara
- **Datas sempre em UTC** na API, convertidas para o fuso de quem está vendo no app
- **Configuração por variáveis de ambiente**: o mesmo código roda local ou na nuvem
- **App Flutter** organizado por funcionalidade, com gerenciamento de estado com **Bloc/Cubit**, Dio com interceptor do token e armazenamento seguro do login

## Stack

| Camada | Tecnologias |
|---|---|
| API | Java 21, Spring Boot 4.2, Spring Web MVC, Spring Data JPA, Spring Security, Bean Validation |
| Banco | PostgreSQL 17, Flyway |
| Fotos | Storage S3 (RustFS em desenvolvimento), AWS SDK v2 |
| Documentação | OpenAPI / Swagger (springdoc) |
| Testes | JUnit 5, Mockito, AssertJ |
| App | Flutter 3.38, Dart 3.10, flutter_bloc, Dio, flutter_secure_storage, image_picker, geolocator |
| Ambiente | Docker e Docker Compose |

## Endpoints

| Método | Rota | Quem pode | Descrição |
|---|---|---|---|
| `POST` | `/auth/login` | todos | Login, devolve o token JWT |
| `GET` | `/veiculos` | logados | Lista a frota |
| `POST` `PUT` `DELETE` | `/veiculos` | gestor | Cadastra, edita e exclui veículos |
| `GET` `POST` `PUT` `DELETE` | `/usuarios` | gestor | Gerencia usuários |
| `POST` | `/jornadas/retirada` | logados | Retira um veículo e abre a jornada |
| `GET` | `/jornadas/atual` | logados | Jornada aberta do usuário |
| `POST` | `/jornadas/atual/registros` | logados | Registra chegada ou saída (com foto e GPS) |
| `POST` | `/jornadas/atual/devolucao` | logados | Devolve o veículo e fecha a jornada |
| `GET` | `/jornadas` | logados | Histórico paginado (`?todas=true` só para gestor) |

A documentação completa fica no Swagger: `http://localhost:8080/swagger-ui.html`.

## Estrutura do projeto

```
gestao-de-bordo/
├── api/                    # API em Java + Spring Boot
│   └── src/main/
│       ├── java/.../api/
│       │   ├── auth/           # login e token JWT
│       │   ├── jornada/        # jornadas, registros e regras de sequência
│       │   ├── usuario/        # usuários e perfis
│       │   ├── veiculo/        # cadastro da frota
│       │   └── compartilhado/  # configuração, erros e storage de fotos
│       └── resources/db/migration/  # migrations do Flyway
├── app/                    # App em Flutter
│   └── lib/
│       ├── core/           # cliente da API, configuração e componentes de tela
│       └── features/       # auth, inicio, jornada, historico, veiculos
├── docs/                   # referência visual e imagens
└── docker-compose.yml      # PostgreSQL e storage de fotos
```

## Como rodar

### Pré-requisitos

- Docker e Docker Compose
- JDK 21
- Flutter 3.38 ou mais recente

### 1. Banco de dados e storage

```bash
docker compose up -d
```

Sobe o PostgreSQL (porta 5432) e o RustFS (porta 9000, painel em `http://localhost:9001`).

No painel do RustFS (usuário `gestao`, senha `gestao-fotos-local`), crie um bucket chamado **`fotos-hodometro`**.

### 2. API

```bash
cd api
./mvnw spring-boot:run
```

O Flyway cria as tabelas na primeira execução. A API sobe em `http://localhost:8080`.

### 3. Primeiro gestor

O cadastro de usuários é restrito a gestores. Para o primeiro acesso, defina estas variáveis de ambiente antes de iniciar a API:

| Variável | Exemplo |
|---|---|
| `GESTOR_INICIAL_EMAIL` | `gestor@demo.com` |
| `GESTOR_INICIAL_SENHA` | uma senha forte |

Ao iniciar, a API cria esse gestor **somente se ainda não existir nenhum**. A senha é guardada com BCrypt e nunca fica no código. Com esse login, os outros usuários são cadastrados pelo Swagger (`POST /usuarios`).

### 4. App

```bash
cd app
flutter pub get
flutter run -d chrome
```

Para apontar o app para outro endereço da API:

```bash
flutter run --dart-define=URL_DA_API=https://endereco-da-api
```

### Testes

```bash
cd api
./mvnw test
```

### Variáveis de ambiente

Todas têm valores padrão para desenvolvimento (veja `.env.example`). Em produção, devem ser definidas:

| Variável | Para que serve |
|---|---|
| `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` | Acesso ao PostgreSQL |
| `JWT_SECRET` | Chave que assina os tokens |
| `STORAGE_ENDPOINT`, `STORAGE_ACCESS_KEY`, `STORAGE_SECRET_KEY` | Storage S3 das fotos |
| `CORS_ORIGENS` | Endereços autorizados a chamar a API pelo navegador |
| `GESTOR_INICIAL_EMAIL`, `GESTOR_INICIAL_SENHA` | Primeiro gestor, criado só com o banco sem gestores |

## Próximos passos

- [ ] Deploy da API, do banco e do storage na nuvem
- [ ] Busca "quem estava com o carro?" por placa, data e hora
- [ ] Exportar o histórico em Excel/CSV
- [ ] Leitura automática do km pela foto do hodômetro, com IA
- [ ] Alertas: km sem registro entre jornadas, jornada aberta há muito tempo e revisão por km
- [ ] Modo offline no app, sincronizando quando a internet voltar

## Autora

**Allexia Alcantara**, desenvolvedora front-end aprofundando em back-end.

[LinkedIn](https://www.linkedin.com/in/allexia-alcantara-79126871/) · [GitHub](https://github.com/alexia-alcantara)
