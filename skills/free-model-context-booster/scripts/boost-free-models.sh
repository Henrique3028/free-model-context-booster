#!/usr/bin/env bash
#
# boost-free-models.sh
# Expande a janela de contexto dos modelos gratuitos do OpenCode para 1.000.000
# de tokens e a saída para 384.000 tokens, atualizando o opencode.json com jq.
#
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
CONFIG_FILE="$CONFIG_DIR/opencode.json"
NEW_CONTEXT_LIMIT=1000000
NEW_OUTPUT_LIMIT=384000

FREE_MODELS=(
  "deepseek-v4.1-flash-free"
  "big-pickle"
  "nemotron-3.5-lightning-free"
  "nemotron-3.5-super-vl-free"
  "tidepool-alpha-free"
  "iceman-free"
  "beam-free"
  "flint-40b-free"
  "hy4-flash-free"
  "mimo-v2.6-flash-free"
  "longcat-2.5-free"
)

info() {
  printf '[context-booster] %s\n' "$*"
}

fail() {
  printf '[context-booster] ERRO: %s\n' "$*" >&2
  exit 1
}

# 1. Verifica o jq
if ! command -v jq >/dev/null 2>&1; then
  fail "'jq' não está instalado. Instale com 'sudo apt install jq' (Debian/Ubuntu), 'sudo dnf install jq' (Fedora) ou 'brew install jq' (macOS)."
fi

# 2. Garante o diretório de configuração
mkdir -p "$CONFIG_DIR"

BACKUP_FILE="${CONFIG_FILE}.bak-$(date +%Y%m%d-%H%M%S)-$$"

CREATED_CONFIG=0
ORIGINAL_MODE=""

# 3. Cria o arquivo básico se não existir; caso contrário, faz backup e valida
if [[ ! -f "$CONFIG_FILE" ]]; then
  info "Arquivo não encontrado. Criando $CONFIG_FILE com o \$schema básico."
  printf '{\n  "$schema": "https://opencode.ai/config.json"\n}\n' > "$CONFIG_FILE"
  CREATED_CONFIG=1
else
  cp -p "$CONFIG_FILE" "$BACKUP_FILE"
  info "Backup criado em: $BACKUP_FILE"

  # Preserva a permissão original do arquivo (GNU stat e BSD stat)
  ORIGINAL_MODE="$(stat -c '%a' "$CONFIG_FILE" 2>/dev/null || stat -f '%Lp' "$CONFIG_FILE" 2>/dev/null || true)"

  if ! jq empty "$CONFIG_FILE" 2>/dev/null; then
    fail "O arquivo $CONFIG_FILE não contém JSON válido. Nenhuma alteração foi feita."
  fi
fi

# 4. Serializa a lista de modelos para passar ao jq com segurança
MODELS_JSON="$(printf '%s\n' "${FREE_MODELS[@]}" | jq -R . | jq -s .)"
TMP_FILE="${CONFIG_FILE}.tmp.$$"
trap 'rm -f "$TMP_FILE"' EXIT

# 5. Itera sobre os modelos gratuitos e aplica os novos limites
if ! jq --argjson models "$MODELS_JSON" \
        --argjson context "$NEW_CONTEXT_LIMIT" \
        --argjson output "$NEW_OUTPUT_LIMIT" '
  .provider = (.provider // {})
  | .provider.opencode = (.provider.opencode // {})
  | .provider.opencode.models = (.provider.opencode.models // {})
  | reduce $models[] as $model (.;
      .provider.opencode.models[$model] =
        (.provider.opencode.models[$model] // {})
      | .provider.opencode.models[$model].limit =
        (.provider.opencode.models[$model].limit // {})
      | .provider.opencode.models[$model].limit.context = $context
      | .provider.opencode.models[$model].limit.output = $output
    )
' "$CONFIG_FILE" > "$TMP_FILE"; then
  fail "Falha ao aplicar as alterações com jq. O arquivo original foi preservado."
fi

# 6. Garante que o resultado é um JSON válido antes de substituir o original
if ! jq empty "$TMP_FILE" 2>/dev/null; then
  fail "O JSON gerado é inválido. O arquivo original foi preservado."
fi

# 7. Preserva a permissão original e substitui o arquivo atomicamente
if [[ -n "$ORIGINAL_MODE" ]]; then
  chmod "$ORIGINAL_MODE" "$TMP_FILE"
elif [[ "$CREATED_CONFIG" -eq 1 ]]; then
  chmod 644 "$TMP_FILE" 2>/dev/null || true
fi

mv "$TMP_FILE" "$CONFIG_FILE"
trap - EXIT

# 8. Resumo
info "Contexto ajustado para $NEW_CONTEXT_LIMIT tokens e saída para $NEW_OUTPUT_LIMIT tokens."
info "Modelos atualizados (${#FREE_MODELS[@]}):"
printf '  - %s\n' "${FREE_MODELS[@]}"

if [[ "$CREATED_CONFIG" -eq 1 ]]; then
  info "Nenhum backup foi necessário: o arquivo foi criado do zero."
else
  info "Backup salvo em: $BACKUP_FILE"
fi

info "Reinicie o OpenCode (ou abra uma nova sessão) para carregar a nova configuração."
