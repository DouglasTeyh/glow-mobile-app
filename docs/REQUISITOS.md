# Requisitos

## Requisitos funcionais

| Código | Descrição | Status inicial |
| --- | --- | --- |
| RF01 | Autenticação por e-mail e senha ou Google Sign-In com sessão por perfil | Repositório e caso de uso implementados; tela placeholder |
| RF02 | Recuperação de senha por e-mail via Supabase Auth | Caso de uso implementado; tela placeholder |
| RF03 | Dashboard com agendamentos, faturamento, ocupação e sincronização | Domínio e consulta remota inicial implementados |
| RF04 | Listagem de estabelecimentos por raio, categoria e status | RPC PostGIS e repositório implementados; tela placeholder |
| RF05 | Detalhes do salão com mapa, galeria, horários e rota | Rota e tela placeholder |
| RF06 | Serviços com duração, preço e profissionais aptos | Entidade, repositório e consulta implementados |
| RF07 | Matriz de slots sem conflitos baseada na duração | Cálculo de slots implementado; interface na Sprint 2 |
| RF08 | Checkout com Pix Copia-e-Cola e QR Code dinâmico | Contrato e invocação de Edge Function implementados |
| RF09 | Check-in presencial por leitura de QR Code | RPC e repositório implementados; câmera na Sprint 3 |
| RF10 | Agenda diária e semanal filtrada por status | Modelo de reserva e status implementados |
| RF11 | Registro de execução com anotações e fotos | Entidade e repositório implementados |
| RF12 | Assinatura digital em tela e comprovante em PDF | Contrato implementado; captura e PDF na Sprint 3 |
| RF13 | QR Codes estáticos de balcão para gestores | Caso de uso implementado; renderização na Sprint 3 |
| RF14 | Operação offline com fila de sincronização | Tabelas locais e fila criadas; integração na Sprint 2 |
| RF15 | Lembretes e notificações locais | Dependência configurada; agendamento na Sprint 3 |
| RF16 | Controle de acesso por RLS | Migração com políticas por perfil implementada |
| RF17 | Perfil, catálogo, chave Pix e logout | Contratos e edição de chave Pix implementados |

## Requisitos não funcionais

### Resiliência

O aplicativo deve operar em modo avião para consulta de agendamentos e catálogo por meio do banco local Drift. A sincronização ocorre automaticamente quando a rede retorna.

### Acessibilidade

- Contraste mínimo de 4,5:1 em textos.
- Áreas de toque de 48x48 dp no Android e 44x44 pt no iOS.
- Rótulos Semantics em componentes interativos.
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
