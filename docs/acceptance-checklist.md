# OpenClaw 装完验收清单（4 项）

> 装完 ≠ 能用。逐项跑完并把结果截图，才算真正装好。

- [ ] **1. 版本**：`openclaw --version`
  - 通过：输出形如 `OpenClaw 2026.12.21 (65b513a)`
  - 不通过：`command not found` → `export PATH="$HOME/.local/node24/bin:$PATH"` 并重开终端

- [ ] **2. 网关**：`openclaw gateway status`
  - 通过：`Runtime: running`，`Listening: 127.0.0.1:18789`
  - 不通过：`Runtime: stopped` → `openclaw gateway install`，再等 10 秒重查

- [ ] **3. 面板**：`curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:18789/`
  - 通过：`200`
  - 不通过：网关没起，回到第 2 项

- [ ] **4. 对话**：`openclaw agent -m "回复四个字：接口可用"`
  - 通过：回复里有「接口可用」
  - 不通过：看下面 FAQ 的「回复报错」

## 全部通过之后

```bash
openclaw dashboard        # 打开控制台 UI（或浏览器访问 http://127.0.0.1:18789/）
```

## 常见失败对照

| 卡在哪 | 大概率原因 | 处理 |
| --- | --- | --- |
| 第 1 项 | Node 不在 PATH | 重新 `source ~/.bashrc` 或手动 export |
| 第 2 项 | 服务没装/没起 | `openclaw gateway install` 或 `openclaw gateway restart` |
| 第 4 项 401 | Key 与端点不匹配 | 看 `qwen-key-401.md` |
| 第 4 项超时 | 网络/模型服务波动 | 换 `qwen-plus`；`curl` 手测端点是否通 |