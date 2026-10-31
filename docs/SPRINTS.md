# Sprints

O projeto está dividido em três sprints de 15 dias, com entregas integradas na branch `develop` e demonstração em aparelho físico.

## Sprint 1: base, arquitetura e catálogo

Período: 19/10/2026 a 02/11/2026

- [x] Estrutura de pastas em três camadas.
- [x] Tema centralizado Monochrome Luxury.
- [x] Roteador com as 12 telas.
- [x] Dependências do projeto.
- [x] Banco local Drift com fila de sincronização.
- [x] Migração Supabase com PostGIS e RLS.
- [x] Permissões nativas de Android e iOS.
- [x] CI com análise, testes e cobertura.
- [x] Documentação inicial e templates do GitHub.
- [ ] Tela de login funcional com Supabase Auth.
- [ ] Recuperação de senha funcional.
- [ ] Google Sign-In configurado.
- [ ] Busca geolocalizada consumindo a RPC `search_salons`.
- [ ] Perfil do salão e catálogo de serviços com dados reais.
- [ ] Testes de autenticação e catálogo.

Tag prevista: `sprint-1`.

## Sprint 2: slots, Pix e persistência local

Período: 03/11/2026 a 17/11/2026

- [ ] Casos de uso da grade de slots sem sobreposição.
- [ ] Interface da seleção de data e horário.
- [ ] Criação de reserva com retenção de sinal.
- [ ] Edge Function `create-pix-charge` e webhook de confirmação.
- [ ] Tela de checkout com QR Code e Copia-e-Cola.
- [ ] Cache Drift de estabelecimentos e serviços.
- [ ] Fila de sincronização com resolução de conflitos.
- [ ] Demonstração em modo avião.
- [ ] Testes das regras de slots, reserva e fila offline.

Tag prevista: `sprint-2`.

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
5. A funcionalidade foi demonstrada em aparelho físico.
6. As evidências foram anexadas ao Pull Request ou à issue.
7. A documentação afetada foi atualizada.
