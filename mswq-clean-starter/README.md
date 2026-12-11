# MSWQ Clean Starter — 独立空白门户基础版

本项目独立编写，不是原 MSWQ 的源代码副本，也不是原系统的完整功能复刻。未读取或复制原生产数据库、上传文件、密钥、业务 HTML 或 Git 历史，未修改原 GitHub 或 Cloudflare。

## 实际功能

- 德语界面，黑白灰与绿色品牌点缀，响应式侧栏及卡片。
- 公开首页，无 IP 白名单；只有管理员明确发布的内容才显示。
- 管理员密码 + Google Authenticator 兼容 TOTP，8 小时会话，登出，登录限流及验证码防重放。
- 文字笔记、网址收藏、分类、草稿、编辑、发布、撤回及删除。
- 通用 PDF、DOCX、图片、TXT、CSV 文件上传与下载；最大 10 MB；默认草稿；不运行上传内容，不提供可执行 HTML 托管。
- 可选的 Telegram 私聊计算器：百分比及周一至周五工作日计算（不含法定节假日），通过指定自己的 chat ID 限制使用。
- 全新 D1 和 R2，初始化无业务记录。

未实现：原版 UI 精确还原、DOCX 样式保持编辑及导出、群发或对话脚本工具、旧业务工具、HTML 运行与截图预览、Gmail OAuth 邮件提醒、节假日数据与定时监控、原版一键备份。此包不是原版的无损替代品。

## 新账号独立部署

使用 Cloudflare Workers + D1 + R2。Wrangler 配置示例沿用原项目的配置形式，但没有绑定任何旧资源。

1. 将 ZIP 解压后的项目文件上传到新的私有 GitHub 仓库。不要上传 `.git`、`.env`、`.dev.vars` 或填入密钥的配置。
2. 确认 CLI/部署工具当前登录的是**新 Cloudflare 账号**。需要 Node.js 22+（仅用于本地开发/CLI，不要求网站访客安装）。如需 CLI，可使用 `npx wrangler`，并以 Cloudflare 当前文档为准。
3. 为新项目创建独立 Worker 名称、D1 数据库与 R2 bucket。确认名称不存在冲突，不复用任何已有数据库或存储桶。需要根据账户状态启用 R2。
4. 将 `wrangler.example.toml` 复制为 `wrangler.toml`，填写新数据库 UUID，并将 Worker、数据库与存储桶名称改为刚创建的名称。
5. 对刚创建的空数据库运行 `npx wrangler d1 migrations apply DB --remote`。不要对原项目运行。
6. 用 `npx wrangler deploy` 部署 Worker。未设置管理员密钥时后台禁止登录。初次部署后立即配置新密码和 TOTP（通过 Cloudflare Worker secrets，不要提交到 GitHub）。
7. `npx wrangler secret put ADMIN_PASSWORD`：输入全新随机密码，至少 16 字符，建议 24 字符以上。
8. `npx wrangler secret put TOTP_SECRET`：输入全新随机 20 字节以上的 Base32 密钥（可在自己的设备上用 Python 标准库生成：`python -c "import secrets,base64;print(base64.b32encode(secrets.token_bytes(20)).decode())"`）。在 Google Authenticator 中选择手动输入设置密钥，类型为基于时间（6 位、30 秒）。不要将密钥交给第三方，不要放在聊天或代码中。保留离线恢复副本。改密码不会撤销已有会话；怀疑泄露时清空新数据库的 sessions 表并轮换两种凭据。
9. 访问新 Worker 地址 `/` 和 `/admin`，确认首页为空，后台需要两种凭据。创建一条无敏感信息的测试笔记，先检查草稿不可见，再发布、撤回、删除。公共页面没有 IP 限制，切勿发布敏感资料。

Cloudflare 文档：https://developers.cloudflare.com/workers/wrangler/configuration/ 、https://developers.cloudflare.com/d1/reference/migrations/ 、https://developers.cloudflare.com/r2/get-started/workers-api/

## 可选 Telegram 私聊计算器

仅使用新机器人，且只响应一个自己控制的私聊 ID，不支持群发、第三方目标监控或收集其他用户资料。

在 Worker secrets 中设置 `TELEGRAM_TOKEN`、`TELEGRAM_CHAT_ID`（自己的私聊 ID）和 `TELEGRAM_WEBHOOK_SECRET`（全新随机安全字符串，使用字母、数字、下划线、连字符）。通过 Telegram Bot API `setWebhook` 将 `url` 设为新 Worker 的 HTTPS 地址加 `/telegram`，`secret_token` 设为同一个 webhook secret；仅允许 `message` 更新。令牌不得写入 GitHub 或日志。不要修改任何原机器人 webhook。

发送 `/percent 1000 15`，结果应为 `150`；发送 `/workdays 2026-12-11 1`，结果应为 `2026-12-14`（仅计算周一到周五，不含节假日）。

## 本地核验与局限

`npm run check` 检查 JS 语法；`npm test` 使用 Node 22 内置 SQLite 测试核心流程，无第三方依赖。测试覆盖 TOTP 标准向量、基本计算、空白首页、登录、跨站请求拦截、草稿及发布、转义和删除。测试中使用的密码与 TOTP 是公开测试数据，不得用于部署。

没有在真实 Cloudflare 或 Telegram 生产环境部署测试；需要在新账户完成绑定、上传下载和 webhook 验收。登录限流是全局的，生产服务应结合 Cloudflare WAF/Turnstile 等措施降低滥用风险；这不要求前端访客加入 IP 白名单。文件内容仍需管理员自行审核后方可发布。
