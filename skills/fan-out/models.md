# opencode-go models, ranked by cost to performance

Prices read from the local pi registry on **28 Nov 2026**; performance from the Artificial Analysis pages on the same
day. Both move. Re-read before trusting a number — the recipe is at the bottom.

Two sources, joined by model slug:

| Source | What it gives | Where |
|---|---|---|
| pi's provider registry | price in/out/cache, context, the exact `model:` string | `~/.pi/agent/install/releases/*/node_modules/@earendil-works/pi-ai/dist/providers/data/opencode-go.json` |
| Artificial Analysis | an intelligence index (IQ, 0-100) and a coding index (0-1), both model-agnostic | `https://artificialanalysis.ai/models`, and any model page for the wider compare table |

**Blended $** is `(3 x input + output) / 4`, the same 3:1 input:output ratio Artificial Analysis uses, so the two
columns are comparable. **IQ per $** is IQ divided by blended $: it answers "who gives the most thinking for a dollar",
not "who is best".

## The table, best value first

| Model (`model:` string) | In $ | Out $ | Blended $ | AA IQ | IQ per $ | Coding | Coding per $ | Context |
|---|---|---|---|---|---|---|---|---|
| `claude-haiku-5-5` | 0.10 | 0.50 | 0.200 | 36.5 | 183 | 0.418 | 2.09 | 1000k |
| `mimo-v2.6-flash` | 0.14 | 0.28 | 0.175 | 26.8 | 153 | 0.421 | 2.40 | 1048k |
| `gpt-6-luna` | 0.10 | 0.50 | 0.200 | 27.9 | 139 | 0.419 | 2.10 | 1050k |
| `deepseek-v4.1-flash` | 0.15 | 0.60 | 0.263 | 32.4 | 123 | 0.437 | 1.66 | 1000k |
| `glm-5.3-flash` | 0.15 | 0.50 | 0.237 | 27.7 | 117 | 0.410 | 1.73 | 1000k |
| `minimax-m3.1-flash` | 0.15 | 0.60 | 0.263 | 29.1 | 111 | 0.386 | 1.47 | 1000k |
| `mimo-v2.6-pro` | 0.43 | 0.87 | 0.544 | 29.9 | 55 | 0.454 | 0.84 | 1048k |
| `minimax-m3` | 0.30 | 1.20 | 0.525 | 19.0 | 36 | 0.230 | 0.44 | 1000k |
| `deepseek-v4-pro` | 0.66 | 1.98 | 0.990 | 23.1 | 23 | 0.388 | 0.39 | 1000k |
| `qwen4-max` | 1.50 | 4.50 | 2.250 | 42.8 | 19 | — | — | 1000k |
| `glm-5.3` | 1.40 | 4.40 | 2.150 | 31.6 | 15 | 0.401 | 0.19 | 1000k |
| `grok-4.7` | 2.00 | 6.00 | 3.000 | 35.4 | 12 | 0.338 | 0.11 | 500k |
| `kimi-k3.1-pro` | 2.00 | 10.00 | 4.000 | 46.6 | 12 | 0.471 | 0.12 | 1048k |

Cache read prices, which decide the cost of a long reviewer session: `mimo-v2.6-flash` 0.0028, `deepseek-v4.1-flash`
0.003, `mimo-v2.6-pro` 0.0036, `claude-haiku-5-5` and `gpt-6-luna` 0.01, `minimax-m3.1-flash` 0.015, `glm-5.3-flash`
0.03, `kimi-k3.1-pro` 0.2.

These are model-card figures and understate the real bill. Measured on one 2,140-request main session: 396.6M cache
reads cost $4.54, i.e. about **0.0115/M for `deepseek-v4.1-flash` — 3.8x the 0.003 above**. So the lever is context
size, not the per-token price: a session carried at 200k pays twice a session carried at 100k, on every turn.

## No intelligence index published

