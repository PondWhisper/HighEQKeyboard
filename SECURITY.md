# Security Notes

`HighEQKeyboard` 是学习 Demo。真实项目中不应该把大模型 API Key 写在 iOS 客户端或 Git 仓库中。

当前处理方式：

- Swift 代码中只保留 `<GEMINI_API_KEY_FROM_BACKEND_OR_CONFIG>` 占位符。
- `backend-proxy/` 提供一个本地后端代理 Demo，默认返回 mock 数据，不会自动访问外部服务。
- 面试展示时只讲架构：客户端请求后端，后端管理密钥、组织 prompt、统一错误处理和返回 JSON。

后续真实上线前需要补：

- 服务端环境变量或密钥管理。
- 请求鉴权和限流。
- 日志脱敏，避免记录用户原文和密钥。
- 超时、重试和错误码。
- 用户隐私提示和数据保留策略。

