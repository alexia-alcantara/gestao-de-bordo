# Diário de Bordo 🚗

App de controle de frota para substituir o termo de responsabilidade em papel no uso de carros corporativos.

O técnico registra a retirada do carro, a chegada e a saída de casa (com foto do hodômetro e localização) e a devolução. O gestor acompanha as jornadas, o histórico de cada veículo e descobre quem estava com o carro em qualquer data e hora.

## Funcionalidades

- Retirada do veículo com aceite do termo de responsabilidade
- Jornada casa ↔ empresa com foto do hodômetro e localização
- Devolução com km final e registro de ocorrências
- Histórico de jornadas por veículo e por motorista
- Busca "quem estava com o carro?" por placa, data e hora
- Alertas de km inconsistente e de manutenção

## Stack

| Camada | Tecnologia |
|---|---|
| API | Java 21 + Spring Boot |
| Banco | PostgreSQL + Flyway |
| Fotos | MinIO |
| Ambiente | Docker + docker-compose |
| App | Flutter |

## Estrutura

```
gestao-de-bordo/
├── api/                 # Back-end em Spring Boot
├── app/                 # App mobile em Flutter
└── docker-compose.yml   # Postgres, MinIO e API
```

## Como rodar

> Em construção.

## Status

🚧 Em desenvolvimento
