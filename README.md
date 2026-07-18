# TUI System Management

Terminal-first workflow for system administration and local AI on resource-constrained hardware. The principle: every GUI you don't run is RAM returned to the workload.

## Rationale

An Electron front-end idles in the hundreds of MB; a TUI client idles in the tens. When the same machine also runs local LLMs (see [local-llm-orchestration](https://github.com/marcgendron80/local-llm-orchestration)), that difference is a model quantization tier. Terminal tools also survive SSH, work identically over remote sessions, and script cleanly.

## Toolbox

| Tool | Type | Role |
|---|---|---|
| [Elia](https://github.com/darrenburns/elia) | TUI | LLM chat client, keyboard-driven, SQLite-backed sessions |
| [Oterm](https://github.com/ggozad/oterm) | TUI | Ollama-native terminal client |
| `tmux` | TUI | Session persistence, split workflows |
| `btop` | TUI | Live resource triage |
| `scripts/` (this repo) | CLI | One-shot system + network snapshots |

## Repo layout

```
configs/       Sample client configs pointing at a local Ollama runtime
scripts/       sysinfo.sh — one-screen host triage
               net-triage.sh — connectivity fault isolation (L3 → DNS → HTTPS)
cheatsheet.md  Working recipes for the daily loop
```

## Scripts

```bash
./scripts/sysinfo.sh      # host: CPU, memory, disk, top consumers — one screen
./scripts/net-triage.sh   # network: gateway → DNS → external, in order
```

`net-triage.sh` follows the fault-isolation order a network tech actually uses: local interface, default gateway, DNS resolution, then external reachability. Each layer prints PASS/FAIL so the failing hop is obvious.

## Configs

`configs/elia-config.toml` targets `http://localhost:11434/v1` (Ollama's OpenAI-compatible endpoint). Config schemas move between releases — treat the sample as a template and check it against the version you install.

## License

MIT
