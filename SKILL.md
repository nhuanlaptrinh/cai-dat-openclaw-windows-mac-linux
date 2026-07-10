---
name: cai-dat-openclaw-windows-mac-linux
description: "Cai dat, sua loi, hoac chuan hoa OpenClaw tren Windows, macOS/MacBook, hoac Linux cho lop hoc/giang vien: kiem tra va cai Node.js LTS, Python/pip, OpenClaw CLI, tao config local, dat gateway token mac dinh la chatbot, dashboard mac dinh http://127.0.0.1:18789/, cai Gateway service/daemon, chuan bi cau hinh Codex/OpenAI de nguoi dung tu dang nhap bang Codex CLI chinh chu thay vi API key, tu enable DeepSeek khi co DEEPSEEK_API_KEY, restart va kiem tra trang thai. Use when the user asks to install OpenClaw, setup OpenClaw on many Windows, MacBook, or Linux computers, add pip/Python for OpenClaw teaching machines, prepare Codex ChatGPT account login without running it automatically, enable DeepSeek, reset the local dashboard/token standard, or make a repeatable OpenClaw installer."
---

# Cai Dat OpenClaw Windows, macOS, Linux

## Defaults

- Dashboard URL must always be `http://127.0.0.1:18789/`.
- OpenClaw CLI must always be installed as npm package version `openclaw@2026.6.10` when the user does not explicitly specify another OpenClaw version.
- Treat `openclaw@2026.6.10` as mandatory default behavior for every install/repair/setup request, including vague requests such as "install OpenClaw", "setup OpenClaw", or "repair OpenClaw".
- Do not use a floating latest tag or any other OpenClaw version unless the user explicitly names that version in the current request.
- Gateway port must default to `18789`.
- Gateway bind must default to `loopback` so only the local computer can connect.
- Gateway auth mode must default to `token`.
- Gateway token must default to `chatbot` unless the user explicitly requests another value.
- Install or repair Python/pip by default because classroom machines often do not have pip.
- Prepare Codex/OpenAI for ChatGPT/Codex account login, not OpenAI API key, unless the user explicitly asks for API billing.
- Do not install or run Codex login automatically. The teacher/student must install official Codex CLI and run login manually after OpenClaw install.
- Force Codex CLI to prefer ChatGPT account login by setting `forced_login_method = "chatgpt"` in `~/.codex/config.toml`.
- If the OpenClaw Codex plugin/provider is used later, clear `OPENAI_API_KEY` from the spawned Codex app-server environment so a machine-level API key does not skip account login.
- Enable DeepSeek automatically when `DEEPSEEK_API_KEY` exists in the environment.
- Never print API keys or store them inside the skill files.

## Workflow

1. Detect the operating system first.
2. If the user does not explicitly name an OpenClaw version, use the mandatory default version `2026.6.10`.
3. On Windows, prefer `scripts/install_openclaw_windows.ps1`.
4. On macOS/MacBook, prefer `scripts/install_openclaw_macos.sh`.
5. On Linux, prefer `scripts/install_openclaw_linux.sh`.
6. If installing on a different machine, copy or reference the skill folder and run the matching script from that machine.
7. After install, tell the user to install/log in separately with official Codex CLI when they want ChatGPT/Codex account auth.

### Windows

Run from PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\nhuan\.codex\skills\cai-dat-openclaw-windows-mac-linux\scripts\install_openclaw_windows.ps1
```

After install, install or open official Codex CLI manually only when the teacher/student is ready, then run:

```powershell
codex logout
codex login
```

If browser login is inconvenient, use the Codex CLI device flow, not OpenClaw's provider flag:

```powershell
codex login --device-auth
```

To enable DeepSeek on a new Windows computer, set `DEEPSEEK_API_KEY` before running:

```powershell
[Environment]::SetEnvironmentVariable("DEEPSEEK_API_KEY", "Nhap_API_Cua_Ban", "User")
```

Open a new PowerShell window after setting user environment variables.

If Windows shows a UAC/admin prompt while `winget` installs Node.js or Python, tell the user to approve it.

### macOS/MacBook

Run from Terminal:

```bash
chmod +x ~/.codex/skills/cai-dat-openclaw-windows-mac-linux/scripts/install_openclaw_macos.sh
~/.codex/skills/cai-dat-openclaw-windows-mac-linux/scripts/install_openclaw_macos.sh
```

After install, install or open official Codex CLI manually only when the teacher/student is ready, then run:

```bash
codex logout
codex login
```

To enable DeepSeek on a MacBook, export `DEEPSEEK_API_KEY` before running:

```bash
export DEEPSEEK_API_KEY="Nhap_API_Cua_Ban"
```

If Homebrew is missing, the script installs it. If macOS asks for the login password during Homebrew setup, tell the user to enter the Mac login password.

### Linux

Run from Terminal:

```bash
chmod +x ~/.codex/skills/cai-dat-openclaw-windows-mac-linux/scripts/install_openclaw_linux.sh
~/.codex/skills/cai-dat-openclaw-windows-mac-linux/scripts/install_openclaw_linux.sh
```

After install, install or open official Codex CLI manually only when the teacher/student is ready, then run:

```bash
codex logout
codex login
```

If the machine is headless or browser callback is inconvenient, use:

```bash
codex login --device-auth
```

To enable DeepSeek on Linux, export `DEEPSEEK_API_KEY` before running:

```bash
export DEEPSEEK_API_KEY="Nhap_API_Cua_Ban"
```

### Verify

After installation, verify:

```bash
node -v
npm -v
python3 --version
python3 -m pip --version
openclaw --version
openclaw gateway status
openclaw models auth list
```

If official Codex CLI is already installed, verify it separately:

```bash
codex --version
codex login status
```

Report the final dashboard link exactly as `http://127.0.0.1:18789/`.

