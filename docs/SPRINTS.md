# Sprints

O projeto está dividido em três sprints de 15 dias, com entregas integradas na branch `develop` e demonstração em aparelho físico e simulador.

## Sprint 1: base, arquitetura e catálogo

Período: 19/10/2026 a 02/11/2026

- [x] Estrutura de pastas em três camadas.
- [x] Tema centralizado Monochrome Luxury (Claro e Escuro com contraste nativo da System Navigation Bar).
- [x] Roteador com as 12 telas e barra de navegação inferior persistente.
- [x] Dependências do projeto.
- [x] Banco local Drift com fila de sincronização.
- [x] Migração Supabase com PostGIS e RLS.
- [x] Permissões nativas de Android (incluindo Android 12 API 31) e iOS.
- [x] CI com análise, testes e cobertura.
- [x] Documentação inicial e templates do GitHub.
- [x] Tela de login funcional com Supabase Auth.
- [x] Recuperação de senha funcional.
- [x] Google Sign-In configurado.
- [x] Busca geolocalizada consumindo a RPC `search_salons` e filtro Haversine por raio.
- [x] Perfil do salão e catálogo de serviços com dados de Pernambuco.
- [x] Testes de autenticação, tema e catálogo.

Tag: `sprint-1`.

## Sprint 2: slots, Pix e persistência local

Período: 03/11/2026 a 17/11/2026

- [x] Casos de uso da grade de slots sem sobreposição (`GetAvailableSlots.computeSlotGrid` e `computeNonOverlappingSlots`).
- [x] Interface da seleção de data e horário (`ScheduleSelectionScreen` — Tela 7).
- [x] Criação de reserva com retenção de sinal de 20% (`CreateBooking.calculateDepositCents` e bloqueio de conflito de agenda).
- [x] Edge Function `create-pix-charge` e webhook de confirmação (`pix-webhook`).
- [x] Tela de checkout com QR Code dinâmico, cronômetro regressivo de 10:00 min e Copia-e-Cola EMVCo BRCode (`CheckoutPixScreen` — Tela 8).
- [x] Cache Drift de estabelecimentos e serviços (`LocalEstablishments` e `LocalServices`).
- [x] Fila de sincronização com resolução de conflitos Last-Write-Wins (`SyncQueueEntries`).
- [x] Demonstração em modo avião com alternador ao vivo e sincronização automática ao reconectar.
- [x] Testes das regras de slots, reserva, cobrança Pix EMV e fila offline (`drift_offline_sync_test.dart`, `get_available_slots_test.dart`, `create_pix_charge_test.dart`, `sprint2_booking_pix_flow_test.dart`).

Tag: `sprint-2`.

## Sprint 3: check-in, PDF, testes e fechamento

Período: 18/11/2026 a 02/12/2026

- [ ] Leitura de QR Code com mobile_scanner.
- [ ] Check-in presencial integrado à RPC.
- [ ] Captura de assinatura digital com signature.
- [ ] Geração e compartilhamento de comprovante em PDF.
- [ ] Dashboard gerencial com indicadores reais.
- [ ] Histórico, recibos e avaliações.
- [ ] Perfil, chave Pix e QR Codes de balcão.
- [ ] Notificações locais de lembrete e cancelamento.
- [ ] Cobertura de testes superior a 60%.
- [ ] Validação de acessibilidade com TalkBack e VoiceOver.
- [ ] Build release Android e homologação iOS.

Tag prevista: `sprint-3`.

## Definition of Done

Uma entrega só é considerada concluída quando:

1. O código está na branch `develop` via Pull Request.
2. `flutter analyze` não apresenta issues.
3. `flutter test --coverage` passa.
4. A cobertura mínima da sprint é atingida.
5. A funcionalidade foi demonstrada em aparelho físico ou emulador.
6. As evidências foram anexadas ao Pull Request ou à issue.
7. A documentação afetada foi atualizada.
