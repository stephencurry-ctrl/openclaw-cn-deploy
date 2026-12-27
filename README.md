# OpenClaw 中文部署笔记（Linux / WSL / Windows）

> 实测可复现的中文部署踩坑记录 + 一键脚本。**非官方仓库**，与 OpenClaw 项目方无关联；项目版权归 [openclaw/openclaw](https://github.com/openclaw/openclaw)（MIT）所有。

主仓库：<https://github.com/openclaw/openclaw> ｜ 官方文档：<https://docs.openclaw.ai>

我们只做一件官方文档没细说、但国内用户最容易卡住的事：**把「装不上、Key 报 401、网关起不来」这三类问题讲明白。**

---

## 目录

- [一分钟版本](#一分钟版本)
- [Linux / WSL 一键脚本](#linux--wsl-一键脚本)
- [Windows 安装](#windows-安装)
- [配置（onboard）](#配置onboard)
- [验收 4 项](#验收-4-项)
- [最常卡住的 3 个坑](#最常卡住的-3-个坑)
- [千问 API Key 报 401 专题](docs/qwen-key-401.md)
- [完整 FAQ](docs/faq.md)
- [验收清单（可打印）](docs/acceptance-checklist.md)

---

## 一分钟版本

```bash
# 1）装（Linux/WSL/macOS）
curl -fsSL https://openclaw.ai/install.sh | bash -s -- --no-onboard

# 2）配（接通模型；千问 sk-ws- Key 看 docs/qwen-key-401.md）
openclaw onboard

# 3）验
openclaw --version
openclaw gateway status      # Runtime: running
openclaw agent -m "回复四个字：接口可用"
```

---

## Linux / WSL 一键脚本

适用：Ubuntu 20.04 / 22.04 / 24.04、Debian、WSL2；x86_64 或 arm64。**不需要 sudo**。

```bash
curl -fsSL https://raw.githubusercontent.com/stephencurry-ctrl/openclaw-cn-deploy/main/install-cn.sh | bash
# 或下载后执行：
# bash install-cn.sh
```

脚本做的事：

1. 检查是否已有 Node ≥ 24.16（没有就下载 Node 24 解压到 `~/.local/node24`，不动系统）；
2. 把 `~/.local/node24/bin` 写进 `~/.bashrc`（没有就追加）；
3. 调官方安装脚本 `install.sh --no-onboard`；
4. 打印 `openclaw --version` 和下一步提示。

> 为什么不用官方脚本自动装的 Node：官方脚本在 Linux 上会用 `apt` 装 Node 并要求 sudo 密码（见 `docs/faq.md` 第 1 条）。没有 sudo 权限的环境会直接卡住。

---

## Windows 安装

PowerShell（管理员不需要）：

```powershell
iwr -useb https://openclaw.ai/install.ps1 | iex
```

- 想只装不引导：`& ([scriptblock]::Create((iwr -useb https://openclaw.ai/install.ps1))) -NoOnboard`
- 脚本被拦：`Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`（仅当前窗口生效）
- 已装 Node 24.16+ 可以直接：`npm install -g openclaw@latest`

---

## 配置（onboard）

交互式：

```bash
openclaw onboard --install-daemon
```

非交互（例如用千问自定义端点，实测 2026-12-21 版本）：

```bash
openclaw onboard --non-interactive --accept-risk \
  --auth-choice custom-api-key \
  --custom-base-url https://maas.qianwenaiapi.com/compatible-mode/v1 \
  --custom-model-id qwen-plus \
  --custom-compatibility openai \
  --custom-text-input \
  --custom-api-key "$QWEN_API_KEY" \
  --skip-channels --skip-skills --skip-search --skip-ui --skip-hooks \
  --gateway-port 18789 --gateway-bind loopback
openclaw gateway install
```

---

## 验收 4 项

| # | 命令 | 期望 |
|---|------|------|
| 1 | `openclaw --version` | 有版本号，例如 `OpenClaw 2026.12.21 (65b513a)` |
| 2 | `openclaw gateway status` | `Runtime: running`，`Listening: 127.0.0.1:18789` |
| 3 | `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:18789/` | `200` |
| 4 | `openclaw agent -m "回复四个字：接口可用"` | 回复包含「接口可用」 |

---

## 最常卡住的 3 个坑

| 现象 | 原因 | 解法 |
|------|------|------|
| Linux 上装到一半要 sudo 密码 | 官方脚本用 apt 装 Node | 先装用户级 Node 24，或直接用本仓库 `install-cn.sh` |
| 填了千问 Key 一直 401 `invalid_api_key` | `sk-ws-` 开头的新版按量 Key 只认 `maas.qianwenaiapi.com`，不认 `dashscope.aliyuncs.com` | 用自定义 OpenAI 兼容 provider，见 [docs/qwen-key-401.md](docs/qwen-key-401.md) |
| `Gateway did not become reachable` | onboard 跑完但网关服务没有启动 | `openclaw gateway install` 后 `openclaw gateway status` |

---

## 需要远程协助？

这套流程我自己在 WSL2 Ubuntu + 千问 Key 上完整走通过（含网关常驻、验收 4 项全过）。
如果你不想折腾，可以找我远程代部署（Windows / macOS / Linux / WSL 都行）：
- 闲鱼搜「OpenClaw小龙虾远程安装」（商品 ID 1112644944506）
- 说明：付费服务与 OpenClaw 项目方无关，属第三方技术支持；不接代考、刷单、破解、灰产类需求。

---

## 免责声明 / License

- 本仓库仅为社区中文笔记和脚本，与 `openclaw/openclaw` 项目无任何关联。
- 所有命令均以官方文档为准：<https://docs.openclaw.ai>；OpenClaw 为 MIT 协议开源项目。
- 本仓库内容采用 MIT 协议，见 [LICENSE](LICENSE)。
