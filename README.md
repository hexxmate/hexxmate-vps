# hexxmate-vps

**Provision a fresh bug-bounty VPS in one command — or hand the repo to an AI
agent and let it do the whole box.**

Clone it on any new VPS, run `./setup.sh` (or point opencode / claude-code at
it), and you get a clean, organised, professional hunting environment:
languages, the recon/scanning toolkit, wordlists, PATH, a fixed engagement
directory structure, and password-free operation — with a clear list of the few
things left for you to do by hand.

Every tool is pinned to its **exact upstream repository** in
[`tools.yaml`](tools.yaml), so an agent can never install the wrong or a
typosquatted lookalike.

---

## Design principles

- **One source of truth.** [`tools.yaml`](tools.yaml) lists every tool, its
  exact repo, how it installs, and how to verify it. The install scripts *read
  that file* — the manifest is literally what runs. Add a tool = one line.
- **Clean environments, no broken packages.** Go from upstream (not stale apt);
  Python tools each in their own isolated venv via [`uv`](https://github.com/astral-sh/uv)
  — the system Python is never touched (PEP 668 safe).
- **Zero interruptions.** Fully non-interactive (`DEBIAN_FRONTEND`,
  `NEEDRESTART_MODE`, `-y`) and password-free (see
  [Permissions](#permissions)), so an autonomous agent never stalls on a prompt.
- **Only what earns its place.** A curated toolkit and a curated set of
  wordlists — no bloat, no abandonware.
- **Idempotent.** Re-run `setup.sh` any time; it skips what's already done.

---

## Before you feed this to an AI agent — read this

This installs **offensive security tooling**. A few things you should know
first, whether you run it yourself or an agent runs it:

- **Use a dedicated VPS you own.** It configures password-free `sudo` and
  raw-socket scanning. That's right for a throwaway hunting box, wrong for a
  shared/personal machine. (You can scope it down — see
  [Permissions](#permissions).)
- **Target:** a **fresh Ubuntu 22.04 / 24.04 LTS** (or Debian) VPS.
- **Run as a normal, sudo-capable user — not root.** Files must be owned by you.
- **Authorized testing only.** Point these tools only at assets you're allowed
  to test (an in-scope bug-bounty program, or written permission).
- **Have your API keys handy** if you want full recon power (see
  [API keys](#api-keys)) — optional, but a big uplift.
- Expect your VPS provider to care about abuse: pick one that permits security
  research and set a sane source IP / rate discipline in your own workflow.

---

## Quick start — human

```bash
git clone https://github.com/hexxmate/hexxmate-vps.git
cd hexxmate-vps
./setup.sh                       # idempotent; ~10–20 min on a fresh box
source /etc/profile.d/bbvps.sh   # load PATH now (new shells get it automatically)
./doctor.sh                      # health table of every tool
```

Optional keys:
```bash
cp config/env.example ~/.bbvps.env   # fill in the keys you have
./keys.sh                            # wires them into each tool's config
```

## Quick start — AI agent (opencode / claude-code)

```bash
git clone https://github.com/hexxmate/hexxmate-vps.git
cd hexxmate-vps
opencode            # open the agent FROM INSIDE this directory
```
Then tell it: **“read AGENTS.md and set up this VPS.”**

Opening the agent inside the clone means this repo's
[`AGENTS.md`](AGENTS.md) is used as the project instructions and your **global**
opencode config is left untouched. The agent runs `setup.sh`, verifies with
`doctor.sh`, wires any keys, and reports what's left manual.

---

## What gets installed

Full authoritative list with exact repos: **[`tools.yaml`](tools.yaml)**. Summary:

- **Languages/managers:** Go (latest, upstream), uv (Python), pdtm.
- **ProjectDiscovery (via pdtm):** subfinder, dnsx, naabu, httpx, katana,
  nuclei, tlsx, asnmap, uncover, alterx, shuffledns, cdncheck, mapcidr, notify,
  urlfinder, interactsh-client.
- **Subdomains/DNS:** amass, assetfinder, puredns, massdns, subzy (takeover).
- **URLs/crawl/JS:** gau, waybackurls, katana, hakrawler, gospider, subjs,
  getJS*, jsluice, LinkFinder, xnLinkFinder, unwebpack-sourcemap.
- **Params:** gf (+ pattern packs), paramspider, arjun, x8, qsreplace, uro.
- **Fuzzing/content:** ffuf, feroxbuster, dirsearch.
- **XSS/scan:** nuclei, dalfox, kxss, Gxss, wafw00f.
- **Secrets:** trufflehog, gitleaks.
- **Utility:** anew, unfurl, interlace, gowitness, notify.
- **Wordlists:** SecLists, trickest resolvers, curated Assetnote lists.

(*getJS is listed/installed from its canonical repo; see the manifest.*)

---

## Directory layout

```
/opt/tools/{bin,repos,go,wordlists}     # central, user-owned, on PATH
~/targets/<platform>/<program>/          # engagement workspace
   platforms: hackerone bugcrowd intigriti yeswehack external
```
Scaffold an engagement: `newtarget hackerone acme`. Full detail in
[docs/DIRECTORY-LAYOUT.md](docs/DIRECTORY-LAYOUT.md).

---

## Permissions

For "an agent can run any tool, however it's invoked, with no prompt ever" this
sets up **both**:

1. **`setcap cap_net_raw`** on `nmap` / `masscan` / `naabu` — SYN scans work
   **without `sudo` at all**.
2. **Passwordless `sudo`** (`/etc/sudoers.d/90-hexxmate-vps`) as a safety net so
   no invocation stalls.

Plus `/opt/tools` is `chown`ed to you, so installing/updating tools never needs
root.

**Sharing the box?** Narrow it: delete the sudoers drop-in and keep only the
`setcap` rules, or scope the sudoers line to specific binaries. See
[`lib/90-permissions.sh`](lib/90-permissions.sh).

---

## API keys

One file, wired everywhere. `cp config/env.example ~/.bbvps.env`, fill in what
you have, run `./keys.sh`. Details + the full key table:
[docs/MANUAL-STEPS.md](docs/MANUAL-STEPS.md). `~/.bbvps.env` is gitignored and
never leaves the box.

---

## Customising

- **Add/remove a tool:** edit [`tools.yaml`](tools.yaml) (one entry) and re-run
  the relevant module (`./setup.sh 50-go-tools`).
- **Your own private tools:** set `HEXX_PRIVATE_TOOLS=<git-url>` in
  `~/.bbvps.env` → `./setup.sh 85-private-tools`.
- **Run one stage:** `./setup.sh <module-prefix>` (`./setup.sh --list`).

---

## Layout of this repo

```
setup.sh            orchestrator (runs lib/*.sh in order)
doctor.sh           health check from tools.yaml -> versions.lock
keys.sh             wire API keys from ~/.bbvps.env into tool configs
tools.yaml          THE manifest — every tool + exact repo + verify
AGENTS.md           instructions for the AI agent
bin/newtarget       engagement-scaffolding helper
lib/                install modules (00-system … 90-permissions)
config/env.example  API-key template
docs/               directory layout + manual steps
```

---

## Disclaimer

For authorized security testing only. You are responsible for staying within
the scope and rules of the programs you test and the acceptable-use policy of
your VPS provider. Provided under the [MIT License](LICENSE), with no warranty.
