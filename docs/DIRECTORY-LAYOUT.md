# Directory layout

## Central tool home — `/opt/tools`
One place for everything the hunter installs. Owned by your user (never root),
so no install or run ever needs a password.

```
/opt/tools/
├── bin/          # every binary + wrapper, THIS is on PATH (default names)
├── repos/        # all git-cloned tools (massdns, LinkFinder, ...)
├── go/           # GOPATH
└── wordlists/
    ├── SecLists/
    ├── resolvers/        # trickest, fresh validated resolvers
    ├── resolvers.txt     # -> resolvers/resolvers.txt
    └── assetnote/        # curated best-of lists
```

Environment (set in `/etc/profile.d/bbvps.sh`):
`GOROOT GOPATH GOBIN BBVPS_HOME WORDLISTS SECLISTS RESOLVERS`, and all tool dirs
appended to `PATH`.

## Engagement workspace — `~/targets`
```
~/targets/
├── hackerone/
├── bugcrowd/
├── intigriti/
├── yeswehack/
└── external/      # self-hosted / direct / non-platform programs
```
One directory per program under its platform. Programs start empty; scaffold one:

```bash
newtarget hackerone acme
# -> ~/targets/hackerone/acme/{recon,scans,notes,loot} + scope.md
```

## Why this shape
- **One tool home** → trivial to back up, snapshot, or wipe; nothing scattered
  across `$HOME`.
- **User-owned `/opt/tools`** → password-free, and an agent never needs root to
  add or update a tool.
- **Platform/program tree** → every engagement is organised identically, so
  automation (and muscle memory) always knows where recon, scans, notes and
  loot live.
