# Oh My CPA

Oh My CPA 是 CLIProxyAPI 的 Web 控制台，可管理提供商、OAuth 账号、客户端密钥和路由，并查看请求用量与费用。本应用安装 Oh My CPA **0.4.19** 和独立的 CLIProxyAPI **8.1.8** 网关，支持 amd64 和 arm64。

## 安装

1. 同步 1Panel 本地应用列表，找到 **Oh My CPA** 并安装。控制台端口默认 `8080`，网关端口默认 `8317`。
2. 用以下命令生成「CPA 管理密钥」。首次安装时可将「数据加密密钥」留空，由应用自动生成。使用已有数据库时，请沿用原密钥。

   ```bash
   openssl rand -hex 24
   ```

3. 打开控制台，用 CPA 管理密钥登录。通过服务器 IP 直接访问时，在 1Panel 安装的高级设置中允许控制台端口外部访问。通过反向代理访问时，将「控制台访问地址」设为浏览器使用的完整地址，例如 `https://cpa.example.com`。
4. 在控制台添加提供商或 OAuth 账号，并创建客户端 API 密钥。网关只在宿主机回环地址发布端口，宿主机上的 OpenAI 兼容客户端可使用 `http://127.0.0.1:8317/v1`。如需远程调用，先配置客户端密钥，再通过 HTTPS 反代需要的模型 API 路径。

## 数据与升级

- 网关配置、OAuth 凭据、日志和插件保存在应用安装目录的 `data/cpa/` 下。
- 控制台的 SQLite 数据库和自动生成的 `.master-key` 保存在本 Compose 项目的 `oh-my-cpa-data` 命名卷中。
- 升级前同时备份应用安装目录（含 `.env`）和控制台命名卷。恢复或升级时沿用原数据加密密钥。容器版本由 1Panel 管理。

## 数据加密密钥报错

若首次安装时日志报 `master key must be at least 32 bytes or a 64-character hex key`，运行 `openssl rand -hex 32`，将输出的 64 个十六进制字符填入现有应用安装目录的 `.env` 中作为 `OMCPA_MASTER_KEY`，然后在同一目录重建控制台容器。

```bash
docker compose up -d --no-deps --force-recreate oh-my-cpa
```

若实例此前已正常运行，请恢复它原来的数据加密密钥。

## 官方文档

- [Oh My CPA 快速开始](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/quickstart.md)
- [连接已有 CLIProxyAPI 的独立部署说明](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/install/standalone.md)
