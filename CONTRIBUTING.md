# Contribuição

## Branches

| Branch | Uso |
| --- | --- |
| `main` | Entregas estáveis, releases e tags de sprint |
| `develop` | Integração contínua das features |
| `feature/<escopo>` | Nova funcionalidade |
| `fix/<escopo>` | Correção de defeito |
| `docs/<escopo>` | Documentação |
| `chore/<escopo>` | Infraestrutura, dependências e configuração |

Fluxo:

```bash
git switch develop
git pull --ff-only
git switch -c feature/nome-curto
```

Ao finalizar:

```bash
flutter analyze
flutter test --coverage
./tool/check_coverage.sh 60
git add .
git commit -m "feat(escopo): descrição curta"
git push -u origin feature/nome-curto
```

Abra um Pull Request para `develop` usando o template do repositório.

## Conventional Commits

Formato:

```text
<tipo>(<escopo>): <descrição>
```

Tipos aceitos:

- `feat`: nova funcionalidade.
- `fix`: correção.
- `docs`: documentação.
- `test`: testes.
- `refactor`: refatoração sem mudança de comportamento.
- `chore`: configuração, dependências ou build.
- `perf`: melhoria de desempenho.
- `ci`: pipeline de integração contínua.

Exemplos:

```text
feat(auth): integrar login com Supabase
fix(booking): impedir sobreposição de slots
docs(readme): documentar configuração do ambiente
chore(deps): atualizar drift e riverpod
```

## Pull Requests

Cada PR deve:

1. Apontar para `develop`.
2. Descrever objetivo, requisito e telas impactadas.
3. Anexar prints, vídeo ou evidência da demonstração.
4. Passar pelo CI sem erros.
5. Não conter segredos, chaves ou arquivos de assinatura.
6. Manter a documentação atualizada.

## Tags de entrega

As tags são criadas ao final de cada sprint na branch `main`:

```bash
git switch main
git merge --no-ff develop
git tag -a sprint-1 -m "Sprint 1: base, arquitetura e catálogo"
git push origin main --tags
```

## Segurança

- Nunca versione `env.json`, `.env`, keystores, `key.properties` ou credenciais.
- Use `env.example.json` como referência pública.
- Chaves do gateway Pix e service role do Supabase ficam apenas no backend.
