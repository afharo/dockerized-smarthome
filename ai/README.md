# AI server

The AI server runs a local LLM for background work: Home Assistant's AI tasks, and text jobs that can wait. It's a small machine (4 cores, 12 GB of fast memory, no graphics card), so answers are slow: a few words per second, after reading the prompt, which takes longer. It's not meant for chatting or voice.

Its own [doco-cd](https://doco.cd) polls this repo with `target: ai`, so it deploys each folder here as a Compose project ([`.doco-cd.ai.yml`](../.doco-cd.ai.yml)), and never the homeserver's `services/`. The [same rules](../services/README.md#rules) apply.

## Services

| Name | Description | URL |
|------|-------------|-----|
| doco-cd | Deploys everything in this folder, including itself. | <https://doco.cd> |
| Ollama | Runs the models, with an API in port 11434 for the local network (it has no login). One model is loaded at a time, and requests wait in a queue. | <https://ollama.com> |
| SearXNG | Searches the web from this server, asking Google, Bing, DuckDuckGo and others. No account or API key. | <https://docs.searxng.org> |
| mcp-searxng | Gives the models two tools, web search and page reading, as an MCP server in port 3000 for the local network (it has no login). It can't read pages on private addresses, so a page can't send the model to the router or Home Assistant. | <https://github.com/ihor-sokoliuk/mcp-searxng> |

## Models

The models aren't in git: download them once, and they stay in `<DATA_DIR>/ollama/data`.

```bash
docker exec ollama ollama pull qwen3.5:4b   # Home Assistant and most jobs
docker exec ollama ollama pull qwen3.5:9b   # Slower, better answers
docker exec ollama ollama run qwen3.5:4b --verbose "Hello"   # Prints the speed
```

In Home Assistant, add the Ollama integration with this server's address (`http://<ip>:11434`) and turn thinking off: it's much faster without it.

## Web search

Search results and pages are added to the prompt: a search adds under a minute, and each page 2–3 minutes. Results are cut to 5 short snippets, and pages to 12,000 characters, menus included.

In Home Assistant:

1. Add the **Model Context Protocol** integration, with `http://<ip>:3000/mcp`.
2. In the Ollama integration, add a conversation agent for web work, and under **Control Home Assistant** select only the MCP server, not **Assist**. Web pages can contain instructions written for the model, so the agent that reads them shouldn't be able to control the house.
3. Use that agent from automations with `conversation.process`.

Other MCP clients can use the same URL.

## Installation

1. On the server, create `<DATA_DIR>/doco-cd/host.env`, with `DATA_DIR` being an absolute path:

   ```bash
   DATA_DIR=/absolute/path/to/data-dir
   SEARXNG_SECRET=<random string: openssl rand -hex 32>
   SEARXNG_CONTACT_URL=mailto:<you@example.com>   # Optional: Wikipedia and Wikidata need a contact, sent to them with each search
   ```

2. Copy [`bootstrap.sh`](../services/doco-cd/bootstrap.sh) and this folder's [`compose.yml`](./doco-cd/compose.yml) to the same folder on the server, and run:

   ```bash
   sudo sh bootstrap.sh /absolute/path/to/data-dir ai
   ```

It deploys everything in this folder and exits, leaving doco-cd running.
