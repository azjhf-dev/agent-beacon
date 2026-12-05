# Beacon local-only setup — Windows 11 laptop, dsh + Codex

Goal: Beacon records dsh (DeepSeek Harness) and Codex sessions on the Win 11 laptop into a local log with a local dashboard. No account, no sign-in, no upload. Everything below uses the pinned upstream release v1.3.76 (see PIN.md for the verification already done).

## 0. Rules that keep it local

- Never run: `beacon login`, `beacon endpoint connect`, `beacon share`, `beacon feedback`, `beacon mcp connect`. These upload session content to beacon.sh. `endpoint connect` also uploads the last 30 days of stored sessions.
- Never paste `https://beacon.sh/start.md` into an agent. It steers to Beacon Cloud.
- Skip the `beacon-trace-share` and `beacon-feedback` agent skills if you install Beacon skills; both upload a session when invoked. Local-safe skills: `beacon-memory-recall`, `beacon-memory-distill`, `beacon-memory-promote`, `beacon-lens-create`, `beacon-session-handoff`.
- Interactive setup preselects Beacon Cloud. Since v1.3.70 an interactive `beacon endpoint install` shows a full-screen wizard (Cloud sign-in, Cloud MCP, agent skills, all preselected). The commands below are noninteractive and never create an account, and step 2 sets `BEACON_ONBOARDING=0` to force-skip the wizard. If it ever appears anyway: choose **Local**, skip sign-in, decline Cloud MCP and the agent skills.

## 1. Download and verify the binary (before running anything)

In PowerShell:

```powershell
$rel = "https://github.com/Asymptote-Labs/agent-beacon/releases/download/v1.3.76"
Invoke-WebRequest "$rel/beacon_1.3.76_windows_amd64.zip" -OutFile beacon.zip
(Get-FileHash beacon.zip -Algorithm SHA256).Hash
# Must equal: E6F9E751391D38CBD737DDE6A442EBDD2E7F894FFB3A26F29ED02AA321CDE795
```

That hash comes from the release's `checksums.txt`, whose OpenPGP signature was verified against the release key pinned in the source (see PIN.md). If the hash differs, delete the file and stop.

Alternatively use the MSI (`BeaconEndpointAgent-1.3.76-x64.msi`, hash `533cc66d5a00b9b6515b607ede5b1a6b3658e6a0f45a1508ee3f34b0739a82e3`); the zip is enough for user-mode use. Unzip and put `beacon.exe`, `beacon-hooks.exe`, `beacon-otelcol.exe` on PATH (e.g. `%LOCALAPPDATA%\Programs\beacon`).

## 2. Kill the phone-home defaults (one time)

```powershell
setx BEACON_TELEMETRY 0      # PostHog product-usage events (on by default otherwise)
setx BEACON_UPDATE_CHECK 0   # release-check calls to the GitHub API
setx DO_NOT_TRACK 1          # belt and braces, respected by the same telemetry gate
setx BEACON_ONBOARDING 0      # skip the v1.3.70+ interactive onboarding wizard (it preselects Cloud)
```

Open a new terminal after `setx`.

## 3. Install endpoints for dsh and Codex (user mode, no admin)

Leave scheduled session sync off (it is opt-in via `--session-sync` and creates a Windows Task Scheduler task; this setup does not use it).

```powershell
beacon version
beacon endpoint discover --json
beacon endpoint install --harness dsh --harness codex
beacon endpoint doctor
beacon endpoint test-event
beacon endpoint status
```

What this does on the machine:

- **dsh**: installs Beacon hooks into DeepSeek Harness and reads its native session store (`$DSH_HOME\sessions`, default `~\.dsh\sessions`) into Beacon's local runtime log. Historical/top-up reads: `beacon endpoint dsh sync` and `beacon endpoint dsh status`.
- **Codex**: rewrites the `[otel]` table of `~\.codex\config.toml` to point Codex's OTLP exporter at Beacon's **localhost** collector (`127.0.0.1`), and also polls `~\.codex\sessions` JSONL files, so sessions are captured even without live OTLP. Backfill/status: `beacon endpoint codex sync`, `beacon endpoint codex status`. The install may ask whether to log user prompts (`log_user_prompt`); answer no for maximum privacy.
- Installs and runs a local collector (`beacon-otelcol`, an OpenTelemetry collector build) plus a Beacon service for the current user. All bind localhost.
- Nothing is forwarded anywhere without `beacon endpoint connect`, which we never run.

### Codex app and Codex app server

The Codex desktop app and the Codex app server share the same Codex home (`~\.codex`) as the CLI. Sessions they write land in the same `sessions` store that `beacon endpoint codex sync` polls, and live OTLP capture applies wherever the app honours `config.toml`'s `[otel]` table. After your first app session, run `beacon endpoint codex status` to confirm events arrived; if live traces do not appear for the app, the poll path still captures them after the fact.

### OpenAI Dots ("dots via win 11 laptop")

Dots is not one of Beacon's supported harnesses, and dot tasks execute in OpenAI's cloud, so Beacon on the laptop cannot record a dot's run itself. What local capture does cover is any local harness work you do around Dots on this machine (dsh, Codex CLI/app, app server). If OpenAI ships a local-executing harness for Dots later, re-run `beacon endpoint discover --json` to see whether a target exists for it.

## 4. Use it

```powershell
beacon endpoint dashboard --open   # local dashboard in your browser
beacon traces                       # browse sessions in the terminal
```

Sessions from dsh and Codex accumulate in the local runtime log (`runtime.jsonl` under the Beacon directory). Redaction (secrets, tokens, keys) runs before events are written; even so, treat the log as sensitive — it records commands and file paths.

## 5. Updating

Manual only (update checks are disabled). Check upstream releases, re-verify the new release's `checksums.txt` signature against key `07BEA34ED6A411F4C066D98322F94195DCDC8F45`, re-hash the asset, then repeat step 1. Do not use `beacon endpoint update` self-update unless you have verified the same signature chain for the new version.

## 6. Uninstall

```powershell
beacon endpoint uninstall
```

Then remove the binaries and the Beacon data directory.
