# PIN — upstream pin and supply-chain verification

Fork of [Asymptote-Labs/agent-beacon](https://github.com/Asymptote-Labs/agent-beacon), pinned for Ash's local-only use. Originally pinned 2026-12-06 (v1.3.69), re-pinned 2026-12-10 (v1.3.76) after re-verification.

| Field | Value |
| --- | --- |
| Upstream repo | https://github.com/Asymptote-Labs/agent-beacon |
| Pinned tag | v1.3.76 (release published 2026-12-10) |
| Pinned commit | `f5eab936c42df3323ac49f4350480b63fdfa0cd1` |
| Branch | `local-only` |
| License | MIT |
| Upstream adoption at re-pin time | ~4.4k stars |

## Supply-chain verification performed (2026-12-10, v1.3.76)

- `checksums.txt` for v1.3.76 carries a **good OpenPGP signature** (`gpg --verify`, good signature) from key `07BEA34ED6A411F4C066D98322F94195DCDC8F45` ("Beacon Linux Release Signing <security@asymptotelabs.ai>"), signed 2026-12-10. The same fingerprint is pinned in the v1.3.76 source at `cli/beacon/internal/endpoint/selfupdate/release-key.fingerprint` (unchanged since v1.3.69), and the self-updater refuses checksums signed by any other key.
- `beacon_1.3.76_windows_amd64.zip` SHA-256 `e6f9e751391d38cbd737dde6a442ebdd2e7f894ffb3a26f29ed02aa321cde795` matches the signed `checksums.txt` (verified by download + hash check 2026-12-10). MSI alternative: `BeaconEndpointAgent-1.3.76-x64.msi` SHA-256 `533cc66d5a00b9b6515b607ede5b1a6b3658e6a0f45a1508ee3f34b0739a82e3`.
- `install.sh` is **unchanged** between v1.3.69 and v1.3.76. The `selfupdate/` package is unchanged, release key fingerprint included.
- Diff audit v1.3.69..v1.3.76 (961 files, +94.7k/-3.9k): no new install scripts on the local install path, no new hardcoded credentials, no new download-and-execute in the Go source. The redaction engine was **widened** (zip/7z/rar archive passwords, ldap/mongosh/sqlcmd/smbclient credentials, more substitution forms) — the main reason to move the pin forward. `curl`-fetching bootstrap snippets found in the diff belong to the cloud-VM provisioning feature (Devin/Codex cloud), not the local install path. `curl evil.example` hits are threat-rule test fixtures.
- Prior verification (2026-12-06, v1.3.69): same key, same checks; v1.3.69 zip hash `9adc70910870525b54821e85511d1e791c81ce6bcf6a75f800e9aab15203ca72` matched its signed checksums.

## New in v1.3.70–v1.3.76 that this fork's setup must handle

- **Interactive onboarding wizard**: `beacon endpoint install` on an interactive terminal now shows a full-screen wizard that preselects Beacon Cloud sign-in, offers Beacon Cloud MCP, and preselects installing Beacon Agent Skills into `~/.agents/skills` and `~/.claude/skills`. Noninteractive runs skip it entirely. The setup script sets `BEACON_ONBOARDING=0` to force-skip it; if the wizard ever appears anyway, choose **Local**, skip sign-in, decline Cloud MCP, and decline the agent skills.
- **Scheduled session sync** (`beacon endpoint install --session-sync`, Windows Task Scheduler task): opt-in, off by default. This setup does not enable it.
- Browser extension collector now also relays Perplexity chats (optional component, not installed here).
- Update-notice network call on bare interactive `beacon`: disabled by this fork's `BEACON_UPDATE_CHECK=0`.

## Flags (read before use)

- `cli/beacon/beacon.zip` is a stale ~16 MB committed archive holding a prebuilt macOS arm64 `beacon` binary (v0.0.70, June 2026). Nothing in the repo or install flows references it. **Do not extract or run it.** Left untouched in this fork for diff fidelity.
- Product telemetry (PostHog via `https://beacon.sh/ingest`) is **on by default** in user mode. It sends counts and fixed-list names, no prompts/paths/content, and prints a first-run notice. This fork's setup disables it: `BEACON_TELEMETRY=0` (or `DO_NOT_TRACK=1`). System mode never sends it.
- `beacon login`, `beacon endpoint connect`, `beacon share`, `beacon feedback`, and the `beacon-trace-share` / `beacon-feedback` agent skills **upload session content to beacon.sh by design**. Local-only use means never running them. `beacon endpoint connect` additionally uploads the last 30 days of stored sessions as backfill.
- `intel.beacon.sh` is contacted only by the explicit `beacon intel` / MCP-server-check commands, which send the query name. Not used in this setup.
- Vendor is a venture-backed company with a paid Beacon Cloud upsell; the interactive wizard preselects Cloud (see above). The `beacon.sh/start.md` agent prompt steers to Cloud — do not paste it into an agent. Noninteractive installs default to Local and stay account-free.
- GitHub Actions are mostly pinned to full SHAs; some workflows still use floating major tags. Relevant only if you run upstream CI, which this fork does not.

## Fork-only deviation: workflow files held at v1.3.69

`.github/workflows/ci.yml` and `.github/workflows/release.yml` are kept at their v1.3.69 content in this branch because the fork token has repo scope only and GitHub refuses pushes that change workflow files without the workflow scope. These files run upstream CI and release automation only; they are not on any local install or runtime path, so this changes nothing for local-only use. Re-sync them when the token gains workflow scope.
