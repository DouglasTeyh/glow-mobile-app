# Arquitetura

O GLOW adota Clean Architecture com três camadas estritas e organização por feature. A regra de dependência aponta sempre para o domínio: `presentation` e `data` podem importar `domain`, mas `domain` não importa nenhuma das outras duas.

## Camadas

### Presentation

- Widgets, telas e componentes reutilizáveis.
- Gerenciamento de estado e injeção com Riverpod.
- Navegação declarativa com go_router.
- Não acessa Supabase, Drift ou APIs diretamente.
- Consome casos de uso e repositórios expostos por providers.

### Domain

- Dart puro, sem importação de Flutter, Supabase ou Drift.
- Entidades de negócio, interfaces de repositório e casos de uso.
- Cada caso de uso representa uma regra de negócio única e validada.
- Erros de negócio são representados por `Failure` e suas especializações.

### Data

- Implementações concretas das interfaces de repositório.
- Fontes remotas com Supabase e fontes locais com Drift.
- Mapeamento entre registros, DTOs e entidades de domínio.
- Injeção centralizada por providers do Riverpod.

## Estrutura por feature

```text
features/<feature>/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/
│   └── repositories/
└── presentation/
    ├── providers/
    └── screens/
```

## Features

| Feature | Responsabilidade |
| --- | --- |
| auth | Login, Google Sign-In, recuperação de senha e sessão |
| catalog | Busca geolocalizada, salões e catálogo de serviços |
| booking | Matriz de slots, criação de reservas e conflitos |
| payment | Cobrança Pix, QR Code dinâmico e confirmação |
| checkin | Leitura de QR Code e presença no estabelecimento |
| execution | Anotações, fotos, assinatura e conclusão |
| dashboard | Indicadores gerenciais e status de sincronização |
| history | Atendimentos concluídos, recibos e avaliações |
| profile | Dados cadastrais, chave Pix e QR Codes de balcão |

## Núcleo compartilhado

| Pasta | Conteúdo |
| --- | --- |
| `core/config` | Variáveis de ambiente e cliente Supabase |
| `core/constants` | Constantes de negócio e acessibilidade |
| `core/database` | Banco Drift, tabelas locais e fila de sincronização |
| `core/errors` | Hierarquia de falhas de domínio |
| `core/network` | Monitoramento de conectividade |
| `core/security` | Armazenamento seguro de tokens |
| `core/utils` | Formatadores de moeda, data e duração |
| `shared/widgets` | Componentes visuais reutilizáveis |

## Offline-first

O banco local possui três tabelas iniciais:

- `local_establishments`: cache de estabelecimentos para consulta em modo avião.
- `local_services`: cache de serviços e preços.
- `sync_queue_entries`: fila de operações pendentes para sincronização.

Fluxo planejado:

1. A leitura tenta o cache local primeiro e atualiza em segundo plano.
2. Escritas offline entram na fila com entidade, operação e payload.
3. O monitor de conectividade dispara a sincronização quando a rede retorna.
4. Conflitos são resolvidos por versão e horário de atualização.

A fila será conectada aos repositórios na Sprint 2.

## Segurança

- Tokens e chaves locais ficam no Keystore ou Keychain via flutter_secure_storage.
- A chave anônima do Supabase não é um segredo, mas credenciais de gateway Pix e arquivos de assinatura não devem ser versionados.
- O Supabase aplica RLS por perfil e por vínculo com o estabelecimento.
- O cliente nunca recebe dados financeiros de terceiros.

## Tratamento de erros

`Failure` é a classe base selada. Especializações atuais:

- `AuthFailure`
- `ValidationFailure`
- `NetworkFailure`
- `OfflineFailure`
- `ServerFailure`
- `NotFoundFailure`

A camada de apresentação deve converter falhas em mensagens acessíveis ao usuário e nunca exibir stack traces.

## Estratégia de testes

- Domínio: testes unitários de casos de uso e entidades com mocktail.
- Dados: contratos de mapeamento e integrações quando o backend estiver disponível.
- Apresentação: widget tests de fluxos e smoke test das rotas.
- Cobertura mínima: 60% das linhas até a Sprint 3.
