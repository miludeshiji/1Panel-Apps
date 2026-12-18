# Oh My CPA

Oh My CPA 是 CLIProxyAPI 的 Web 控制台，可管理提供商、OAuth 账号、客户端密钥和路由，并查看请求用量与费用。1Panel 应用包 **0.4.19.2** 使用 Oh My CPA 和 CLIProxyAPI 的官方 `latest` 镜像，支持 amd64 和 arm64。

## 安装

1. 同步 1Panel 本地应用列表，找到 **Oh My CPA** 并安装。控制台端口默认 `8080`，网关端口默认 `8317`。
2. 用以下命令生成「CPA 管理密钥」。首次安装时可将「数据加密密钥」留空，由应用自动生成。使用已有数据库时，请沿用原密钥。

   ```bash
   openssl rand -hex 24
   ```

3. 打开控制台，用 CPA 管理密钥登录。通过服务器 IP 直接访问时，在 1Panel 安装的高级设置中允许控制台端口外部访问。通过反向代理访问时，将「控制台访问地址」设为浏览器使用的完整地址，例如 `https://cpa.example.com`。
4. 在控制台添加提供商或 OAuth 账号，并创建客户端 API 密钥。网关只在宿主机回环地址发布端口，宿主机上的 OpenAI 兼容客户端可使用 `http://127.0.0.1:8317/v1`。如需远程调用，先配置客户端密钥，再通过 HTTPS 反代需要的模型 API 路径。

## 从旧版 1Panel 应用包升级

**使用 0.4.19 或 0.4.19.1 且插件在容器内存有数据时，请先迁移，再点击升级。** 1Panel 会在运行升级脚本前删除旧容器。首次安装、没有插件数据或已将 `/CLIProxyAPI/data` 挂载到 `./data/cpa/data` 的实例可跳过复制。

以 root 身份进入当前应用安装目录，先备份安装目录和控制台命名卷。以下命令会停止 CPA 并复制完整数据目录。若目标目录已存在，命令会提前退出，请检查现有挂载和目录内容。

```bash
(
  set -eu
  umask 077
  cid=$(docker compose ps -aq cpa)
  test -n "$cid"
  test ! -e data/cpa/data
  test ! -L data/cpa/data
  tmp=$(mktemp -d data/cpa/.migrate.XXXXXX)
  docker stop -t 45 "$cid"
  docker cp -a "$cid:/CLIProxyAPI/data" "$tmp/data"
  mv -T "$tmp/data" data/cpa/data
  rmdir "$tmp"
)
```

使用 CPA 额度管理时，确认 `data/cpa/data/credit-manager/` 下的 `credit-manager.db` 和 `key-peppers` 均已复制，另存一份安全备份。复制失败时先用 `docker compose start cpa` 恢复原容器，排查后再迁移。复制成功后保持 CPA 停止，避免新写入遗漏。

如果曾手动修改旧版安装目录中 `.env` 的密钥，升级前把正在使用的 `OMCPA_MASTER_KEY=...` 配置复制到 `data/omc-master-key.env` 并设为仅文件所有者可读写（`chmod 600`），以便在 1Panel 重写 `.env` 时保留它。

在 1Panel 本地应用列表中升级到 **0.4.19.2**。升级脚本会沿用原来填写的控制台加密密钥，或迁移命名卷中自动生成的密钥。

## 在控制台中更新

安装或升级完成后，在 Docker 宿主机运行一次官方更新器安装命令。

```bash
docker run --rm --pull always -u 0 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  wiziscool/oh-my-cpa:latest updater install
```

之后可在 Oh My CPA 的「系统信息」页检查更新，点击「立即更新」后由更新器拉取镜像并重建对应容器。同一台主机运行多个实例时，可用安装命令的 `--container` 和 `--cpa-container` 参数指定容器。若 1Panel 重建控制台后提示找不到更新器，再运行一次安装命令恢复连接。[上游升级说明](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/zh/install/upgrade.md)

## 数据与备份

- 网关配置、OAuth 凭据和日志保存在应用安装目录的 `data/cpa/` 下。插件程序位于 `data/cpa/plugins/`，容器的 `/CLIProxyAPI/data` 对应宿主机的 `data/cpa/data/`。
- 备份 [CPA 额度管理](https://github.com/yuluo688/credit-manager) 时，停止 CPA 并保存完整的 `data/cpa/data/credit-manager/`。丢失 `key-peppers` 会导致原有插件密钥失效。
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
