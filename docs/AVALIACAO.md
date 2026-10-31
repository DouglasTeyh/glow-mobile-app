# Matriz de avaliação

Conformidade com os sete critérios oficiais da disciplina.

| Critério | Pontuação | Implementação no GLOW | Evidência |
| --- | --- | --- | --- |
| 1. Requisitos básicos | 20 | 12 telas navegáveis, câmera para QR Code, notificações locais, GPS com PostGIS, Supabase, Drift offline e builds Android/iOS | `lib/app/router`, `lib/features`, `supabase/migrations`, `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |
| 2. Entrega por sprints | 15 | Três sprints de 15 dias com entregas demonstráveis e rastreáveis | `docs/SPRINTS.md`, issues e GitHub Projects |
| 3. Clean Architecture | 10 | Camadas presentation, domain e data por feature, com domínio em Dart puro | `lib/features/*`, `docs/ARQUITETURA.md` |
| 4. UI e UX | 20 | Tema Monochrome Luxury centralizado, estados de tela e fluxo curto de reserva | `lib/app/theme`, protótipo no Figma |
| 5. Acessibilidade | 10 | Contraste AA, áreas de toque mínimas, Semantics e escala de fonte | `lib/app/theme`, `test/widget` |
| 6. Testes unitários | 15 | Testes com mocktail, relatório de cobertura e meta de 60% | `test/`, `tool/check_coverage.sh`, CI |
| 7. Organização no GitHub | 10 | Branches main, develop e feature, PRs, Conventional Commits, tags, README e ausência de segredos | `.github/`, `CONTRIBUTING.md`, `CHANGELOG.md` |

## Evidências complementares

- CI automatizado: `.github/workflows/ci.yml`.
- Templates de issue e Pull Request: `.github/ISSUE_TEMPLATE` e `.github/pull_request_template.md`.
- Política de branches e commits: `CONTRIBUTING.md`.
- Variáveis sensíveis fora do versionamento: `.gitignore`, `env.example.json` e `.env.example`.
- Migração versionada do banco: `supabase/migrations/20261031000000_initial_schema.sql`.
