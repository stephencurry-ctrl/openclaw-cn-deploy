# 千问 API Key 报 401？先看 Key 的前缀

> 适用：把千问（Qwen / 阿里云）API Key 填进 OpenClaw、Dify、n8n 或任何 OpenAI 兼容客户端后，报 `401 invalid_api_key` 或 `Invalid API-key provided`。

## 一句话结论

**不是 Key 坏了，大概率是 Key 和端点（Base URL）没配对。**

| Key 形态 | 属于 | 应该用的 Base URL（OpenAI 兼容） |
| --- | --- | --- |
| `sk-ws-` 开头 | 千问AI平台（中国）· 标准按量付费 Key | `https://maas.qianwenaiapi.com/compatible-mode/v1` |
| `sk-` 开头（旧版百炼） | 阿里云百炼 / ModelStudio | `https://dashscope.aliyuncs.com/compatible-mode/v1` |
| `sk-sp-` 开头 | Coding Plan / Token Plan 套餐 Key | 用套餐专属端点，不能混用 |
| 其它 provider 的 Key | 比如 OpenAI / Kimi / DeepSeek | 填对应 provider 的端点 |

> 用 `sk-ws-` 的 Key 去请求 `dashscope.aliyuncs.com` 或 `dashscope-intl.aliyuncs.com`，会返回 401 —— 这是平台/地域不匹配，不是 Key 失效。

## 30 秒自检：你的 Key 到底通不通

```bash
K='你的Key'
curl -s -m 20 -w '\nHTTP %{http_code}\n' \
  https://maas.qianwenaiapi.com/compatible-mode/v1/models \
  -H "Authorization: Bearer $K"
```

- 返回一长串模型 JSON（HTTP 200）→ Key 正常，走下面「在 OpenClaw 里怎么配」；
- 返回 `invalid_api_key`（401）→ 换端点试，或去控制台重新生成 Key。

再打一次对话确认能真的用：

```bash
curl -s https://maas.qianwenaiapi.com/compatible-mode/v1/chat/completions \
  -H "Authorization: Bearer $K" -H 'Content-Type: application/json' \
  -d '{"model":"qwen-plus","messages":[{"role":"user","content":"回复四个字：接口可用"}],"max_tokens":32}'
```

## 在 OpenClaw 里怎么配（实测 2026.12.21）

OpenClaw 内置的 `qwen-standard-api-key-cn` 写死了 `dashscope.aliyuncs.com`，对 `sk-ws-` 的 Key 不通。
解决办法：用「自定义 OpenAI 兼容 Provider」把端点指到 `maas.qianwenaiapi.com`。

```bash
export PATH=$HOME/.local/node24/bin:$PATH
export QWEN_API_KEY='你的Key'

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
openclaw agent -m "回复四个字：接口可用"
```

生成后的配置在 `~/.openclaw/openclaw.json` 的 `models.providers` 里，类似：

```json
{
  "custom-maas-qianwenaiapi-com": {
    "baseUrl": "https://maas.qianwenaiapi.com/compatible-mode/v1",
    "api": "openai-completions",
    "apiKey": "sk-***",
    "models": [{ "id": "qwen-plus", "name": "qwen-plus" }]
  }
}
```

## 常见追问

**Q：这个 Key 能看到多少个模型？**
A：实测 2026-12-26 的 `sk-ws-` Key 在 `/models` 返回 197 个，包括 `qwen-plus`、`qwen-max`、`qwen3.7-plus`、`qwen3.7-max`、`qwen3-coder-plus`、`deepseek-v4-*`、`kimi-k3`、`glm-5.4` 等。用 `qwen-plus` 最省心。

**Q：换模型要重新 onboard 吗？**
A：不必。把 `--custom-model-id` 换成目标模型重跑一次 onboard，或直接改 `openclaw.json` 里的模型 id。

**Q：Key 会存在哪里？安全吗？**
A：明文存在 `~/.openclaw/openclaw.json`（models.providers 里）。别把该文件提交到 Git、别发群里截图；控制台随时可以删除/重建 Key。