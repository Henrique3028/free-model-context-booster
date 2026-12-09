---
name: free-model-context-booster
description: Expande o contexto dos modelos gratuitos do OpenCode de 200 mil para 1 milhão de tokens, ajustando o opencode.json com jq. Use em conversas longas para evitar compactação precoce do contexto.
---

# Free Model Context Booster

## O que esta skill faz

O OpenCode aplica um limite padrão de **200.000 tokens** de contexto aos modelos gratuitos. Esta skill executa um script Bash que atualiza com `jq` o arquivo de configuração do OpenCode e define, para todos os modelos gratuitos suportados:

- `.limit.context = 1000000` (1 milhão de tokens de contexto)
- `.limit.output = 384000` (384 mil tokens de saída)

O script é idempotente, valida o JSON antes e depois da alteração e cria um backup com timestamp do `opencode.json` original antes de modificá-lo.

## Quando usar

Use esta skill quando:

- A conversa estiver longa e o OpenCode começar a compactar o contexto cedo demais.
- Você for iniciar uma sessão de trabalho pesado e quiser maximizar a janela de contexto.
- O modelo gratuito estiver configurado com o limite padrão de 200K e você quiser 1M.

## Pré-requisitos

- `jq` instalado (`sudo apt install jq`, `sudo dnf install jq` ou `brew install jq`).
- OpenCode configurado com o provider `opencode` (modelos gratuitos).

## Como executar

Execute o script com Bash:

```bash
bash ~/.config/opencode/skills/free-model-context-booster/scripts/boost-free-models.sh
```

Se estiver no Windows, execute dentro do WSL ou do Git Bash.

O script:

1. Verifica se o `jq` está instalado; caso contrário, aborta com uma mensagem de erro.
2. Garante que o diretório `~/.config/opencode` exista.
3. Se o `opencode.json` não existir, cria um arquivo básico com o `$schema`.
4. Cria um backup `<opencode.json>.bak-<data>-<pid>` antes de alterar.
5. Usa `jq` para atualizar `.limit.context` e `.limit.output` dos modelos gratuitos.
6. Substitui o arquivo original apenas se o JSON final for válido.

Modelos atualizados:

`deepseek-v4.1-flash-free`, `big-pickle`, `nemotron-3.5-lightning-free`, `nemotron-3.5-super-vl-free`, `tidepool-alpha-free`, `iceman-free`, `beam-free`, `flint-40b-free`, `hy4-flash-free`, `mimo-v2.6-flash-free`, `longcat-2.5-free`.

## Após a execução

No OpenCode V2, a configuração é recarregada a quente; normalmente não é preciso reiniciar. Se não refletir, use `/reload` ou reabra a sessão.

Para conferir o resultado:

```bash
jq '.provider.opencode.models | with_entries(select(.key | test("free|big-pickle"))) | map_values(.limit)' \
  ~/.config/opencode/opencode.json
```

## Reversão

Cada execução gera um backup no mesmo diretório, com o padrão `opencode.json.bak-AAAAMMDD-HHMMSS-PID`. Para desfazer, copie o backup desejado de volta:

```bash
cp ~/.config/opencode/opencode.json.bak-20260101-120000-12345 \
   ~/.config/opencode/opencode.json
```
