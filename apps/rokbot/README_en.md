# RokBot

RokBot is a self-hosted AI assistant. The Host manages bots, conversations, and models, while `box` provides a Linux execution desktop. This package targets upstream [v2026.12.06](https://github.com/hongfaqiu/rokbot/releases/tag/v2026.12.06) on Linux amd64 and arm64.

## Prepare the images

The 1Panel node needs Git, Python 3.9+, Docker Engine 26.0+, and Compose 2.26+. Upstream recommends 4 cores, 8 GB of memory, and 40 GB of free disk space. The minimum is 2 cores, 4 GB of memory, and 20 GB of free disk space.

On ARM64, the Host runs natively and `box` runs as amd64 through QEMU/binfmt. Enable x86-64 emulation on the Docker host first. Image preparation and installation both check that emulation works. Upstream marks this single-node mode as experimental. [Upstream ARM deployment guide](https://github.com/hongfaqiu/rokbot/blob/v2026.12.06/docs/deployment.md)

From the local app package's `2026.12.06` directory, prepare the images on the same Docker daemon that 1Panel uses. The script uses the pinned upstream tools to download and verify the required inputs and prepare `rokbot-host:2026.12.06` and `rokbot-box-input:7891cb0`.

```bash
bash scripts/prepare-images.sh
```

To include the Web client in the local Host image on the first build, install Node.js 22.12+ and either 7-Zip or bsdtar, then run the following command.

```bash
bash scripts/prepare-images.sh --with-web
```

## Install in 1Panel

1. Refresh the local app list and install **RokBot**. Turn off **Pull Image** to use the local images. If the panel has an app image prefix configured, turn it off before installing.
2. The Host and Web client default to ports `18080` and `18081`. The **Listen Address** field controls both port bindings. Enter the server's LAN IP for direct access or keep `127.0.0.1` with a 1Panel reverse proxy.
3. Once the app starts, run `cat /data/setup-key` in the **Host container** terminal. Open `/admin` on the Host URL and use the one-time key to set an administrator password. Add a model provider and select a default model.
4. Open `/web/` on the Web client port. If you skipped the Web client during the build, use the matching upstream tools to generate the bundle and upload it under **Web Client** in the admin UI. Generate a pairing code in the admin UI to sign in on the Web or connect other clients. [Web client build guide](https://github.com/hongfaqiu/rokbot/blob/v2026.12.06/web/README.md)

For HTTPS reverse proxies, point the Host origin to container port `8000` and the Web origin to container port `8001` on the same Host container. Enter the distinct browser-facing origins in the installation form, for example `https://bot.example.com` and `https://chat.example.com`. Enter the Web origin without the `/web/` path.

## Data and upgrades

The `host-data` named volume stores Host settings, conversations, and credentials. The `box-home` and `box-workspace` volumes store desktop data. Before upgrading, back up all three volumes and the app installation directory, prepare the images with the target package's script, then upgrade the existing instance in 1Panel.

The Compose file adapts upstream image mode for 1Panel ports, local images, and app metadata. The icon comes from RokBot. This catalog package contains its deployment files and license notices. Build the images and Web bundle for your own deployment. [Noncommercial license](LICENSE) · [Upstream notices](NOTICE)
