# Manual steps

`setup.sh` installs every tool, language, wordlist, PATH entry and permission
automatically. The items below cannot be fully automated — they need a key, a
licence, or a decision from you. Ordered, copy-paste ready.

## 1. API keys (recommended — big recon uplift)
Recon data sources and notifications need keys. Paste them once:

```bash
cp config/env.example ~/.bbvps.env
nano ~/.bbvps.env          # fill in only the keys you have
./keys.sh                  # wires them into each tool's config file
```

`keys.sh` writes `~/.config/subfinder/provider-config.yaml`,
`~/.config/notify/provider-config.yaml`, and makes env-var keys
(`GITHUB_TOKEN`, `SHODAN_API_KEY`, ...) available in new shells.

| Key | Used by | Why |
|-----|---------|-----|
| `GITHUB_TOKEN` | gau, subfinder, github-subdomains | avoids low anonymous rate limits |
| `CHAOS_API_KEY` | subfinder, chaos | ProjectDiscovery subdomain dataset (free) |
| `SHODAN_API_KEY` / `CENSYS_API_KEY` | subfinder, uncover | host/service discovery |
| `VIRUSTOTAL_API_KEY` / `SECURITYTRAILS_API_KEY` | subfinder | more passive subdomains |
| `PDCP_API_KEY` | nuclei | full cloud template set + result upload (free) |
| `TELEGRAM_*` / `DISCORD_WEBHOOK` | notify | push alerts from your pipeline |

## 2. nuclei templates
Primed during setup. Refresh any time:
```bash
nuclei -update-templates
```
With `PDCP_API_KEY` set you also get the cloud/community template set.

## 3. Headless browser
`setup.sh` installs Chromium for headless tools (katana `-headless`, dalfox,
nuclei headless templates, gowitness). If your tools can't find a browser, set:
```bash
export CHROME_PATH="$(command -v chromium || command -v chromium-browser || command -v google-chrome)"
```

## 4. Commercial / self-hosted (not installed — your choice)
- **Burp Suite / Caido** — intercepting proxies, commercial/licensed. Install
  from the vendor; not shipped here.
- **Blind-XSS / OOB collector** — a self-hosted interactsh server, ezXSS, or
  Burp Collaborator for blind findings. `interactsh-client` is installed; point
  it at your own server with `-server`, or run `interactsh-server` on a host
  with a domain.
- **Catch-all mail domain** — for test-account signups/OTP, if your workflow
  needs it.

## 5. Private tools (optional)
To install your own recon tools, set `HEXX_PRIVATE_TOOLS=<git-url>` in
`~/.bbvps.env` and re-run `./setup.sh 85-private-tools`. The repo should have an
`install.sh` or a `bin/` of executables.

## 6. VPS hygiene (recommended, not automated)
- SSH key-only auth, disable password login.
- A firewall (ufw) if you expose any service (e.g. an OOB collector).
- Snapshots before large engagements.
