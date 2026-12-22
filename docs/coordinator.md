# Coordinator daemon: how to run it

`scripts/coordinator.sh` watches approved plans in `docs/plans/`, spawns foreman pairs up to
`POOL_CAP` (default 2), tracks their logs, and warns on stale runs. Three ways to run it,
in increasing order of commitment:

## 1. Foreground (default, recommended while learning)

```sh
bash scripts/coordinator.sh            # daemon loop in this terminal
bash scripts/coordinator.sh status     # from a second terminal: running/done/blocked table
bash scripts/coordinator.sh tail <plan># watch one foreman's log
bash scripts/coordinator.sh stop       # stop tracked foremen
```

Closing the terminal stops the daemon (already-running foremen keep their logs; the next
start re-derives state from plan files). State lives in
`~/.local/state/potatoes-pool/` (`POOL_STATE_DIR` to override).

## 2. A persistent pane (survives closing the window)

Either a tmux session, or a dedicated herdr pane (the same pattern as the advisor/reviewer
tabs — herdr keeps it alive when its window closes):

```sh
tmux new-session -d -s pool 'bash scripts/coordinator.sh'
tmux attach -t pool        # watch live; detach with Ctrl-B d, daemon keeps running
# herdr: open a pane/tab for the pool and run the same command in it
bash scripts/coordinator.sh status   # from anywhere: running/done/blocked table
```

No pane tool handy? Detached background works too — `status`/`tail` read the same state:

```sh
nohup bash scripts/coordinator.sh > ~/.local/state/potatoes-pool/daemon.log 2>&1 &
bash scripts/coordinator.sh stop     # stop tracked foremen when done
```

Any of these is the right step once the first live runs look boring: same visibility, no
babysitting a terminal tab. The coordinator seat itself has no model — the daemon is bash;
when a human/thin main fills the seat, pin nothing extra (see `models.md`).

## 3. systemd user service (boots on its own) — only if wanted

A user unit is ~15 lines (`ExecStart=%h/.../scripts/coordinator.sh`,
`Restart=on-failure`, `Environment=PATH=...` so `pi` resolves). The tradeoffs: it spawns
model calls without anyone present (cost + unattended-run risk), and debugging moves to
`journalctl --user -u potatoes-coordinator`. Nothing in the workflow needs boot
persistence; add it only if delayed starts actually hurt.

## Safety knobs

| Env | Default | Meaning |
|---|---|---|
| `POOL_CAP` | 2 | Max simultaneous foreman pairs per repo |
| `POOL_INTERVAL` | 30 | Watch-loop seconds |
| `POOL_STALE_MINUTES` | 30 | Warn when a foreman log is untouched this long |
| `POOL_RUNNER` | `pi -p` | Headless runner command (word list) |
| `POOL_STATE_DIR` | `~/.local/state/potatoes-pool` | Pids, logs, done-history |

Merges stay human regardless of how the daemon runs.
