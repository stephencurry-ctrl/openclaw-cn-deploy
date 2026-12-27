# 常见问题（FAQ）

## 安装阶段

**Q1. Linux / WSL 上装到一半提示 `Administrator privileges required; enter your password`？**
官方脚本会用系统的 apt 装 Node，所以要 sudo。没有密码或不想给权限时，先装用户级 Node 24：

```bash
curl -fsSL https://nodejs.org/dist/v24.24.0/node-v24.24.0-linux-x64.tar.xz -o /tmp/node.tar.xz
mkdir -p ~/.local && tar -xJf /tmp/node.tar.xz -C ~/.local
mv ~/.local/node-v24.24.0-linux-x64 ~/.local/node24
export PATH="$HOME/.local/node24/bin:$PATH"
```

再跑官方安装脚本：`curl -fsSL https://openclaw.ai/install.sh | bash -s -- --no-onboard`。
或者直接用本仓库的 `install-cn.sh`。

**Q2. 安装脚本提示 `Could not resolve target Node requirement; using >=24.16.0 <25 || >=26.1.0`？**
只是警告，可以继续装。

**Q3. 装完提示 `openclaw: command not found`？**
PATH 里没有 Node 的 bin 目录。执行 `export PATH="$HOME/.local/node24/bin:$PATH"`，并写进 `~/.bashrc`。

## 配置阶段

**Q4. 千问 Key 填进去报 401 `invalid_api_key`？**
先看 Key 前缀：`sk-ws-` 开头的只能用 `https://maas.qianwenaiapi.com/compatible-mode/v1`；老 `sk-` 用 `dashscope.aliyuncs.com`。详见 [qwen-key-401.md](qwen-key-401.md)。

**Q5. onboard 提示 `Gateway did not become reachable ... ECONNREFUSED 127.0.0.1:18789`？**
配置已经写好了，只是网关服务没起。执行：

```bash
openclaw gateway install
openclaw gateway status
```

**Q6. WSL 里起网关，Windows 浏览器能打开吗？**
可以。WSL2 默认会把 localhost 端口映射到 Windows，直接访问 `http://127.0.0.1:18789/` 即可。

**Q7. 想换模型怎么办？**
重跑一次 `openclaw onboard ... --custom-model-id <新模型>`，或编辑 `~/.openclaw/openclaw.json` 里的模型 id。

## 使用阶段

**Q8. `openclaw doctor` 报 `Memory system not found in workspace`？**
不是致命错误，doctor 最后仍显示 complete；按它提示运行 `openclaw memory index --force --agent main` 即可。

**Q9. 回复很慢或超时？**
先用 `curl` 直接打端点测通断；`qwen-plus` 通常 2–5 秒返回；检查余额/配额。

**Q10. 想彻底卸载？**

```bash
openclaw gateway stop
openclaw gateway uninstall
rm -rf ~/.openclaw
npm rm -g openclaw
```

Windows 还要删计划任务：`schtasks /Delete /F /TN "OpenClaw Gateway"`