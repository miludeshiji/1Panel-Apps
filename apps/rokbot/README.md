# RokBot

RokBot 是自托管 AI 助手。Host 管理 Bot、对话和模型配置，`box` 提供 Linux 执行桌面。本应用包对应上游 [v2026.12.06](https://github.com/hongfaqiu/rokbot/releases/tag/v2026.12.06)，支持 Linux amd64 和 arm64。

## 准备镜像

在 1Panel 所在的 Linux 节点准备 Git、Python 3.9+、Docker Engine 26.0+ 和 Compose 2.26+。上游建议 4 核 8 GB 内存和 40 GB 可用磁盘空间，最低配置为 2 核 4 GB 和 20 GB 可用磁盘空间。

ARM64 节点原生运行 Host，通过 QEMU/binfmt 模拟运行 amd64 的 `box`。请先在 Docker 宿主机启用 x86-64 模拟。镜像准备和面板安装都会检查模拟是否可用。上游将单机模拟标为实验性。 [上游 ARM 部署说明](https://github.com/hongfaqiu/rokbot/blob/v2026.12.06/docs/deployment.md)

进入本地应用包的 `2026.12.06` 目录，在 1Panel 使用的同一个 Docker 守护进程上准备镜像。构建脚本使用固定版本的上游工具下载并校验所需文件，准备 `rokbot-host:2026.12.06` 和 `rokbot-box-input:7891cb0`。

```bash
bash scripts/prepare-images.sh
```

如果节点装有 Node.js 22.12+ 以及 7-Zip 或 bsdtar，可以在首次准备镜像时改用下面的命令，把网页版一并内置到本地 Host 镜像中。

```bash
bash scripts/prepare-images.sh --with-web
```

## 在 1Panel 安装

1. 刷新 1Panel 本地应用列表，选择 **RokBot** 并安装。关闭「拉取镜像」，使用刚准备好的本地镜像。如果面板配置了应用镜像前缀，请在安装前关闭该前缀。
2. 管理与客户端端口默认 `18080`，网页客户端端口默认 `18081`。安装表单里的「监听地址」控制两个端口的绑定。通过局域网直连时填写服务器的局域网 IP。使用 1Panel 反向代理时可保留 `127.0.0.1`。
3. 启动后，在 1Panel 的 **Host 容器**终端运行 `cat /data/setup-key`，打开管理地址的 `/admin`，用一次性密钥设置管理员密码，再配置模型服务并设置默认模型。
4. 用浏览器打开网页端口的 `/web/`。如果构建时跳过了网页界面，可以用同版本的上游工具生成界面包，并在管理页「网页版」上传。登录网页或连接其他客户端时，使用管理页生成的配对码。 [网页版构建说明](https://github.com/hongfaqiu/rokbot/blob/v2026.12.06/web/README.md)

使用 HTTPS 反代时，管理与客户端域名指向 Host 容器的 `8000`，网页域名指向同一容器的 `8001`。在安装表单中填入两个不同的实际访问地址，例如 `https://bot.example.com` 和 `https://chat.example.com`。填写网页访问地址时去掉 `/web/`。

## 数据与升级

Host 的配置、对话及密钥保存在 `host-data` 命名卷。桌面数据保存在 `box-home` 和 `box-workspace`。升级前备份这三个卷及应用安装目录，再用目标版本包里的脚本准备镜像，然后在 1Panel 更新现有实例。

本应用包的 Compose 根据上游镜像模式调整了端口、镜像和 1Panel 元数据，图标来自 RokBot。应用库保留部署文件和许可声明。构建产物用于自己的部署。 [非商业许可证](LICENSE) · [上游声明](NOTICE)
