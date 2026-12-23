# LLM server

The old server now runs a local LLM for background work: Home Assistant's AI tasks, and text jobs that can wait. It's a small machine (4 cores, 12 GB of fast memory, no graphics card), so answers are slow: a few words per second, after reading the prompt, which takes longer. It's not meant for chatting or voice.

Its own [doco-cd](https://doco.cd) polls this repo with `target: llm`, so it deploys each folder here as a Compose project ([`.doco-cd.llm.yml`](../.doco-cd.llm.yml)), and never the homeserver's `services/`. The [same rules](../services/README.md#rules) apply.

## Services

| Name | Description | URL |
|------|-------------|-----|
| doco-cd | Deploys everything in this folder, including itself. | <https://doco.cd> |
| Ollama | Runs the models, with an API in port 11434 for the local network (it has no login). One model is loaded at a time, and requests wait in a queue. | <https://ollama.com> |

## Models

The models aren't in git: download them once, and they stay in `<DATA_DIR>/ollama/data`.

```bash
docker exec ollama ollama pull qwen3.5:4b   # Home Assistant and most jobs
docker exec ollama ollama pull qwen3.5:9b   # Slower, better answers
docker exec ollama ollama run qwen3.5:4b --verbose "Hello"   # Prints the speed
```

In Home Assistant, add the Ollama integration with this server's address (`http://<ip>:11434`) and turn thinking off: it's much faster without it.

## Installation

1. On the server, create `<DATA_DIR>/doco-cd/host.env`, with `DATA_DIR` being an absolute path:

   ```bash
   DATA_DIR=/absolute/path/to/data-dir
   ```

2. Copy [`bootstrap.sh`](../services/doco-cd/bootstrap.sh) and this folder's [`compose.yml`](./doco-cd/compose.yml) to the same folder on the server, and run:

   ```bash
   sudo sh bootstrap.sh /absolute/path/to/data-dir llm
   ```

It deploys everything in this folder and exits, leaving doco-cd running.
