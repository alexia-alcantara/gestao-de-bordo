# Design do app — Diário de Bordo

Resumo do protótipo visual do app (feito à parte, em imagem). Serve de **referência** para as telas
do Flutter: seguir o layout, a hierarquia e os componentes, adaptando ao que a API já oferece.

- Nome do app: **Diário de Bordo** — subtítulo "Controle de Frota"
- **Sem marca de terceiros**: o protótipo traz logo e nome de uma empresa; não usar. No lugar do logo,
  usar o ícone de carro do app.
- Tela principal: **Jornada do Veículo**, em linha do tempo (ver abaixo)

## Identidade visual

| Elemento | Valor |
|---|---|
| Cor principal | `#0B4DA2` (barra do topo, botões, links, ícones ativos) |
| Fundo das telas | cinza-azulado bem claro (aprox. `#F3F6FB`) |
| Cartões | brancos, cantos arredondados (~16), sombra leve |
| Sucesso | verde (aprox. `#2E7D32`; fundo claro aprox. `#E3F4E5`) |
| Atenção | laranja (aprox. `#F5A623`; fundo claro aprox. `#FDEBD3`) |
| Pendente | cinza (ícones e textos de "Aguardando registro…") |
| Texto | azul-marinho escuro para títulos, cinza para textos secundários |

Os valores "aprox." foram estimados pela imagem; ajustar no tema se necessário.

## Componentes recorrentes

- **Barra do topo** azul `#0B4DA2`, título branco centralizado, seta de voltar à esquerda.
- **Botão principal**: preenchido azul, largura total, cantos bem arredondados, ícone + texto.
- **Botão secundário**: contorno azul, fundo branco, ícone + texto (ex.: "Registrar Foto").
- **Chip de status**: texto verde em fundo verde-claro ("Disponível", "Concluída").
- **Cartão de indicador**: ícone grande colorido, número em destaque, legenda embaixo.
- **Item de lista**: ícone de carro à esquerda, placa em negrito, detalhes em cinza, chip ou seta à direita.
- **Navegação inferior**: Início · Veículos · Histórico · Manutenção · Mais.
- **Avisos**: flutuantes no canto superior direito (`lib/core/ui/aviso.dart`), não no rodapé.

## Telas

### 1. Login
Fundo azul em degradê com ilustração de carro em traço branco. "Diário de Bordo" / "Controle de Frota"
e a frase "Mobilidade sob controle, sempre com você!". Botão "Entrar" e botão de contorno
"Acessar com AD" (login corporativo — **não existe na API ainda**).

### 2. Início (visão do gestor)
"Olá, {nome}!" e "Veja o resumo da sua frota:". Grade 2×2 de indicadores: Veículos, Em uso,
Disponibilidade (%), Em manutenção. Lista "Últimas movimentações" (placa, devolvido/retirado hoje às
hh:mm, por quem, ícone de status) com link "Ver todas". Botão principal **"Nova Utilização"**
(equivale a "Retirar veículo").

### 3. Veículos
Campo "Buscar veículo…". Cartão por veículo: foto, placa, modelo, chip de status, "Km atual" e
"Última vistoria", seta para o detalhe.

### 4. Jornada do Veículo (tela principal — "Em uso")
- Selo verde **"Viagem em andamento"** com ícone de carro
- Placa grande e modelo logo abaixo
- Quadro azul-claro: "Retirada em dd/mm/aaaa - hh:mm por {motorista}"
- **Linha do tempo vertical**, um passo por registro:
  - passo feito: círculo verde com ✓, nome do passo, horário, local (ícone de pino + bairro/cidade)
    e miniatura da **foto do hodômetro** com o km
  - passo pendente: círculo cinza, nome do passo, "Aguardando registro…"
  - linha ligando os passos (verde até o último feito, cinza depois)
- Botão de contorno **"Registrar Foto"** com ícone de câmera

Ligação com a API: cada passo é um `TipoRegistro` (retirada, chegada em casa, saída de casa,
chegada na empresa, devolução). Os passos pendentes vêm de `proximosRegistros`; foto e localização
vêm de `fotoUrl`, `latitude` e `longitude` do registro.

### 5. Vistoria
"Checklist de Vistoria": itens marcáveis (carro limpo, pneus, luzes, freios, nível de combustível,
documentos CRLV), "Adicionar Foto", campo "Observações (opcional)", botão "Salvar Vistoria".
**Não existe na API ainda.**

### 6. Devolução concluída
Tela de sucesso: grande círculo verde com ✓ e traços de comemoração, "Veículo devolvido com
sucesso!", "Obrigado por seguir nossas regras de uso.". Cartão-resumo: placa, duração da jornada e
total percorrido. Botão "Voltar ao Início".

### 7. Histórico
Abas "Minhas Viagens" e "Todos". Item: data • duração, placa, km percorridos, chip "Concluída", seta.
**Endpoint de histórico ainda não existe na API.**

### 8. Manutenção
Cartão laranja de destaque "Manutenção Preventiva — agendada para dd/mm/aaaa (km: N)". Lista
"Histórico de Manutenção" (data, serviço, placa). **Não existe na API ainda.**

## O que já dá para fazer com a API atual

Login, Início (do técnico, com a jornada aberta), Jornada do Veículo, retirada, registros com foto e
GPS e devolução. Indicadores do gestor, histórico, vistoria, manutenção e login com AD dependem de
novos endpoints.
