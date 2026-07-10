#!/usr/bin/env bash
set -euo pipefail

TOKEN="${TOKEN:-chatbot}"
PORT="${PORT:-18789}"
BIND="${BIND:-loopback}"
SKIP_CODEX="${SKIP_CODEX:-0}"
SKIP_DEEPSEEK="${SKIP_DEEPSEEK:-0}"
OPENCLAW_VERSION="${OPENCLAW_VERSION:-2026.6.10}"
DASHBOARD_URL="http://127.0.0.1:${PORT}/"

step() {
  printf '\n==> %s\n' "$1"
}

ensure_linux() {
  if [[ "$(uname -s)" != "Linux" ]]; then
    echo "This installer is for Linux only."
    exit 1
  fi
}

ensure_node_python() {
  if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
    echo "Node found: $(node -v)"
    echo "npm found: $(npm -v)"
    echo "Python found: $(python3 --version)"
  else
    step "Installing Node.js, npm, Python, and pip"
    if command -v apt-get >/dev/null 2>&1; then
      sudo apt-get update
      sudo apt-get install -y curl ca-certificates nodejs npm python3 python3-pip python3-venv
    elif command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y nodejs npm python3 python3-pip
    elif command -v yum >/dev/null 2>&1; then
      sudo yum install -y nodejs npm python3 python3-pip
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -Sy --noconfirm nodejs npm python python-pip
    else
      echo "Unsupported Linux package manager. Install node, npm, python3, and pip manually, then rerun."
      exit 1
    fi
  fi

  step "Ensuring pip"
  python3 -m ensurepip --upgrade >/dev/null 2>&1 || true
  python3 -m pip install --upgrade pip --break-system-packages || python3 -m pip install --upgrade pip || true
  python3 -m pip --version || true
}

ensure_openclaw() {
  step "Installing OpenClaw CLI ${OPENCLAW_VERSION}"
  if npm prefix -g >/dev/null 2>&1 && [[ -w "$(npm prefix -g)" ]]; then
    npm install -g "openclaw@${OPENCLAW_VERSION}"
  else
    sudo npm install -g "openclaw@${OPENCLAW_VERSION}"
  fi
  openclaw --version
}

configure_codex_chatgpt_login_preference() {
  step "Preparing Codex CLI ChatGPT account preference"
  mkdir -p "$HOME/.codex"
  local config_path="$HOME/.codex/config.toml"
  touch "$config_path"
  if grep -qE '^forced_login_method[[:space:]]*=' "$config_path"; then
    sed -i.bak 's/^forced_login_method[[:space:]]*=.*$/forced_login_method = "chatgpt"/' "$config_path"
  else
    local tmp
    tmp="$(mktemp)"
    printf 'forced_login_method = "chatgpt"\n\n' > "$tmp"
    cat "$config_path" >> "$tmp"
    mv "$tmp" "$config_path"
  fi
}

configure_openclaw() {
  step "Configuring OpenClaw local gateway"
  openclaw onboard \
    --non-interactive \
    --accept-risk \
    --mode local \
    --auth-choice skip \
    --skip-channels \
    --skip-search \
    --skip-skills \
    --install-daemon \
    --skip-health \
    --gateway-bind "$BIND" \
    --gateway-auth token \
    --gateway-port "$PORT" \
    --gateway-token "$TOKEN"

  openclaw config set gateway.mode local
  openclaw config set gateway.bind "$BIND"
  openclaw config set gateway.auth.mode token
  openclaw config set gateway.auth.token "$TOKEN"
  openclaw config set gateway.port "$PORT" --strict-json
  openclaw config validate
}

configure_codex_account_note() {
  if [[ "$SKIP_CODEX" == "1" ]]; then
    echo "Skipping Codex/OpenAI account notes."
    return
  fi

  step "Codex/OpenAI account login is manual"
  echo "This installer does not install/run Codex login or OpenClaw Codex provider login."
  echo "After install, install/open official Codex CLI when ready, then run:"
  echo "  codex logout"
  echo "  codex login"
  echo "For headless/device flow:"
  echo "  codex login --device-auth"
}

configure_deepseek() {
  local api_key="$1"

  if [[ -z "${api_key}" ]]; then
    echo "DeepSeek API key not found. Skipping DeepSeek provider."
    return
  fi

  step "Enabling DeepSeek provider"
  openclaw onboard \
    --non-interactive \
    --accept-risk \
    --mode local \
    --auth-choice deepseek-api-key \
    --deepseek-api-key "$api_key" \
    --skip-channels \
    --skip-search \
    --skip-skills \
    --install-daemon \
    --skip-health \
    --gateway-bind "$BIND" \
    --gateway-auth token \
    --gateway-port "$PORT" \
    --gateway-token "$TOKEN"
}

restart_gateway() {
  step "Restarting OpenClaw Gateway"
  openclaw gateway restart
  sleep 10
  openclaw gateway status
}

step "OpenClaw Linux classroom installer"
echo "Dashboard will be: ${DASHBOARD_URL}"
echo "Gateway token will be: ${TOKEN}"
echo "OpenClaw version will be: ${OPENCLAW_VERSION}"

ensure_linux
ensure_node_python
ensure_openclaw
configure_codex_chatgpt_login_preference
configure_openclaw
configure_codex_account_note
if [[ "$SKIP_DEEPSEEK" != "1" ]]; then
  configure_deepseek "${DEEPSEEK_API_KEY:-}"
fi
openclaw config set gateway.auth.token "$TOKEN"
openclaw config validate
restart_gateway

printf '\nDONE\n'
echo "Dashboard: ${DASHBOARD_URL}"
echo "Token: ${TOKEN}"
if [[ "$SKIP_CODEX" != "1" ]]; then
  echo "Codex/OpenAI account login is manual:"
  echo "Install/open official Codex CLI, then run: codex login"
fi
if [[ -z "${DEEPSEEK_API_KEY:-}" ]]; then
  echo "DeepSeek not enabled yet. Export DEEPSEEK_API_KEY, then rerun this script."
fi
