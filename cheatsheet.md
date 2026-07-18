# Daily-loop cheatsheet

## Session scaffold

```bash
tmux new -s ops          # persistent session
# %  split vertical · "  split horizontal · d  detach · tmux attach -t ops
```

Pane layout that works: left = shell, top-right = `btop`, bottom-right = Oterm.

## Local AI from the terminal

```bash
oterm                            # full TUI over Ollama
ollama run qwen-coder            # zero-UI, single prompt loop
elia                             # multi-model chat, sessions in SQLite
```

One-shot generation into a pipeline:

```bash
ollama run qwen-coder "bash one-liner: find files >500MB under /var" | tee /tmp/suggestion.sh
```

Review before running anything generated. Always.

## Triage order

```bash
./scripts/sysinfo.sh       # host first
./scripts/net-triage.sh    # then the path out
```

## Resource discipline

```bash
ollama ps                  # what's holding RAM
ollama stop <model>        # release it
```
