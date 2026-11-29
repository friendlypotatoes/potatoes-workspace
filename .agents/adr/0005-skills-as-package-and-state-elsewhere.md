# Skills as a package, state elsewhere

Date: 2026-11-29. Status: proposed (the reason is for the repo owner to write).

## Context

The library was consumed by absolute symlinks from `~/.pi/agent/skills/`, which pinned the repo to one
machine and coupled a general skill library to a specific harness. The owner also wants the repo to stay
brand-free, and progress state lives in a separate private repo (`~/.agent` → `friendlypotatoes/agent-states`)
that only gets written when someone remembers.

## Decision

Skills are installed as a Pi package (`pi install git:github.com/friendlypotatoes/potatoes-workspace`),
not symlinked or copied into the harness, because the package install discovers `skills/` conventionally
and pins nothing to a machine.

This repository holds general skills only, and `check-skills.sh` enforces it with a brand guard that fails
on any company or product name under `skills/`, because an intention does not survive contact with a
contributor.

Progress state lives in the separate private repo `agent-states`, cloned at `~/.agent` on every machine,
because "where I am" changes daily and does not belong in a shareable library.

The split is by lifespan: a decision that outlives today goes here as an ADR, "where I am" goes to
`agent-states`, because the two change at different rates and only one of them is safe to publish.

## Consequence

Installing the library needs no manifest and no per-machine setup, a brand name fails the check instead
of shipping, and the handoff skill commits state to the private repo. The cost is that a reader must look
in two places: this repo for why, `agent-states` for where.