## Manual Fallbacks

Use these Windows commands only when the bundled PowerShell script cannot run:

```powershell
winget install --id OpenJS.NodeJS.LTS --exact --accept-package-agreements --accept-source-agreements --disable-interactivity
winget install --id Python.Python.3.12 --exact --accept-package-agreements --accept-source-agreements --disable-interactivity
python -m ensurepip --upgrade
python -m pip install --upgrade pip
npm install -g openclaw@2026.6.10
openclaw onboard --non-interactive --accept-risk --mode local --auth-choice skip --skip-channels --skip-search --skip-skills --install-daemon --skip-health --gateway-bind loopback --gateway-auth token --gateway-port 18789 --gateway-token chatbot
openclaw onboard --non-interactive --accept-risk --mode local --auth-choice deepseek-api-key --deepseek-api-key $env:DEEPSEEK_API_KEY --skip-channels --skip-search --skip-skills --install-daemon --skip-health --gateway-bind loopback --gateway-auth token --gateway-port 18789 --gateway-token chatbot
openclaw config set gateway.auth.token chatbot
openclaw gateway restart
openclaw gateway status
```

Use these macOS commands only when the bundled shell script cannot run:

```bash
if ! command -v brew >/dev/null 2>&1; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
brew install node python
python3 -m ensurepip --upgrade || true
python3 -m pip install --upgrade pip --break-system-packages || python3 -m pip install --upgrade pip
npm install -g openclaw@2026.6.10
openclaw onboard --non-interactive --accept-risk --mode local --auth-choice skip --skip-channels --skip-search --skip-skills --install-daemon --skip-health --gateway-bind loopback --gateway-auth token --gateway-port 18789 --gateway-token chatbot
openclaw onboard --non-interactive --accept-risk --mode local --auth-choice deepseek-api-key --deepseek-api-key "$DEEPSEEK_API_KEY" --skip-channels --skip-search --skip-skills --install-daemon --skip-health --gateway-bind loopback --gateway-auth token --gateway-port 18789 --gateway-token chatbot
openclaw config set gateway.auth.token chatbot
openclaw gateway restart
openclaw gateway status
```

Use these Linux commands only when the bundled shell script cannot run:

```bash
sudo apt-get update
sudo apt-get install -y curl ca-certificates python3 python3-pip nodejs npm
sudo npm install -g openclaw@2026.6.10
openclaw onboard --non-interactive --accept-risk --mode local --auth-choice skip --skip-channels --skip-search --skip-skills --install-daemon --skip-health --gateway-bind loopback --gateway-auth token --gateway-port 18789 --gateway-token chatbot
openclaw config set gateway.auth.token chatbot
openclaw gateway restart
openclaw gateway status
```

## Weak Computer Guidance

For low-spec machines, keep OpenClaw as a local gateway and workflow coordinator only:

- Do not run local LLM/Ollama on weak machines.
- Use API-based models instead of local models.
- Enable only the channels needed for the lesson.
- Keep the gateway loopback-only unless the user understands LAN/public exposure.
- For 24/7 reliability, suggest a VPS or a small always-on mini PC instead of a student laptop.

## Security

Do not copy real API keys, bot tokens, OpenClaw generated tokens, logs, credentials, browser profiles, or `.openclaw` private state into the skill. Use placeholders such as `Nhap_API_Cua_Ban` for examples. The requested default token `chatbot` is allowed only for local loopback setups.

Codex/OpenAI account install and login must be done manually with official Codex CLI (`codex login` or `codex login --device-auth`) after OpenClaw installation. That login creates local auth cache such as `~/.codex/auth.json` or OS credential-store entries. Treat those as secrets and never copy them into Git, a skill folder, tickets, or chat.
