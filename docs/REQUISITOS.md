# Requisitos

## Requisitos funcionais

| Código | Descrição | Status inicial |
| --- | --- | --- |
| RF01 | Autenticação por e-mail e senha ou Google/Apple Sign-In com sessão por perfil | Implementado |
| RF02 | Recuperação de senha por e-mail via Supabase Auth | Implementado |
| RF03 | Dashboard com agendamentos, faturamento, ocupação e sincronização | Implementado |
| RF04 | Listagem de estabelecimentos por raio, categoria e status | Implementado |
| RF05 | Detalhes do salão com mapa, galeria, horários e rota | Implementado |
| RF06 | Serviços com duração, preço e profissionais aptos | Implementado |
| RF07 | Matriz de slots sem conflitos baseada na duração | Implementado |
| RF08 | Checkout com Pix Copia-e-Cola e QR Code dinâmico | Implementado |
| RF09 | Check-in presencial por leitura de QR Code | Implementado com câmera na Sprint 3 |
| RF10 | Agenda diária e semanal filtrada por status | Implementado |
| RF11 | Registro de execução com anotações e fotos | Implementado |
| RF12 | Emissão de comprovante e recibo de serviço em PDF | Implementado na Sprint 3 |
| RF13 | QR Codes estáticos de balcão e impressão física | Implementado na Sprint 3 |
| RF14 | Operação offline com fila de sincronização Last-Write-Wins | Implementado |
| RF15 | Lembretes e notificações locais | Implementado |
| RF16 | Perfil, catálogo, chave Pix, logout e RLS por perfil | Implementado |

## Requisitos não funcionais

### Resiliência

O aplicativo opera em modo avião para consulta de agendamentos e catálogo por meio do banco local Drift. A sincronização ocorre automaticamente quando a rede retorna.

### Acessibilidade

- Contraste mínimo de 4,5:1 em textos (WCAG 2.1 AA).
- Áreas de toque mínimas de 48x48 dp no Android e 44x44 pt no iOS.
- Rótulos Semantics e Tooltip em 100% dos botões e ações interativas.
- Suporte a fontes ampliadas do sistema.
- Validação com TalkBack e VoiceOver.

### Desempenho

- Renderização estável a 60 fps.
- Respostas locais em menos de 1,8 segundo.
- Consultas geográficas indexadas com PostGIS.

### Segurança e privacidade

- Tokens em Keystore ou Keychain.
- RLS em todas as tabelas expostas.
- Conformidade com a LGPD.
- Nenhum segredo versionado.
