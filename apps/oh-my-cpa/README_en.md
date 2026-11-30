# Oh My CPA

Oh My CPA is a web console for managing CLIProxyAPI providers, OAuth accounts, client keys, and routing, with request usage and cost analytics. This app installs Oh My CPA **0.4.19** with its own CLIProxyAPI **8.1.8** gateway on amd64 and arm64.

## Installation

1. Refresh the 1Panel local app list and install **Oh My CPA**. The default console port is `8080` and the gateway port is `8317`.
2. Generate the CPA Management Key with the command below. Leave the Encryption Key blank on a new installation to generate it automatically. Use the original key when reusing an existing database.

   ```bash
   openssl rand -hex 24
   ```

3. Open the console and sign in with the CPA management key. To connect directly to the server IP, enable external access for the console port in the 1Panel advanced installation settings. If you use a reverse proxy, set the Console Public URL to the full URL used in the browser, such as `https://cpa.example.com`.
4. Add a provider or OAuth account in the console and create a client API key. The gateway port is published on the Docker host's loopback address. OpenAI-compatible clients on that host can use `http://127.0.0.1:8317/v1`. For remote clients, configure client keys before publishing the required model API paths through an HTTPS reverse proxy.

## Data and upgrades

- Gateway configuration, OAuth credentials, logs, and plugins are stored in `data/cpa/` inside the app installation directory.
- The console's SQLite database and automatically generated `.master-key` are stored in the project's `oh-my-cpa-data` named volume.
- Back up both the installation directory (including `.env`) and the console's named volume before upgrading. Keep the original encryption key when upgrading or restoring data. Manage container versions in 1Panel.

## Encryption key error

If startup logs report `master key must be at least 32 bytes or a 64-character hex key` on a first installation, run `openssl rand -hex 32` and set `OMCPA_MASTER_KEY` to the resulting 64 hex characters in the installation directory's `.env` file. Recreate the console container from that directory.

```bash
docker compose up -d --no-deps --force-recreate oh-my-cpa
```

If the instance has run successfully before, restore its original encryption key.

## Official documentation

- [Oh My CPA quickstart](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/quickstart.md)
- [Standalone deployment for an existing CLIProxyAPI instance](https://github.com/WizisCool/oh-my-cpa/blob/v0.4.19/docs/install/standalone.md)
