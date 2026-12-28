# Services

[doco-cd](https://doco.cd) runs on the server, checks `main` every 5 minutes and deploys each folder here as a Compose project. Merging a PR is all it takes to update, add or remove a service.

## Services

| Name | Description | URL |
|------|-------------|-----|
| AdGuard Home | Blocks ads and trackers for the whole network, as its DNS server: the router hands out this server's IP as DNS. Needs `SERVER_IP` in `host.env`: the server's LAN IP, because the server's own DNS cache already uses port 53 on localhost. UI in port 3000. | <https://github.com/AdguardTeam/AdGuardHome> |
| Backrest | Backs up the data of all the other services (see [Backups](#backups)). | <https://github.com/garethgeorge/backrest> |
| Cloudflare Tunnel | Remote access to Home Assistant. Needs `TUNNEL_TOKEN` in `host.env`, from the tunnel's page in Cloudflare's dashboard. Home Assistant rejects requests from a proxy it doesn't trust, so its HTTP settings (in the UI) need X-Forwarded-For turned on and this server's IP as a trusted proxy, written with its mask (`<ip>/32`): without it, the setting isn't saved. | <https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/> |
| doco-cd | Deploys everything in this folder, including itself. | <https://doco.cd> |
| Homebridge | I maintain [a Homebridge plugin](https://github.com/homebridge-xiaomi-roborock-vacuum/homebridge-xiaomi-roborock-vacuum). Even though I don't really need Homebridge anymore, running it myself lets me experience the plugin first-hand, and hopefully spot bugs before other users do. UI in port 8581. | <https://homebridge.io> |
| icloudpd | Keeps a local copy of our iCloud photos. If a session expires, its UI in port 9091 asks for the password and the 2FA code. | <https://github.com/icloud-photos-downloader/icloud_photos_downloader> |
| Mosquitto | MQTT broker for Zigbee2MQTT and Home Assistant. Anonymous, as before, so clients connect without a login. Port 1883. | <https://mosquitto.org> |
| Piper | Text-to-speech for Home Assistant's voice assistant. | <https://github.com/rhasspy/wyoming-piper> |
| WireGuard | VPN, to reach the home network from anywhere. Needs `WIREGUARD_SERVERURL` in `host.env` (the DuckDNS domain), and the router forwarding 51820/udp to this server. The peer configs (and their QR codes, in the log) are in its data folder. | <https://www.wireguard.com> |
| Whisper | Speech-to-text for Home Assistant's voice assistant. | <https://github.com/rhasspy/wyoming-faster-whisper> |
| Zigbee2MQTT | Connects the Zigbee devices to Home Assistant through Mosquitto. Needs `ZIGBEE_ADAPTER` in `host.env`: the dongle's path in `/dev/serial/by-id/`. For a new install, start from [`configuration.base.yaml`](./zigbee2mqtt/configuration.base.yaml). UI in port 8080. | <https://www.zigbee2mqtt.io> |

**Not in this folder:** Home Assistant runs on the same server as Home Assistant OS in a virtual machine, with the Matter Server and ESPHome as its apps. Its HTTP settings trust this server as a proxy for Cloudflare Tunnel. DuckDNS is updated by the server itself.

## Rules

- **One folder per service**, with a `compose.yml` inside. Deleting or renaming a folder removes its containers, but not its files in `DATA_DIR`.
- **Never use relative paths for data** (`./data`): every commit is deployed from a new copy of the repo, so the service would start empty. Use `${DATA_DIR:?}/<service>`. The `:?` makes the deployment fail if the variable is missing.
- **Paths and secrets stay out of the repo**: add them to `host.env` on the server and refer to them as `${NAME:?}`. Wrap values that contain `$` in single quotes.

## Installation

1. On the server, create `<DATA_DIR>/doco-cd/host.env`, with `DATA_DIR` being an absolute path on the SSD:

   ```bash
   DATA_DIR=/absolute/path/to/data-dir
   ```

   Back this file up: it's not in git.

2. Let Docker publish AdGuard's ports before the server gets its IP at boot. Otherwise, AdGuard can end up running without a network until its container is recreated ([moby/moby#53928](https://github.com/moby/moby/issues/53928)). The IP must be a fixed one: if it changes, Docker keeps listening on the old one without failing.

   ```bash
   echo 'net.ipv4.ip_nonlocal_bind=1' | sudo tee /etc/sysctl.d/99-docker-bind.conf
   sudo sysctl -p /etc/sysctl.d/99-docker-bind.conf
   ```

3. Copy [`bootstrap.sh`](./doco-cd/bootstrap.sh) and [`compose.yml`](./doco-cd/compose.yml) to the same folder on the server, and run:

   ```bash
   sudo sh bootstrap.sh /absolute/path/to/data-dir
   ```

It deploys everything in this folder and exits, leaving doco-cd running. If doco-cd ever breaks beyond repair, remove its container and run the script again: the other services keep running.

## Backups

[Backrest](https://github.com/garethgeorge/backrest) backs up everything in `DATA_DIR` to `BACKUPS_DIR`, a folder outside the SSD that's then mirrored to the cloud. Both paths are set in `host.env`. Its settings live in its own UI (`http://server:9898`), so to set it up from scratch:

1. Create the admin user. Until then, anyone in the network can use the UI.
2. Add a repository in `/backups/<name>`, with a generated password. **Keep the password somewhere else too**: without it, the backups can't be opened.
3. Add a daily plan for `/userdata`, excluding what the services download again by themselves:

   ```
   node_modules
   /userdata/whisper/data
   /userdata/backrest/cache
   /userdata/backrest/restore
   ```

Live data is mounted as read-only. To restore something, send it to a new folder in `/restore` (for example, `/restore/homebridge`; Backrest refuses folders that already exist). Then stop the service, and copy the files from `<DATA_DIR>/backrest/restore` to their place.