Priced models with no Artificial Analysis entry on 28 Nov 2026 — real, listed, unbounded: `muse-spark-1.2-contributor`
and `1.3` (0.10/0.20), `qwen3.8-flash` (0.15/0.47), `hy3` (0.14/0.58), `gpt-5.6-luna` (0.20/1.20), `longcat-2.5`
(0.30/1.20), `qwen3.7-plus` (0.40/1.60), `hy4` and `hy4-preview` (0.83/2.50), `step-5-preview` (1.00/2.70),
`kimi-k2.7-code` (0.95/4.00), `qwen3.8-max` (2.00/6.00), `gemini-4-argon` (2.00/10.00), `kimi-k3` (3.00/15.00).

They are candidates, not picks: no third-party measure, so the only evidence is what a wave of them actually returns.

## The workers' pool: free models

| Model (`model:` string) | Price | Context | Benchmark |
|---|---|---|---|
| `hy4-flash-free` | 0 | 1048k | none published |
| `mimo-v2.6-flash-free` | 0 | 1048k | none published |
| `deepseek-v4.1-flash-free` | 0 | 1048k | none published |
| `beam-free` | 0 | 1048k | none published |
| `iceman-contributor-free` | 0 | 262k | none published |

Providers: the three `-free` ids above belong to `opencode`; `beam-free` and
`iceman-contributor-free` belong to `opencode-go`. The paid `hy4-flash` is `opencode-go`.

Free means a shared pool: a `429` is load, not a verdict. Retry the same unit on a different free model before
escalating, and never read a free model's silence as a pass.

## How to use this table

It is reference, not a roster. No role has a fixed model: the model running the skill decides, the user overrides,
and the plan table records what was chosen. Use this table for two things — answering "which model should I use", and
checking that the relations in step 0 of `SKILL.md` still hold at today's prices.

Price a role by its shape rather than by the leaderboard:

| Role | Its shape | Consequence |
|---|---|---|
| advisor | one call, large input, small output | Its price is paid once, so a top-tier model costs less here than it feels. ~30k in + 2k out on the most expensive line here is under $1 |
| reviewer | many turns, large cache, every diff re-read | Cache-read price decides more than input price: the flash lines sit at 0.003-0.015, the top tier at 0.2. That is a 60x on the same session length |
| worker | many small jobs, output discarded unless the check passes | Cost per job matters, not quality per token: the reviewer re-runs everything. A free tier turns this role into $0 and the check stays the only gate |
| escalation | one call, after two failures | None. A failed round goes back to the workers with the failing gate line, max 2 rounds, then the unit goes to the human. There is no stronger-model rung |

What the table shows about the whole catalogue, as of the read date: the value curve flattens hard above about $0.26
blended. `claude-haiku-5-5`, `mimo-v2.6-flash`, `gpt-6-luna` and `deepseek-v4.1-flash` all sit between 26 and 36 IQ
for $0.17 to $0.26, and everything stronger costs 8 to 20 times more for 4 to 30 more points. A wave buys its
judgement once and its labour many times, so put the expensive model where the calls are few.

If `AGENTS.md` names a model for a role (the implementor line, the reviewer tabs), `AGENTS.md` wins. This file is
reference only.

## Re-read the numbers

```sh
# prices, straight from the registry pi bills against
python3 - <<'PY'
import json, glob
p = glob.glob('/home/*/.pi/agent/install/releases/*/node_modules/@earendil-works/pi-ai/dist/providers/data/opencode-go.json')[0]
for api, models in json.load(open(p)).items():
    for m in models.values():
        c = m['cost']; b = (3*c['input'] + c['output']) / 4
        print(f"{m['id']:30} {c['input']:6} {c['output']:6} {b:8.3f} {m['contextWindow']}")
PY
```

For the intelligence and coding indexes, fetch `https://artificialanalysis.ai/models` and any one model page, then
read the Next.js payload: the records start at `{"id":"<uuid>","slug":"<slug>","name":...` and carry
`intelligenceIndex`, `frontierCode`, `price1mInputTokens` and `price1mOutputTokens`. Match on the slug with the date
suffix stripped (`deepseek-v4-1-flash-1017` is `deepseek-v4.1-flash` here).
