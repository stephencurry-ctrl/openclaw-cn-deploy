#!/usr/bin/env bash
# OpenClaw 中文部署助手（社区脚本，非官方）
# 作用：在没有 sudo 的 Linux / WSL 上准备好用户级 Node 24，再调用官方安装脚本
# 用法：bash install-cn.sh
set -euo pipefail

NODE_DIR="$HOME/.local/node24"
NODE_VERSION="v24.24.0"
MIN_MAJOR=24

log()  { printf '\033[1;36m[openclaw-cn]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

node_ok() {
  command -v node >/dev/null 2>&1 || return 1
  local major minor
  major=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
  minor=$(node -p 'process.versions.node.split(".")[1]' 2>/dev/null || echo 0)
  [ "$major" -gt "$MIN_MAJOR" ] && return 0
  [ "$major" -eq "$MIN_MAJOR" ] && [ "$minor" -ge 16 ] && return 0
  return 1
}

install_user_node() {
  local arch
  case "$(uname -m)" in
    x86_64|amd64) arch="linux-x64" ;;
    aarch64|arm64) arch="linux-arm64" ;;
    *) die "暂不支持的架构：$(uname -m)，请手动安装 Node 24" ;;
  esac
  local name="node-${NODE_VERSION}-${arch}"
  local url="https://nodejs.org/dist/${NODE_VERSION}/${name}.tar.xz"
  local tmp
  tmp="$(mktemp -d)"
  log "下载 Node ${NODE_VERSION}（${arch}）到 ${NODE_DIR} ..."
  if command -v curl >/dev/null 2>&1; then
    curl -fSL --retry 3 "$url" -o "$tmp/node.tar.xz"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "$tmp/node.tar.xz" "$url"
  else
    die "需要 curl 或 wget"
  fi
  mkdir -p "$HOME/.local"
  rm -rf "$NODE_DIR"
  tar -xJf "$tmp/node.tar.xz" -C "$tmp"
  mv "$tmp/$name" "$NODE_DIR"
  rm -rf "$tmp"
  export PATH="$NODE_DIR/bin:$PATH"
}

case "$(uname -s)" in
  Linux) : ;;
  Darwin) warn "macOS 上官方脚本会用 Homebrew 装 Node（没有 brew 会先装 brew），本脚本仅处理 PATH。" ;;
  *) die "这个脚本只支持 Linux / WSL / macOS；Windows 请在 PowerShell 里运行：iwr -useb https://openclaw.ai/install.ps1 | iex" ;;
esac

if node_ok; then
  log "已检测到可用的 Node $(node -v)"
else
  if [ -d "$NODE_DIR/bin" ]; then
    export PATH="$NODE_DIR/bin:$PATH"
  fi
  if ! node_ok; then
    install_user_node
  fi
  log "Node 就绪：$(node -v)"
fi

export PATH="$NODE_DIR/bin:$PATH"
if ! grep -q '.local/node24/bin' "$HOME/.bashrc" 2>/dev/null; then
  # shellcheck disable=SC2016
  printf '\nexport PATH="$HOME/.local/node24/bin:$PATH"\n' >> "$HOME/.bashrc"
  log "已把 Node 路径写入 ~/.bashrc（新终端自动生效）"
fi

log "开始调用 OpenClaw 官方安装脚本（--no-onboard）..."
curl -fsSL https://openclaw.ai/install.sh | bash -s -- --no-onboard

log "安装完成。"
if command -v openclaw >/dev/null 2>&1; then
  openclaw --version || true
fi
cat <<'EOF'

下一步：
  1) 配置模型：openclaw onboard
  2) 启动网关：openclaw gateway install && openclaw gateway status
  3) 验收：openclaw agent -m "回复四个字：接口可用"
千问 sk-ws- 开头的 Key 报 401 的话，看 docs/qwen-key-401.md
EOF
