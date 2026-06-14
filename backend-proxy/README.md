# HighEQKeyboard Backend Proxy Demo

这个目录是 `HighEQKeyboard` 的后端代理实验，用来支撑面试中的“后端服务研发 / AI API 接入”表述。

核心目标：

- 客户端不直接保存大模型 API Key。
- 客户端把用户输入发给后端 `/suggest`。
- 后端负责 prompt 组织、错误处理和返回统一 JSON。
- 当前默认使用 mock 回复，保护本机安全，不会自动请求外部服务。

## 运行方式

```bash
python3 server.py
```

服务启动后监听：

```text
http://127.0.0.1:8765
```

测试请求：

```bash
curl -X POST http://127.0.0.1:8765/suggest \
  -H 'Content-Type: application/json' \
  -d '{"text":"我现在有点不知道怎么回对方"}'
```

示例响应：

```json
{
  "suggestions": [
    "我理解你的意思，我们可以慢慢说。",
    "这个点很重要，我想再确认一下你的想法。",
    "谢谢你告诉我，我会认真考虑。"
  ],
  "source": "mock"
}
```

## 面试复述

```text
这个项目最开始是客户端直连大模型 API 的学习 Demo。为了更接近真实工程，我补了一个后端代理层：客户端只把输入文本发给后端，后端统一做 prompt 组织、错误处理和结果格式化。真实 API Key 不放在客户端，后续可以放在服务端环境变量或密钥管理系统里。
```

## 当前边界

- 默认 mock，不会自动请求真实 Gemini API。
- 只实现最小 `/suggest` 接口，没有数据库、登录、限流和审计。
- 如果后续接真实大模型，应增加鉴权、限流、日志脱敏、超时控制和错误码设计。

