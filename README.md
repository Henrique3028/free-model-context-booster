# free-model-context-booster

Skill para o [OpenCode](https://opencode.ai) que expande a janela de contexto dos modelos gratuitos de **200.000** para **1.000.000 de tokens** (e a saída para 384.000), ajustando `~/.config/opencode/opencode.json` com `jq`.

## Instalação

```bash
npx skills add Henrique3028/free-model-context-booster -g -a opencode --skill free-model-context-booster -y
```

A skill será instalada em `~/.config/opencode/skills/free-model-context-booster/`.

## Uso

Peça ao agente para usar a skill `free-model-context-booster`, ou execute o script diretamente:

```bash
bash ~/.config/opencode/skills/free-model-context-booster/scripts/boost-free-models.sh
```

Requisito: [`jq`](https://stedolan.github.io/jq/).

O script cria um backup do `opencode.json` antes de alterar, valida o JSON e é seguro para rodar várias vezes. No OpenCode V2 a configuração é recarregada a quente; se necessário, use `/reload`.

## Modelos atualizados

`deepseek-v4.1-flash-free`, `big-pickle`, `nemotron-3.5-lightning-free`, `nemotron-3.5-super-vl-free`, `tidepool-alpha-free`, `iceman-free`, `beam-free`, `flint-40b-free`, `hy4-flash-free`, `mimo-v2.6-flash-free`, `longcat-2.5-free`.

## Licença

MIT
