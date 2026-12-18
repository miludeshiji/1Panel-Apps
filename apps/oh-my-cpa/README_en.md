# Oh My CPA

Oh My CPA is a web console for managing CLIProxyAPI providers, OAuth accounts, client keys, and routing, with request usage and cost analytics. The **0.4.19.2** 1Panel package uses the official `latest` images for Oh My CPA and CLIProxyAPI on amd64 and arm64.

## Installation

1. Refresh the 1Panel local app list and install **Oh My CPA**. The default console port is `8080` and the gateway port is `8317`.
2. Generate the CPA Management Key with the command below. Leave the Encryption Key blank on a new installation to generate it automatically. Use the original key when reusing an existing database.

   ```bash
   openssl rand -hex 24
   ```

3. Open the console and sign in with the CPA management key. To connect directly to the server IP, enable external access for the console port in the 1Panel advanced installation settings. If you use a reverse proxy, set the Console Public URL to the full URL used in the browser, such as `https://cpa.example.com`.
4. Add a provider or OAuth account in the console and create a client API key. The gateway port is published on the Docker host's loopback address. OpenAI-compatible clients on that host can use `http://127.0.0.1:8317/v1`. For remote clients, configure client keys before publishing the required model API paths through an HTTPS reverse proxy.

## Upgrade an older 1Panel package

**If you use 0.4.19 or 0.4.19.1 and store plugin data inside the container, migrate it before clicking Upgrade.** 1Panel removes the old container before running the upgrade script. Skip the copy for a fresh install, if there is no plugin data, or if `/CLIProxyAPI/data` is already mounted from `./data/cpa/data`.

As root, change to the current app installation directory and back up that directory and the console's named volume. The following commands stop CPA and copy its entire data directory. If the destination already exists, the commands exit early so you can check the mount and directory contents.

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

For CPA Credit Manager, verify that `data/cpa/data/credit-manager/` contains both `credit-manager.db` and `key-peppers`, then make a separate secure backup. If the copy fails, run `docker compose start cpa` to restore service and resolve the issue before retrying. After a successful copy, leave CPA stopped to avoid missing subsequent writes.

If you previously edited the old installation's `.env` by hand, copy the active `OMCPA_MASTER_KEY=...` setting to `data/omc-master-key.env` and set its permissions to `600` before upgrading. This preserves the key when 1Panel regenerates `.env`.

Upgrade to **0.4.19.2** in the 1Panel local app store. The upgrade reuses the supplied console encryption key or copies the automatically generated key from the existing named volume.

## Update from the console

After installing or upgrading the package, run the official updater installer once on the Docker host.

```bash
docker run --rm --pull always -u 0 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  wiziscool/oh-my-cpa:latest updater install
```

Open **System Information** in Oh My CPA and click **Update now** when a new version is available. The updater pulls the new image and recreates the corresponding container. On hosts with multiple installations, use `--container` and `--cpa-container` to identify the intended containers. If the updater becomes unreachable after rebuilding the console in 1Panel, rerun the installer to reconnect it. [Upstream upgrade guide](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/install/upgrade.md)

## Data and backups

- Gateway configuration, OAuth credentials, and logs are stored in `data/cpa/` inside the app installation directory. Plugin binaries live in `data/cpa/plugins/`. The container's `/CLIProxyAPI/data` maps to `data/cpa/data/` on the host.
- To back up [CPA Credit Manager](https://github.com/yuluo688/credit-manager), stop CPA and save the entire `data/cpa/data/credit-manager/` directory. Losing `key-peppers` invalidates existing plugin keys.
- The console's SQLite database is stored in the project's `oh-my-cpa-data` named volume.
- The new package stores generated or migrated keys in `data/omc-master-key.env`. A manually entered key comes from the installation directory's `.env`.
- Back up the installation directory, including the key configuration, and the console's named volume before upgrading. Reuse the original encryption key when upgrading or restoring data.

## Encryption key error

If startup logs report `master key must be at least 32 bytes or a 64-character hex key` on a first installation, run `openssl rand -hex 32` and set `OMCPA_MASTER_KEY` to the resulting 64 hex characters in the installation directory's `.env`. Reuse the original key if the instance has run successfully before. Recreate the console container from that directory.

```bash
docker compose up -d --no-deps --force-recreate oh-my-cpa
```

## Official documentation

- [Oh My CPA quickstart](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/quickstart.md)
- [Standalone deployment for an existing CLIProxyAPI instance](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/install/standalone.md)
