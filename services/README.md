# Services

[doco-cd](https://doco.cd) runs on the server, checks `main` every 5 minutes and deploys each folder here as a Compose project. Merging a PR is all it takes to update, add or remove a service.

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

2. Copy [`bootstrap.sh`](./doco-cd/bootstrap.sh) and [`compose.yml`](./doco-cd/compose.yml) to the same folder on the server, and run:

   ```bash
   sudo sh bootstrap.sh /absolute/path/to/data-dir
   ```

It deploys everything in this folder and exits, leaving doco-cd running. If doco-cd ever breaks beyond repair, remove its container and run the script again: the other services keep running.
