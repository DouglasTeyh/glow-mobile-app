# GLOW

Marketplace mobile geolocalizado de beleza e estética com reserva garantida via Pix e arquitetura limpa offline-first.

Projeto acadêmico da disciplina **Programação para Dispositivos Móveis** do curso de **Análise e Desenvolvimento de Sistemas** do **IFPE Campus Palmares**.

- Autor: Douglas Tranquilino
- Repositório: [github.com/DouglasTeyh/glow-mobile-app](https://github.com/DouglasTeyh/glow-mobile-app)
- Protótipo: [Figma - Glow Mobile Prototype](https://www.figma.com/design/3xLmCGjxBTQlFLrVnsJxMY/Glow---Mobile-Prototype)
- Documento: `proposta-glow-mobile-app.pdf`

## Status atual (Entrega Final · Sprint 3)

Aplicativo e backend integrados para demonstração e entrega final do projeto:

- **Arquitetura limpa & roteamento**: módulos separados em `presentation`, `domain` e `data` com `flutter_riverpod` + `go_router` e guarda de acesso por papel (`CUSTOMER`, `EMPLOYEE`, `ESTABLISHMENT_OWNER`, `SUPER_ADMIN`).
- **Design System Monochrome Luxury**: suporte a tema claro/escuro, cápsula de navegação inferior flutuante (`FloatingCapsuleDock`) e acessibilidade (`Semantics` + `Tooltip`).
- **Descoberta geolocalizada**: mapa interativo (`flutter_map`/OSM), filtro Haversine por raio e catálogo carregado da API de produção no Fly.io.
- **Agendamento & Checkout Asaas Split / Pix**: grade de horários sem sobreposição, sinal anti-no-show de 20% ou 100%, QR Code Pix dinâmico e notificação/lembrete local.
- **Check-in QR, execução e recibos PDF**: leitura de QR via `mobile_scanner`, assinatura/execução de atendimento, geração e compartilhamento de recibos em PDF (`pdf`/`printing`).
- **Onboarding B2B2C & gestão financeira**: cadastro de estabelecimento em 4 etapas (banner/logo, titular, equipe e serviços), aprovação no painel `SuperAdmin`, painéis financeiro do Proprietário e do Profissional (`glow-api/`).
- **Persistência local & CI**: cache offline com Drift/SQLite e pipeline GitHub Actions com análise estática e 91 testes automatizados.

> O módulo backend Spring Boot (`glow-api`) acompanha o repositório em [`glow-api/`](glow-api/) e está publicado no Fly.io em `https://glow-api-verdant-stone-2553.fly.dev`.

## Stack

| Camada | Tecnologia |
| --- | --- |
| Aplicativo | Flutter / Dart |
| Estado e rotas | `flutter_riverpod`, `go_router` |
| Backend Principal | Spring Boot 3 / Java 21 (`glow-api/`), Fly.io, Asaas Sandbox v3 |
| BaaS complementar | Supabase (PostgreSQL, PostGIS, Auth e Storage) |
| Banco local | `drift`, `sqlite3_flutter_libs` |
| Check-in | `mobile_scanner`, `qr_flutter` |
| Pix & PDF | Checkout `glow-api` + Asaas Split, `qr_flutter`, `pdf` e `printing` |
| Mapas | `flutter_map`, `latlong2` |
| Mídia | `image_picker`, `signature` |
| Segurança & Auth | `flutter_secure_storage`, `permission_handler`, `google_sign_in` |
| Conectividade | `connectivity_plus`, `flutter_local_notifications` |
| Testes | `flutter_test`, `mocktail`, `lcov` |

## Estrutura do projeto

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
├── core/
│   ├── config/
│   ├── constants/
│   ├── database/
│   ├── errors/
│   ├── network/
│   ├── security/
│   └── utils/
├── features/
│   ├── auth/
│   ├── catalog/
│   ├── booking/
│   ├── payment/
│   ├── checkin/
│   ├── execution/
│   ├── dashboard/
│   ├── history/
│   └── profile/
├── shared/
│   └── widgets/
└── main.dart
```

Cada feature segue o fluxo `presentation -> domain <- data`. A camada `domain` é Dart puro e não importa Flutter, Supabase nem Drift. Detalhes em [docs/ARQUITETURA.md](docs/ARQUITETURA.md).

## Requisitos

- Flutter 3.47.4 ou superior
- Dart 3.13.3 ou superior
- Android SDK e/ou Xcode configurados
- Conta e projeto no Supabase para funcionalidades remotas
- Supabase CLI opcional para aplicar migrações

## Configuração

1. Instale as dependências:

```bash
flutter pub get
```

2. Crie o arquivo local de variáveis a partir do exemplo:

```bash
cp env.example.json env.json
```

3. Preencha `SUPABASE_URL`, `SUPABASE_ANON_KEY` e `PIX_SANDBOX_KEY` em `env.json`. O arquivo é ignorado pelo Git.

4. Gere o código do Drift:

```bash
dart run build_runner build
```

5. Execute o aplicativo (conectado por padrão à API de produção no Fly.io):

```bash
flutter run --dart-define-from-file=env.json
```

Para executar a API backend localmente:

```bash
cd glow-api
export ASAAS_API_KEY="sua-chave-sandbox"
mvn spring-boot:run
```

e rode o app apontando para o host local (`--dart-define=API_BASE_URL=http://127.0.0.1:8000`).

## Banco de dados e segurança

A migração inicial está em `supabase/migrations/20261031000000_initial_schema.sql` e contém:

- Extensões `pgcrypto`, `postgis` e `btree_gist`.
- Tabelas `profiles`, `establishments`, `services`, `professionals`, `service_professionals`, `bookings`, `execution_photos` e `reviews`.
- Coluna geográfica gerada com índice GIST e função `search_salons` por raio.
- Função `checkin_booking` para validação do QR Code de balcão.
- Trigger de criação automática de perfil após cadastro no Supabase Auth.
- Row Level Security para clientes, profissionais e gestores.
- Buckets `avatars`, `service-photos` e `signatures` com políticas de acesso.

Aplicação local com Supabase CLI:

```bash
supabase link --project-ref SEU_PROJECT_REF
supabase db push
```

## Telas e rotas

| # | Tela | Rota | Público |
| --- | --- | --- | --- |
| 1 | Login | `/login` | Todos |
| 2 | Recuperação de senha | `/recuperar-senha` | Todos |
| 3 | Painel | `/painel` | Profissional e gestor |
| 4 | Descoberta e busca | `/descobrir` | Cliente |
| 5 | Perfil do salão | `/salao` | Todos |
| 6 | Detalhes do serviço | `/servico` | Todos |
| 7 | Data e horário | `/agendar` | Cliente e gestor |
| 8 | Checkout Pix | `/checkout` | Cliente |
| 9 | Leitor de QR Code | `/check-in` | Cliente e profissional |
| 10 | Execução e assinatura | `/execucao` | Profissional e cliente |
| 11 | Histórico e recibos | `/historico` | Cliente e profissional |
| 12 | Perfil e QR Codes | `/perfil` | Todos |

## Branches e contribuição

- `main`: entregas estáveis e releases.
- `develop`: integração contínua das sprints.
- `feature/*`: uma branch por funcionalidade ou correção relevante.
- Tags de entrega: `sprint-1`, `sprint-2`, `sprint-3`.
- Commits no padrão Conventional Commits.

Fluxo resumido:

```bash
git switch develop
git switch -c feature/minha-entrega
# implementação e testes
git add .
git commit -m "feat(escopo): descrição curta"
git push -u origin feature/minha-entrega
```

As regras completas estão em [CONTRIBUTING.md](CONTRIBUTING.md).

## Testes e qualidade

```bash
flutter analyze
flutter test --coverage
./tool/check_coverage.sh 60
```

A cobertura mínima de 60% é verificada pelo script `tool/check_coverage.sh` e pelo CI. O relatório `lcov.info` é publicado como artefato em cada execução.

## Acessibilidade e desempenho

- Contraste mínimo de 4,5:1 conforme WCAG 2.1 AA.
- Áreas de toque mínimas de 48x48 dp no Android e 44x44 pt no iOS.
- Textos com suporte a escala do sistema e rótulos Semantics.
- Meta de renderização estável a 60 fps e respostas locais abaixo de 1,8 segundo.

## Documentação

- [Arquitetura](docs/ARQUITETURA.md)
- [Requisitos](docs/REQUISITOS.md)
- [Sprints](docs/SPRINTS.md)
- [Matriz de avaliação](docs/AVALIACAO.md)
- [Contribuição](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)

## Licença e autoria

Projeto acadêmico individual de autoria de Douglas Tranquilino, desenvolvido para o IFPE Campus Palmares.
