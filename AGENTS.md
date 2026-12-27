# AGENTS.md — instructions for the AI agent setting up this VPS

You (opencode / claude-code / any coding agent) have been given this repository
to provision a fresh bug-bounty VPS. Follow these steps exactly.

> **Scope note:** This file is scoped to THIS directory. It is the project
> AGENTS.md for the clone you are running inside — it does **not** replace the
> operator's global `~/.config/opencode/AGENTS.md`. Nothing in setup writes an
> AGENTS.md anywhere else. Run from inside this cloned folder.

## Authorized use
Only set up and run these tools against targets the operator is explicitly
authorized to test (an active bug-bounty program's in-scope assets, or written
permission). This repo installs offensive tooling; do not point it at anything
out of scope.

## The one hard rule
**Install only the tools listed in `tools.yaml`, from the exact repositories
written there. Never substitute a similarly-named package, never improvise an
install, never `pip install` into system Python.** The scripts already encode
every correct repo and method — your job is to run them and verify, not to
re-derive installs.

## Steps
1. **Preconditions.** Confirm you are a normal, sudo-capable user on
   Ubuntu/Debian LTS, NOT root. If you are root, create/switch to a normal user.
2. **Run setup.** From the repo root:
   ```bash
   ./setup.sh
   ```
   It is idempotent — safe to re-run. It installs: system packages → Go + uv →
   directory structure → PATH → ProjectDiscovery suite (pdtm) → Go tools →
   Python tools → release/cloned tools → wordlists → (optional private tools) →
   permissions.
3. **If a module fails**, re-run just that module and read its output:
   ```bash
   ./setup.sh 50-go-tools      # prefix match on a module name
   ```
   Do not work around a failure by installing from a different source — fix the
   real cause (missing dep, network) and re-run.
4. **Load PATH:** `source /etc/profile.d/bbvps.sh` (or start a new shell).
5. **Verify:** `./doctor.sh` — it runs every tool's verify command from
   `tools.yaml` and prints a health table + writes `versions.lock`. Report the
   table. Re-run any MISSING tool's module.
6. **API keys (if the operator supplied them):**
   ```bash
   cp config/env.example ~/.bbvps.env   # operator fills in keys
   ./keys.sh                            # wires them into each tool's config
   ```
7. **Report what is left manual** — print the contents of `docs/MANUAL-STEPS.md`
   and tell the operator which items still need their action (keys they didn't
   provide, commercial tools, collaborator host, etc.).

## Directory contract (already created by setup)
- Tools & repos & wordlists: `/opt/tools/{bin,repos,wordlists}` — owned by the
  user, on PATH, default binary names (`nmap`, `nuclei`, `ffuf`, ...).
- Engagements: `~/targets/<platform>/<program>/` — platforms are
  `hackerone bugcrowd intigriti yeswehack external`; programs start empty.
  Scaffold one with `newtarget <platform> <program>`.

## Do not
- Do not touch the operator's global opencode config or any AGENTS.md outside
  this repo.
- Do not run scans or tools during setup beyond the `--version`/help checks that
  `doctor.sh` performs.
- Do not commit `~/.bbvps.env`, `versions.lock`, or any key material.
