# Dockerized Smarthome

This repo is essentially listing all the services I run in my smart home, a small note of why/what I use them for, and some installation notes in case any further step is needed.

I'm migrating these services from an old server to a new homeserver, one at a time. On the new one, they run in two places: Docker services deployed by doco-cd, and a Home Assistant OS virtual machine. The rest still runs on the old server.

## New homeserver

### Docker services

Each folder in [`services/`](./services/README.md) is a Compose project, and [doco-cd](https://doco.cd) deploys them when a PR is merged to `main`: updating, adding or removing a service is just a PR. [Its README](./services/README.md) lists the services and explains how to set up the server from scratch.

### Home Assistant OS

Home Assistant runs as Home Assistant OS in a virtual machine on the same server, so there's no container for it in this repo. It reaches the Docker services over the network (MQTT, Whisper, Piper), and Cloudflare Tunnel gives remote access to it.

#### Home Assistant

**URL:** <https://www.home-assistant.io/>

**Why:** Home Assistant is the most powerful platform for managing your smart home. Such power comes at the cost of a steep learning curve, but it's worth it, and you can go at your own pace. It's very addicting, and it'll organically grow on you. Trying this service out was the best thing I could have done for my smart home.

#### Matter Server

**URL:** <https://github.com/matter-js/matterjs-server>

**Why:** Needed by Home Assistant to support Matter devices ([docs](https://www.home-assistant.io/integrations/matter)).

It runs as an app inside Home Assistant OS.

#### ESPHome

**URL:** <https://esphome.io>

**Why:** To build and update the firmware of my ESP32 devices, like the Bluetooth proxy that gives Home Assistant Bluetooth.

It runs as an app inside Home Assistant OS.

### Dynamic DNS: DuckDNS

**URL:** <https://www.duckdns.org>

**Why:** We need a service that allows us to have a domain that points to our public IP. Typically, the public IP in our router is not static and rotates from time to time. This service would make sure we can point to a static DNS that translates to the current public IP.

The new homeserver keeps it updated natively, so there's no container for it in this repo.

## Old server

These services are still in the [docker-compose](./docker-compose.yml), and run on the old server until they move. When a service is removed from the docker-compose, [`update.sh`](./update.sh) removes its container from the old server.

### Hotspot

I'm using a hotspot service so my RPi can expose a Wi-Fi AP that I can connect to when I need to take it to a place with no internet.

I'm leveraging the `profiles` feature of docker-compose to avoid running this image all the time. To enable it, I need to run either:

```bash
docker-compose up hotspot -d
```

or

```bash
docker-compose --profile no-network up -d
```
