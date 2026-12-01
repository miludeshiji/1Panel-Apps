# Oh My CPA

Oh My CPA 是 CLIProxyAPI 的 Web 控制台，可管理提供商、OAuth 账号、客户端密钥和路由，并查看请求用量与费用。1Panel 应用包 **0.4.19.1** 使用 Oh My CPA 和 CLIProxyAPI 的官方 `latest` 镜像，支持 amd64 和 arm64。

## 安装

1. 同步 1Panel 本地应用列表，找到 **Oh My CPA** 并安装。控制台端口默认 `8080`，网关端口默认 `8317`。
2. 用以下命令生成「CPA 管理密钥」。首次安装时可将「数据加密密钥」留空，由应用自动生成。使用已有数据库时，请沿用原密钥。

   ```bash
   openssl rand -hex 24
   ```

3. 打开控制台，用 CPA 管理密钥登录。通过服务器 IP 直接访问时，在 1Panel 安装的高级设置中允许控制台端口外部访问。通过反向代理访问时，将「控制台访问地址」设为浏览器使用的完整地址，例如 `https://cpa.example.com`。
4. 在控制台添加提供商或 OAuth 账号，并创建客户端 API 密钥。网关只在宿主机回环地址发布端口，宿主机上的 OpenAI 兼容客户端可使用 `http://127.0.0.1:8317/v1`。如需远程调用，先配置客户端密钥，再通过 HTTPS 反代需要的模型 API 路径。

## 在控制台中更新

已安装 **0.4.19** 的实例，先在 1Panel 的本地应用列表中升级到 **0.4.19.1**。升级脚本会沿用原来填写的密钥，或迁移数据卷中自动生成的密钥。

如果曾手动修改旧版安装目录中 `.env` 的密钥，升级前把正在使用的 `OMCPA_MASTER_KEY=...` 配置复制到 `data/omc-master-key.env` 并设为仅文件所有者可读写（`chmod 600`），以便在 1Panel 重写 `.env` 时保留它。

安装或升级完成后，在 Docker 宿主机运行一次官方更新器安装命令。

```bash
docker run --rm --pull always -u 0 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  wiziscool/oh-my-cpa:latest updater install
```

之后可在 Oh My CPA 的「系统信息」页检查更新，点击「立即更新」后由更新器拉取镜像并重建对应容器。同一台主机运行多个实例时，可用安装命令的 `--container` 和 `--cpa-container` 参数指定容器。若 1Panel 重建控制台后提示找不到更新器，再运行一次安装命令恢复连接。[上游升级说明](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/install/upgrade.md)

## 数据与备份

- 网关配置、OAuth 凭据、日志和插件保存在应用安装目录的 `data/cpa/` 下。
- 控制台 SQLite 数据库保存在本 Compose 项目的 `oh-my-cpa-data` 命名卷中。
- 新版包把自动生成或迁移的密钥保存在安装目录的 `data/omc-master-key.env`。手动填写的密钥来自安装目录的 `.env`。
- 升级前同时备份应用安装目录（含密钥配置）和控制台命名卷。恢复或升级时沿用原密钥。

## 数据加密密钥报错

若首次安装时日志报 `master key must be at least 32 bytes or a 64-character hex key`，运行 `openssl rand -hex 32`，将输出的 64 个十六进制字符填入现有应用安装目录的 `.env` 中作为 `OMCPA_MASTER_KEY`，然后在同一目录重建控制台容器。若实例此前已正常运行，请填回原密钥。

```bash
docker compose up -d --no-deps --force-recreate oh-my-cpa
```

## 官方文档

- [Oh My CPA 快速开始](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/quickstart.md)
- [连接已有 CLIProxyAPI 的独立部署说明](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/install/standalone.md)
