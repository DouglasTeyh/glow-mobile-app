# Changelog

Todas as mudanças relevantes do projeto são documentadas aqui.

## [0.2.0] - 2026-11-17

### Adicionado (Sprint 2 — Matriz de Agendamento, Pix & Persistência Local)

- Cálculo dinâmico de matriz de slots sem sobreposição (`GetAvailableSlots.computeSlotGrid`) baseado na duração em minutos de cada serviço e bloqueio imediato de duplo agendamento.
- Fluxo interativo completo entre Descoberta (`DiscoverScreen`), Perfil do Salão (`SalonProfileScreen`), Detalhes do Serviço (`ServiceDetailsScreen` — Tela 6), Seleção de Horário (`ScheduleSelectionScreen` — Tela 7), Checkout Pix (`CheckoutPixScreen` — Tela 8) e Histórico (`HistoryReceiptsScreen` — Tela 11).
- Geração determinística de payload Pix Copia-e-Cola no padrão EMVCo BRCode do Banco Central com cálculo de CRC16-CCITT (`CreatePixCharge.generateEmvBrCode`) e retenção de 20% de taxa anti-no-show.
- Cronômetro regressivo de expiração de 10:00 minutos na tela de Checkout Pix.
- Supabase Edge Functions `create-pix-charge` e `pix-webhook` para liquidação e confirmação de reservas.
- Persistência local SQLite com Drift (`AppDatabase`): cache offline de estabelecimentos e serviços (`LocalEstablishments`, `LocalServices`) e fila de sincronização (`SyncQueueEntries`) com resolução de conflitos Last-Write-Wins (RF14).
- Simulador e indicador de Modo Avião / Offline-First integrado na tela de Descoberta e no Perfil com sincronização automática de pendências ao restabelecer conexão.
- Suíte de testes unitários e de widget da Sprint 2 cobrindo banco Drift em memória, geração de slots sem sobreposição, payload Pix EMV e fluxo de agendamento.

## [0.1.0] - 2026-10-31

### Adicionado

- Estrutura Clean Architecture em três camadas por feature.
- Aplicativo Flutter com Riverpod, GoRouter e tema Monochrome Luxury.
- Doze rotas navegáveis correspondentes às telas da proposta.
- Features de autenticação, catálogo, agendamento, pagamento Pix, check-in, execução, dashboard, histórico e perfil.
- Banco local Drift com cache e fila de sincronização.
- Migração Supabase com PostGIS, RLS, funções RPC e buckets de Storage.
- Permissões nativas para câmera, localização, fotos e notificações.
- CI do GitHub Actions com geração de código, análise, testes e cobertura.
- Testes unitários e widget test iniciais.
- Documentação de arquitetura, requisitos, sprints, avaliação e contribuição.
- Templates de issue e Pull Request.
- Estratégia de branches main, develop e feature.
